#!/usr/bin/env bash
#=============================================================================#
#  POCHII-DEV  -  Consola interactiva de instalacion                          #
#  Rust Quick Install App para HestiaCP v1.10.10                              #
#  https://github.com/PochiiGreen/Rust-Hestiavp                              #
#                                                                             #
#  Uso:  sudo bash install.sh                                                 #
#=============================================================================#

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HESTIA_DIR="${HESTIA_DIR:-/usr/local/hestia}"

#--- Colores ANSI ------------------------------------------------------------#
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
BOLD='\033[1m'
DIM='\033[2m'
NC='\033[0m'

print_banner() {
	echo -e "${MAGENTA}${BOLD}"
	cat << 'EOF'
 _ __                    _        _   _             _
| '_ \    ___     ___   | |__    (_) (_)         __| |   ___  __   __
| |_) |  / _ \   / __|  | '_ \   | | | |  ___   / _` |  / _ \ \ \ / /
| .__/  | (_) | | (__   | | | |  | | | |       | (_| | |  __/  \ V /
|_|      \___/   \___|  |_| |_|  |_| |_|        \__,_|  \___|   \_/
EOF
	echo -e "${NC}"
	echo -e "${CYAN}${BOLD}      pochii-dev  |  Rust Quick Install App  |  HestiaCP v1.10.10${NC}"
	echo -e "${DIM}      https://github.com/PochiiGreen/Rust-Hestiavp${NC}"
	echo
}

show_menu() {
	echo -e "${GREEN}======================================================================${NC}"
	echo -e "${GREEN}  CONSOLA INTERACTIVA DE INSTALACION${NC}"
	echo -e "${GREEN}======================================================================${NC}"
	echo -e "  ${BOLD}[1]${NC} Instalar TODO (app + core patch + toolchain Rust)"
	echo -e "  ${BOLD}[2]${NC} Solo Quick Install App (RustSetup + starter + logo)"
	echo -e "  ${BOLD}[3]${NC} Solo parche de core (CLI + plantillas nginx + HestiaApp)"
	echo -e "  ${BOLD}[4]${NC} Solo toolchain Rust (rustup + cargo + rustc)"
	echo -e "  ${BOLD}[5]${NC} Verificar instalacion"
	echo -e "  ${BOLD}[6]${NC} Desinstalar"
	echo -e "  ${BOLD}[0]${NC} Salir"
	echo -e "${GREEN}======================================================================${NC}"
	echo
}

run_deploy() {
	local flag="$1"
	echo
	echo -e "${CYAN}>> bash deploy.sh ${flag}${NC}"
	echo
	bash "$SCRIPT_DIR/deploy.sh" "$flag"
}

verify_installation() {
	local ok=0
	local fail=0

	check() {
		local label="$1"
		shift
		if "$@" > /dev/null 2>&1; then
			echo -e "  ${GREEN}[ OK ]${NC}   $label"
			ok=$((ok + 1))
		else
			echo -e "  ${RED}[FAIL]${NC}   $label"
			fail=$((fail + 1))
		fi
	}

	echo
	echo -e "${CYAN}${BOLD}Verificando instalacion...${NC}"
	echo
	check "HestiaCP en $HESTIA_DIR" test -d "$HESTIA_DIR/bin"
	check "Instalador RustSetup.php" test -f "$HESTIA_DIR/web/src/app/WebApp/Installers/Rust/RustSetup.php"
	check "Thumbnail rust-logo.svg" test -f "$HESTIA_DIR/web/src/app/WebApp/Installers/Rust/rust-logo.svg"
	check "Starter Cargo.toml" test -f "$HESTIA_DIR/web/src/app/WebApp/Installers/Rust/starter/Cargo.toml"
	check "Starter src/main.rs" test -f "$HESTIA_DIR/web/src/app/WebApp/Installers/Rust/starter/src/main.rs"
	check "Starter templates/index.html" test -f "$HESTIA_DIR/web/src/app/WebApp/Installers/Rust/starter/templates/index.html"
	check "Comando v-add-rust-app" test -x "$HESTIA_DIR/bin/v-add-rust-app"
	check "Comando v-delete-rust-app" test -x "$HESTIA_DIR/bin/v-delete-rust-app"
	check "v-run-cli-cmd permite cargo" grep -q "!= 'cargo'" "$HESTIA_DIR/bin/v-run-cli-cmd"
	check "HestiaApp.php parcheado (runCargo)" grep -q "function runCargo" "$HESTIA_DIR/web/src/app/System/HestiaApp.php"
	check "HestiaApp.php parcheado (changeProxyTemplate)" grep -q "function changeProxyTemplate" "$HESTIA_DIR/web/src/app/System/HestiaApp.php"
	check "Plantilla nginx rust.tpl" test -f "$HESTIA_DIR/data/templates/web/nginx/php-fpm/rust.tpl"
	check "Plantilla nginx rust.stpl" test -f "$HESTIA_DIR/data/templates/web/nginx/php-fpm/rust.stpl"
	check "rust.tpl (nginx) es reverse proxy" grep -q "proxy_pass http://unix:" "$HESTIA_DIR/data/templates/web/nginx/php-fpm/rust.tpl"
	check "rust.stpl (nginx) es reverse proxy" grep -q "proxy_pass http://unix:" "$HESTIA_DIR/data/templates/web/nginx/php-fpm/rust.stpl"
	check "Proxy template nginx rust.tpl" test -f "$HESTIA_DIR/data/templates/web/nginx/rust.tpl"
	check "Proxy template nginx rust.stpl" test -f "$HESTIA_DIR/data/templates/web/nginx/rust.stpl"
	check "rust.tpl (proxy) apunta al socket" grep -q "proxy_pass http://unix:" "$HESTIA_DIR/data/templates/web/nginx/rust.tpl"
	check "rust.stpl (proxy) apunta al socket" grep -q "proxy_pass http://unix:" "$HESTIA_DIR/data/templates/web/nginx/rust.stpl"
	check "cargo en /usr/local/bin" test -x /usr/local/bin/cargo
	check "rustc en /usr/local/bin" test -x /usr/local/bin/rustc

	echo
	echo -e "  Resultado: ${GREEN}${ok} OK${NC}, ${RED}${fail} FAIL${NC}"
	if [ "$fail" -eq 0 ]; then
		echo -e "  ${GREEN}Todo listo. Abre Hestia -> Web -> Quick Install App -> Rust.${NC}"
	else
		echo -e "  ${YELLOW}Ejecuta la opcion [1] para completar la instalacion.${NC}"
	fi
}

uninstall() {
	local latest
	local unit

	echo
	echo -e "${YELLOW}${BOLD}Esto eliminara el Quick Install App y el parche de core.${NC}"
	echo -e "${YELLOW}No borra los proyectos Rust de los usuarios.${NC}"
	read -rp "  ¿Continuar? (s/N): " confirm || return 0
	case "$confirm" in
		s | S | y | Y) ;;
		*)
			echo "  Cancelado."
			return 0
			;;
	esac

	echo "==> Eliminando Quick Install App..."
	rm -rf "$HESTIA_DIR/web/src/app/WebApp/Installers/Rust"

	echo "==> Eliminando comandos CLI..."
	rm -f "$HESTIA_DIR/bin/v-add-rust-app" "$HESTIA_DIR/bin/v-delete-rust-app"

	echo "==> Eliminando plantillas nginx..."
	rm -f "$HESTIA_DIR/data/templates/web/nginx/php-fpm/rust.tpl" \
		"$HESTIA_DIR/data/templates/web/nginx/php-fpm/rust.stpl"

	echo "==> Restaurando archivos originales desde el ultimo backup..."
	latest="$(ls -dt /root/hestia-rust-backup-* 2> /dev/null | head -n1 || true)"
	if [ -n "$latest" ] && [ -d "$latest" ]; then
		if [ -f "$latest/v-run-cli-cmd" ]; then
			cp -a "$latest/v-run-cli-cmd" "$HESTIA_DIR/bin/v-run-cli-cmd"
			echo "    Restaurado v-run-cli-cmd"
		fi
		if [ -f "$latest/HestiaApp.php" ]; then
			cp -a "$latest/HestiaApp.php" "$HESTIA_DIR/web/src/app/System/HestiaApp.php"
			echo "    Restaurado HestiaApp.php"
		fi
	else
		echo -e "    ${YELLOW}No se encontro backup en /root/hestia-rust-backup-*${NC}"
	fi

	echo "==> Eliminando servicios systemd de apps Rust..."
	for unit in /etc/systemd/system/hestia-rust-*.service; do
		[ -e "$unit" ] || continue
		systemctl disable --now "$(basename "$unit")" > /dev/null 2>&1 || true
		rm -f "$unit"
		echo "    Eliminado $(basename "$unit")"
	done
	systemctl daemon-reload > /dev/null 2>&1 || true

	echo
	echo -e "${GREEN}Desinstalacion completada.${NC}"
	echo -e "${DIM}Los directorios public_html/rust-app de los dominios no se han tocado.${NC}"
}

#--- Arranque ----------------------------------------------------------------#

if [ "$(id -u)" -ne 0 ]; then
	print_banner
	echo -e "${RED}Este instalador debe ejecutarse como root.${NC}"
	echo -e "  Usa: ${BOLD}sudo bash install.sh${NC}"
	exit 1
fi

if [ ! -d "$HESTIA_DIR/bin" ]; then
	print_banner
	echo -e "${RED}HestiaCP no encontrado en $HESTIA_DIR${NC}"
	exit 1
fi

while true; do
	clear 2> /dev/null || true
	print_banner
	show_menu

	read -rp "  Selecciona una opcion [0-6]: " option || exit 0
	echo

	case "$option" in
		1) run_deploy --all ;;
		2) run_deploy --only-app ;;
		3) run_deploy --only-core ;;
		4) run_deploy --only-toolchain ;;
		5) verify_installation ;;
		6) uninstall ;;
		0)
			echo -e "  ${GREEN}Bye from Pochii-DEV!${NC}"
			exit 0
			;;
		*) echo -e "  ${RED}Opcion invalida.${NC}" ;;
	esac

	echo
	read -rp "  Pulsa ENTER para continuar..." _ || exit 0
done
