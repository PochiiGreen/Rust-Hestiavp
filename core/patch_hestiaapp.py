#!/usr/bin/env python3
"""Patch HestiaCP v1.10.10 HestiaApp.php with the Rust helper methods.

Usage:
    python3 patch_hestiaapp.py [path/to/HestiaApp.php] [path/to/methods.php] [path/to/proxy-method.php]

The patch is idempotent and checks each method independently, so it can be
re-run on servers that were patched with an older version of this project.
The command timeout in HestiaApp::run() is raised from 300s to 900s because a
first `cargo build --release` can take several minutes.
"""
import pathlib
import sys

target = pathlib.Path(
    sys.argv[1]
    if len(sys.argv) > 1
    else "/usr/local/hestia/web/src/app/System/HestiaApp.php"
)
methods_file = pathlib.Path(
    sys.argv[2] if len(sys.argv) > 2 else "HestiaApp-rust-methods.php"
)
proxy_method_file = pathlib.Path(
    sys.argv[3]
    if len(sys.argv) > 3
    else methods_file.with_name("HestiaApp-proxy-method.php")
)

ANCHOR = "    public function runComposer("

src = target.read_text(encoding="utf-8")


def insert_method_block(src_text: str, block: str) -> str:
    block = block.rstrip("\n")
    if ANCHOR in src_text:
        return src_text.replace(ANCHOR, block + "\n\n" + ANCHOR, 1)

    idx = src_text.rfind("}")
    if idx == -1:
        sys.exit("ERROR: could not locate the class closing brace")
    return src_text[:idx] + "\n" + block + "\n" + src_text[idx:]


if "function runCargo(" in src:
    print("HestiaApp.php already contains runCargo(); skipping main methods.")
else:
    src = insert_method_block(src, methods_file.read_text(encoding="utf-8"))
    print("Inserted runCargo(), createRustApp() and deleteRustApp().")

if "function changeProxyTemplate(" in src:
    print("HestiaApp.php already contains changeProxyTemplate(); skipping.")
elif proxy_method_file.exists():
    src = insert_method_block(src, proxy_method_file.read_text(encoding="utf-8"))
    print("Inserted changeProxyTemplate().")
else:
    print(f"WARNING: {proxy_method_file} not found; changeProxyTemplate() not inserted.")

if "$process->setTimeout(300);" in src:
    src = src.replace("$process->setTimeout(300);", "$process->setTimeout(900);")
    print("Raised HestiaApp::run() timeout from 300s to 900s.")

target.write_text(src, encoding="utf-8")
print(f"Patched {target}")
