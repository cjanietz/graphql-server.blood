"""Verify the resolved graph in a core, HTTP or fresh Git client workspace."""
import json
from pathlib import Path
import subprocess
import sys


def check(name, url, commit, version, deps=(), caps=(), **source):
    info = json.loads(subprocess.check_output(
        ["blood", "--frozen", "--json", "pkg", "info", name]
    ))
    expected = dict(name=name, version=version, deps=list(deps), caps=list(caps),
                    test_only=False, allow_ffi=False)
    origin = dict(kind="git", url=url, commit=commit, **source)
    for fields, actual in [(expected, info), (origin, info["source"])]:
        for key, value in fields.items():
            if actual.get(key) != value:
                sys.exit(f"{name}.{key}: expected {value}, got {actual.get(key)}")
    print(name, version, commit, info["source"]["hash"])


mode = sys.argv[1]
count = {"core": 1, "http": 6, "git": 2}[mode]
if Path("package.lock").read_text().count("LockedDep {") != count:
    sys.exit(f"Expected {count} locked dependencies for {mode}")

check("graphql", "https://github.com/cjanietz/graphql.blood.git",
      "30fbbfd4ea0c5a1f53e56c1f64cb845a2b76735c", "0.1.1",
      hash="blake3:c10d61b7de005b5de7fbd7e22e6ab111baf5a55817fc3f5ce0ad5524fcc7109c")
if mode == "git":
    check("graphql_server", sys.argv[2], sys.argv[3], "0.1.2", deps=["graphql"])
elif mode == "http":
    native = ("https://github.com/anomalyco/blood.git",
              "427981f4d5a53da52eaa1f70b75170bd23c2de46", "0.1.0")
    check("http", *native, path="pkg/http", tag="v0.0.25",
          hash="blake3:3b9ff866b1360c009a7e267d965ff1ec76434ab76fa3a07d026cbb3b4ef9ee95",
          deps=["html", "schedule", "tls", "tls.io"],
          caps=["Clock", "Fs", "Net", "Process", "Random", "Scheduler"])
    check("html", *native, path="pkg/html",
          hash="blake3:e81883eccacc6e33d32738ae484c0ca77c5849687976d7fe8bc678f8ce5fa0f7")
    check("schedule", *native, path="pkg/schedule", caps=["Clock"],
          hash="blake3:71475867d16c16313a0f1c44bb218c9dc122c06cdbe75127ba80346b8b6c7c6b")
    check("tls", *native, path="pkg/tls", caps=["Fs"],
          hash="blake3:d93e44a6d2fa149207fed7d2b40b3f12e86bec681b75b3934ff607aa8d1a4136")
    check("tls.io", *native, path="pkg/tls/io", deps=["tls"], caps=["Fs", "Net"],
          hash="blake3:3fcfe5968dffca7ee721e4322cd84e04cbe50f74a805190272bb7936d453d69c")
