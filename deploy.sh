#!/usr/bin/env bash
# Deploy the Rust Quick Install App + minimal HestiaCP v1.10.10 core patch.
#
# Run as root on the HestiaCP server from the root of this file:
#   bash deploy.sh                 # install everything
#   bash deploy.sh --only-app      # Quick Install App only
#   bash deploy.sh --only-core     # core patch (CLI + templates + HestiaApp)
#   bash deploy.sh --only-toolchain# Rust toolchain only
#   bash deploy.sh --no-toolchain  # app + core, keep existing toolchain
#
# Optional environment variables:
#   SKIP_RUST_TOOLCHAIN=1   do not install/update the Rust toolchain
#   HESTIA_DIR=/usr/local/hestia

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HESTIA_DIR="${HESTIA_DIR:-/usr/local/hestia}"

DO_APP=1
DO_CORE=1
DO_TOOLCHAIN=1

usage() {
	cat << EOF
Uso: bash deploy.sh [opciones]

  --all              Instala todo (por defecto)
  --only-app         Solo el Quick Install App (RustSetup + starter + logo)
  --only-core        Solo el parche de core (comandos CLI, plantillas nginx, HestiaApp)
  --only-toolchain   Solo el toolchain Rust (rustup + cargo + rustc)
  --no-toolchain     App + core, sin tocar el toolchain Rust
  -h, --help         Muestra esta ayuda

Variables de entorno:
  HESTIA_DIR=/usr/local/hestia
  SKIP_RUST_TOOLCHAIN=1
EOF
}

for arg in "$@"; do
	case "$arg" in
		--all)
			DO_APP=1
			DO_CORE=1
			DO_TOOLCHAIN=1
			;;
		--only-app)
			DO_APP=1
			DO_CORE=0
			DO_TOOLCHAIN=0
			;;
		--only-core)
			DO_APP=0
			DO_CORE=1
			DO_TOOLCHAIN=0
			;;
		--only-toolchain)
			DO_APP=0
			DO_CORE=0
			DO_TOOLCHAIN=1
			;;
		--no-toolchain)
			DO_TOOLCHAIN=0
			;;
		-h | --help)
			usage
			exit 0
			;;
		*)
			echo "ERROR: opción desconocida '$arg'" >&2
			usage
			exit 1
			;;
	esac
done

if [ "${SKIP_RUST_TOOLCHAIN:-0}" = "1" ]; then
	DO_TOOLCHAIN=0
fi

if [ "$(id -u)" -ne 0 ]; then
	echo "ERROR: ejecuta deploy.sh como root." >&2
	exit 1
fi

if [ ! -d "$HESTIA_DIR/bin" ]; then
	echo "ERROR: HestiaCP no encontrado en $HESTIA_DIR" >&2
	exit 1
fi

if [ "$DO_CORE" = "1" ]; then
	echo "==> Copia de seguridad de los archivos que se van a modificar"
	BACKUP_DIR="/root/hestia-rust-backup-$(date +%Y%m%d%H%M%S)"
	mkdir -p "$BACKUP_DIR"
	cp -a "$HESTIA_DIR/bin/v-run-cli-cmd" "$BACKUP_DIR/" 2> /dev/null || true
	cp -a "$HESTIA_DIR/web/src/app/System/HestiaApp.php" "$BACKUP_DIR/" 2> /dev/null || true
	echo "    Backup en $BACKUP_DIR"
fi

if [ "$DO_APP" = "1" ]; then
	echo "==> Instalando el Quick Install App (Rust)"
	install -d -m 755 "$HESTIA_DIR/web/src/app/WebApp/Installers/Rust"
	cp -a "$SCRIPT_DIR/app/Rust/." "$HESTIA_DIR/web/src/app/WebApp/Installers/Rust/"
	chown -R root:root "$HESTIA_DIR/web/src/app/WebApp/Installers/Rust"
	find "$HESTIA_DIR/web/src/app/WebApp/Installers/Rust" -type d -exec chmod 755 {} +
	find "$HESTIA_DIR/web/src/app/WebApp/Installers/Rust" -type f -exec chmod 644 {} +
fi

if [ "$DO_CORE" = "1" ]; then
	echo "==> Instalando los comandos CLI de Hestia"
	install -m 755 "$SCRIPT_DIR/core/bin/v-run-cli-cmd" "$HESTIA_DIR/bin/v-run-cli-cmd"
	install -m 755 "$SCRIPT_DIR/core/bin/v-add-rust-app" "$HESTIA_DIR/bin/v-add-rust-app"
	install -m 755 "$SCRIPT_DIR/core/bin/v-delete-rust-app" "$HESTIA_DIR/bin/v-delete-rust-app"

	echo "==> Instalando las plantillas nginx de reverse proxy (nginx + php-fpm)"
	install -d -m 755 "$HESTIA_DIR/data/templates/web/nginx/php-fpm"
	install -m 644 "$SCRIPT_DIR/core/templates/nginx/php-fpm/rust.tpl" \
		"$HESTIA_DIR/data/templates/web/nginx/php-fpm/rust.tpl"
	install -m 644 "$SCRIPT_DIR/core/templates/nginx/php-fpm/rust.stpl" \
		"$HESTIA_DIR/data/templates/web/nginx/php-fpm/rust.stpl"

	echo "==> Instalando las plantillas nginx PROXY (Apache2 + nginx proxy)"
	install -d -m 755 "$HESTIA_DIR/data/templates/web/nginx"
	install -m 644 "$SCRIPT_DIR/core/templates/nginx/rust.tpl" \
		"$HESTIA_DIR/data/templates/web/nginx/rust.tpl"
	install -m 644 "$SCRIPT_DIR/core/templates/nginx/rust.stpl" \
		"$HESTIA_DIR/data/templates/web/nginx/rust.stpl"

	echo "==> Parcheando HestiaApp.php"
	python3 "$SCRIPT_DIR/core/patch_hestiaapp.py" \
		"$HESTIA_DIR/web/src/app/System/HestiaApp.php" \
		"$SCRIPT_DIR/core/HestiaApp-rust-methods.php"
fi

if [ "$DO_TOOLCHAIN" = "1" ]; then
	echo "==> Instalando el toolchain Rust"
	bash "$SCRIPT_DIR/scripts/install-rust-toolchain.sh"
else
	echo "==> Toolchain Rust no modificado (se omite)"
fi

if [ "$DO_APP" = "1" ] || [ "$DO_CORE" = "1" ]; then
	echo "==> Reiniciando el panel de Hestia (best effort)"
	systemctl restart hestia 2> /dev/null || true
fi

echo
echo "Listo. Abre Hestia -> Web -> Quick Install App -> Rust."
echo "Consola interactiva: bash install.sh"
