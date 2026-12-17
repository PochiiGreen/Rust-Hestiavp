#!/usr/bin/env python3
"""Patch HestiaCP v1.10.10 HestiaApp.php with the Rust helper methods.

Usage:
    python3 patch_hestiaapp.py [path/to/HestiaApp.php] [path/to/methods.php]

The patch is idempotent: if runCargo() is already present, methods are not
inserted again. The command timeout in HestiaApp::run() is raised from 300s
to 900s because a first `cargo build --release` can take several minutes.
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

src = target.read_text(encoding="utf-8")

if "function runCargo(" in src:
    print("HestiaApp.php already contains runCargo(); skipping method insertion.")
else:
    block = methods_file.read_text(encoding="utf-8").rstrip("\n")
    anchor = "    public function runComposer("

    if anchor in src:
        src = src.replace(anchor, block + "\n\n" + anchor, 1)
    else:
        idx = src.rfind("}")
        if idx == -1:
            sys.exit("ERROR: could not locate the class closing brace")
        src = src[:idx] + "\n" + block + "\n" + src[idx:]

    print("Inserted runCargo(), createRustApp() and deleteRustApp().")

if "$process->setTimeout(300);" in src:
    src = src.replace("$process->setTimeout(300);", "$process->setTimeout(900);")
    print("Raised HestiaApp::run() timeout from 300s to 900s.")

target.write_text(src, encoding="utf-8")
print(f"Patched {target}")
