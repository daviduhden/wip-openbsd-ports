"""Exercise the patched A2A handler in a disposable guest without sockets."""

import asyncio
import json
import secrets
import sys
from importlib import import_module
from pathlib import Path
from types import ModuleType, SimpleNamespace

if not __debug__ or not (3, 13) <= sys.version_info[:2] < (3, 15):
    raise RuntimeError("Use Python 3.13 or 3.14 with assertions enabled")


def module(name, **fields):
    stub = ModuleType(name)
    vars(stub).update(fields)
    sys.modules[name] = stub


class Unexpected:
    def __init__(self, *args, **kwargs):
        raise AssertionError("Unexpected application or session creation")


def response(content, status_code=200):
    return SimpleNamespace(status_code=status_code, content=content)


# Load only the request handler and its protocol types. Importing the application
# would initialize optional service dependencies and the interactive UI.
module("_portcheck", __path__=[str(Path.cwd() / "swival")])
module("_portcheck.session", Session=Unexpected)
module("starlette", __path__=[])
module("starlette.applications", Starlette=Unexpected)
module("starlette.requests", Request=Unexpected)
module("starlette.responses", JSONResponse=response, StreamingResponse=Unexpected)
module("starlette.routing", Route=Unexpected)

A2aServer = import_module("_portcheck.a2a_server").A2aServer


async def check():
    for host in ("127.0.0.1", "remote.invalid"):
        for token in (None, "", "  "):
            try:
                A2aServer({}, host=host, auth_token=token)
            except ValueError:
                continue
            raise AssertionError("Server accepted a missing or blank token")

    token = secrets.token_hex(16)
    server = A2aServer({}, auth_token=token, max_requests_per_minute=1)
    assert server.host == "127.0.0.1"
    card = await server._handle_agent_card(SimpleNamespace())
    assert card.status_code == 200 and token not in json.dumps(card.content)
    assert card.content["securitySchemes"]["bearer"]["scheme"] == "bearer"
    reads = []

    async def stream():
        reads.append(1)
        yield b'{"jsonrpc":"2.0","id":1,"method":"ListTasks","params":{}}'

    async def request(extra):
        headers = {"host": "127.0.0.1:8080", "content-type": "application/json"}
        headers.update(extra)
        req = SimpleNamespace(
            headers=headers,
            stream=stream,
            client=None,
            url=SimpleNamespace(scheme="http"),
        )
        return await server._handle_jsonrpc(req)

    valid = {"authorization": "Bearer " + token}
    for headers, status in (
        ({}, 401),
        ({"authorization": "Bearer " + token + "x"}, 401),
        ({**valid, "origin": "https://other.invalid"}, 403),
        ({**valid, "host": "other.invalid"}, 403),
        ({**valid, "sec-fetch-site": "cross-site"}, 403),
        ({**valid, "content-type": "text/plain"}, 403),
    ):
        result = await request(headers)
        assert result.status_code == status
        assert not reads and not server._sessions and not server._rate_limiter._hits

    result = await request({**valid, "origin": "http://127.0.0.1:8080"})
    assert result.status_code == 200
    assert result.content == {"jsonrpc": "2.0", "id": 1, "result": []}
    assert reads == [1] and not server._sessions
    assert (await request(valid)).status_code == 429
    assert reads == [1]


if __name__ == "__main__":
    asyncio.run(check())
    print("Swival in-memory request checks passed")
