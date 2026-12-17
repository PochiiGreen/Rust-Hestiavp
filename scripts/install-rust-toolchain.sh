#!/usr/bin/env bash
# Install a system-wide Rust toolchain (rustup + stable, minimal profile).
#
# - Toolchains live in /usr/local/rustup
# - rustup/cargo live in /usr/local/cargo
# - /usr/local/bin/cargo and /usr/local/bin/rustc are small wrappers that point
#   rustup at /usr/local/rustup, so any Hestia user can build as themselves
#   while keeping their own crate cache in ~/.cargo.
#
# Run as root. Requires network access to sh.rustup.rs / static.rust-lang.org.

set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
	echo "ERROR: run this script as root." >&2
	exit 1
fi

export RUSTUP_HOME=/usr/local/rustup
export CARGO_HOME=/usr/local/cargo

if [ ! -x /usr/local/cargo/bin/cargo ]; then
	echo "Installing Rust toolchain system-wide (stable, minimal profile)..."
	TMP_DIR="$(mktemp -d)"
	if command -v curl > /dev/null 2>&1; then
		curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs -o "$TMP_DIR/rustup-init.sh"
	else
		wget -qO "$TMP_DIR/rustup-init.sh" https://sh.rustup.rs
	fi
	sh "$TMP_DIR/rustup-init.sh" -y --no-modify-path --profile minimal --default-toolchain stable
	rm -rf "$TMP_DIR"
fi

for bin in cargo rustc; do
	cat > "/usr/local/bin/$bin" << EOF
#!/bin/sh
export RUSTUP_HOME=/usr/local/rustup
exec /usr/local/cargo/bin/$bin "\$@"
EOF
	chmod 755 "/usr/local/bin/$bin"
done

chmod -R a+rX /usr/local/rustup /usr/local/cargo

echo "Rust toolchain ready:"
/usr/local/bin/cargo --version
/usr/local/bin/rustc --version
