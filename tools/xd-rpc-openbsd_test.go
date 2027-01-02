//go:build openbsd

// Run with the selected XD configuration sources in the metadata guest.
package config

import (
	"os"
	"path/filepath"
	"syscall"
	"testing"

	"github.com/majestrate/XD/lib/configparser"
)

func TestServiceRPC(t *testing.T) {
	const endpoint = "unix:/var/xd/rpc.sock"
	t.Setenv("XD_RPC_ADDRESS", "")
	t.Setenv("XD_RPC_HOST", "")
	var standalone RPCConfig
	if err := standalone.Load(nil); err != nil {
		t.Fatal(err)
	}
	standalone.LoadEnv()
	if !standalone.Enabled || standalone.Bind != "127.0.0.1:1776" {
		t.Fatal("unexpected standalone default")
	}

	t.Setenv("XD_RPC_ADDRESS", endpoint)
	for _, enabled := range []string{"0", "1"} {
		ini := filepath.Join(t.TempDir(), "torrents.ini")
		content := "[rpc]\nenabled=" + enabled + "\nbind=127.0.0.1:1777\n"
		if err := os.WriteFile(ini, []byte(content), 0600); err != nil {
			t.Fatal(err)
		}
		cfg, err := configparser.Read(ini)
		if err != nil {
			t.Fatal(err)
		}
		section, err := cfg.Section("rpc")
		if err != nil {
			t.Fatal(err)
		}
		var rpc RPCConfig
		if err := rpc.Load(section); err != nil {
			t.Fatal(err)
		}
		want := enabled == "1"
		if rpc.Enabled != want || rpc.Bind != "127.0.0.1:1777" {
			t.Fatal("unexpected INI settings")
		}
		rpc.LoadEnv()
		if rpc.Enabled != want || rpc.Bind != endpoint {
			t.Fatal("service endpoint or enabled setting changed")
		}
	}
}

// Check filesystem permissions on a private socket. Never listen or connect.
func TestPrivateSocketModes(t *testing.T) {
	dir := t.TempDir()
	path := filepath.Join(dir, "rpc.sock")
	fd, err := syscall.Socket(syscall.AF_UNIX, syscall.SOCK_STREAM, 0)
	if err != nil {
		t.Fatal(err)
	}
	defer syscall.Close(fd)
	mask := syscall.Umask(0077)
	err = syscall.Bind(fd, &syscall.SockaddrUnix{Name: path})
	syscall.Umask(mask)
	if err != nil {
		t.Fatal(err)
	}
	check := func(want os.FileMode) {
		t.Helper()
		fi, err := os.Lstat(path)
		if err != nil {
			t.Fatal(err)
		}
		if fi.Mode() != os.ModeSocket|want || fi.Sys().(*syscall.Stat_t).Uid != uint32(os.Geteuid()) {
			t.Fatalf("unexpected socket mode or owner at mode %04o", want)
		}
	}
	check(0700)
	if err := os.Chmod(path, 0600); err != nil {
		t.Fatal(err)
	}
	check(0600)
}
