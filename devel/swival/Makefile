COMMENT =		coding agent for AI models

# Later releases pin litellm 1.109.1+ (anyio>=4.14), which the
# official py-anyio 4.10.0 does not satisfy; 2.0.x also needs
# html-to-markdown >=4.1.0. Keep 1.9.4 within the official bounds.
MODPY_DISTV =		1.9.4
GH_ACCOUNT =		swival
GH_PROJECT =		swival
GH_TAGNAME =		${MODPY_DISTV}
REVISION =		0
EPOCH =		0

CATEGORIES =		devel
HOMEPAGE =		https://swival.dev/

# MIT
PERMIT_PACKAGE =	Yes

MODULES =		lang/python
MODPY_PYBUILD =		hatchling

BUILD_DEPENDS =		devel/py-hatchling>=1.33.0

# Upstream pins litellm 1.108.4; 1.108.35 is the packaged LTS bugfix.
RUN_DEPENDS =		converters/py-html-to-markdown>=3.22.0,<4 \
			devel/py-google-cloud-aiplatform>=2.7.0,<3 \
			devel/py-litellm=1.108.35 \
			devel/py-mcp>=2.3.0,<3 \
			devel/py-prompt_toolkit>=3.0.53 \
			devel/py-rich>=15.0.0 \
			net/py-boto3>=1.43.127 \
			security/py-fast-cipher>=0.3.0 \
			textproc/py-rank-bm25>=0.2.2 \
			textproc/py-tiktoken>=0.14.0 \
			www/py-httpx2>=2.16.0 \
			www/py-starlette>=1.10.0 \
			www/py-uvicorn>=0.54.0

MODPY_PYTEST_ARGS =	-m 'not stress'
TEST_ENV +=		LITELLM_LOCAL_MODEL_COST_MAP=True

# Optional metaskills need starlark-go, which requires Go's c-shared mode
# (not implemented on OpenBSD; golang/go#33896).

# The website builder shadows the Python build frontend.
post-extract:
	mv ${WRKSRC}/build.py ${WRKSRC}/build-website.py

.include <bsd.port.mk>
