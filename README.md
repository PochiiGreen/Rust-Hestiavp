```text
 _ __                    _        _   _             _
| '_ \    ___     ___   | |__    (_) (_)         __| |   ___  __   __
| |_) |  / _ \   / __|  | '_ \   | | | |  ___   / _` |  / _ \ \ \ / /
| .__/  | (_) | | (__   | | | |  | | | |       | (_| | |  __/  \ V /
|_|      \___/   \___|  |_| |_|  |_| |_|        \__,_|  \___|   \_/
```

<div align="center">

# Rust-Hestiavp

**Quick Install App de Rust (Axum) para HestiaCP v1.10.10**

[![HestiaCP](https://img.shields.io/badge/HestiaCP-v1.10.10-2b6cb0?style=for-the-badge)](https://hestiacp.com/)
[![Rust](https://img.shields.io/badge/Rust-Axum-CE4A2D?style=for-the-badge&logo=rust&logoColor=white)](https://www.rust-lang.org/)
[![License](https://img.shields.io/badge/License-MIT-22c55e?style=for-the-badge)](LICENSE)
[![Pochii-DEV](https://img.shields.io/badge/Pochii-DEV-Rust--Hestiavp-8b5cf6?style=for-the-badge)](https://github.com/PochiiGreen/Rust-Hestiavp)

</div>

---

## ¿Qué es?

Instala, compila y publica un proyecto **Rust + Axum** por dominio desde el
**Quick Install App** de HestiaCP **v1.10.10**.

Cada instalación:

1. Crea un proyecto Axum mínimo en `public_html/rust-app`.
2. Lo compila con `cargo build --release` como el usuario del dominio.
3. Registra un servicio **systemd** (`hestia-rust-<user>-<dominio>.service`).
4. Publica la app con una plantilla **nginx de reverse proxy** que apunta a un
   **socket Unix por dominio** (`rust.sock`).

```text
+--------------------------------------------------------------+
|  HestiaCP  ->  Quick Install App  ->  Rust  ->  Setup        |
+--------------------------------------------------------------+
                              |
                              v
+--------------------------------------------------------------+
|  RustSetup::setupApplication()                               |
|                                                              |
|  1. crea  public_html/rust-app/{Cargo.toml,src/*,templates/*} |
|  2. ejecuta  cargo build --release                           |
|  3. llama a  v-add-rust-app <user> <dominio> rust-app        |
+--------------------------------------------------------------+
                              |
                              v
+--------------------------------------------------------------+
|  systemd: hestia-rust-<user>-<dominio>.service               |
|  ExecStart: .../rust-app/target/release/rust-app             |
|  RUST_SOCKET: .../public_html/rust-app/rust.sock             |
+--------------------------------------------------------------+
                              |
                              v
+--------------------------------------------------------------+
|  nginx (plantilla "rust")                                    |
|  location /  ->  proxy_pass http://unix:<docroot>/rust-app/  |
|                                        rust.sock:;           |
+--------------------------------------------------------------+
```

---

## Consola interactiva

```bash
sudo bash install.sh
```

Verás la consola de **Pochii-DEV** con este menú:

```text
======================================================================
  CONSOLA INTERACTIVA DE INSTALACION
======================================================================
  [1] Instalar TODO (app + core patch + toolchain Rust)
  [2] Solo Quick Install App (RustSetup + starter + logo)
  [3] Solo parche de core (CLI + plantillas nginx + HestiaApp)
  [4] Solo toolchain Rust (rustup + cargo + rustc)
  [5] Verificar instalacion
  [6] Desinstalar
  [0] Salir
======================================================================
```

---

## Instalación rápida (todo en uno)

```bash
sudo apt update
sudo apt install -y git python3 curl
git clone https://github.com/PochiiGreen/Rust-Hestiavp.git
cd Rust-Hestiavp
sudo bash install.sh
```

Elige la opción **[1] Instalar TODO**.

### Instalación no interactiva

```bash
sudo bash deploy.sh            # app + core + toolchain
sudo bash deploy.sh --no-toolchain
```

### Por componentes

```bash
sudo bash deploy.sh --only-app        # solo Quick Install App
sudo bash deploy.sh --only-core       # solo parche de core
sudo bash deploy.sh --only-toolchain  # solo Rust (rustup + cargo + rustc)
```

### Instalación manual (todos los datos)

Si prefieres copiar los archivos a mano:

```bash
cd Rust-Hestiavp

# 1) Quick Install App
sudo install -d -m 755 /usr/local/hestia/web/src/app/WebApp/Installers/Rust
sudo cp -a app/Rust/. /usr/local/hestia/web/src/app/WebApp/Installers/Rust/
sudo find /usr/local/hestia/web/src/app/WebApp/Installers/Rust -type d -exec chmod 755 {} +
sudo find /usr/local/hestia/web/src/app/WebApp/Installers/Rust -type f -exec chmod 644 {} +

# 2) Comandos CLI de Hestia
sudo install -m 755 core/bin/v-run-cli-cmd     /usr/local/hestia/bin/v-run-cli-cmd
sudo install -m 755 core/bin/v-add-rust-app    /usr/local/hestia/bin/v-add-rust-app
sudo install -m 755 core/bin/v-delete-rust-app /usr/local/hestia/bin/v-delete-rust-app

# 3a) Plantillas nginx reverse proxy (stack nginx + php-fpm)
sudo install -d -m 755 /usr/local/hestia/data/templates/web/nginx/php-fpm
sudo install -m 644 core/templates/nginx/php-fpm/rust.tpl  /usr/local/hestia/data/templates/web/nginx/php-fpm/rust.tpl
sudo install -m 644 core/templates/nginx/php-fpm/rust.stpl /usr/local/hestia/data/templates/web/nginx/php-fpm/rust.stpl

# 3b) Plantillas nginx PROXY (stack Apache2 + nginx proxy)
sudo install -m 644 core/templates/nginx/rust.tpl  /usr/local/hestia/data/templates/web/nginx/rust.tpl
sudo install -m 644 core/templates/nginx/rust.stpl /usr/local/hestia/data/templates/web/nginx/rust.stpl

# 4) Parche de HestiaApp.php (idempotente)
sudo python3 core/patch_hestiaapp.py \
  /usr/local/hestia/web/src/app/System/HestiaApp.php \
  core/HestiaApp-rust-methods.php

# 5) Toolchain Rust
sudo bash scripts/install-rust-toolchain.sh

# 6) Reiniciar el panel (best effort)
sudo systemctl restart hestia || true
```

---

## Qué instala (todos los datos)

| Componente | Destino |
| --- | --- |
| Quick Install App (instalador, logo, starter Axum) | `/usr/local/hestia/web/src/app/WebApp/Installers/Rust/` |
| `v-run-cli-cmd` (whitelist + `cargo`/`rustc`) | `/usr/local/hestia/bin/v-run-cli-cmd` |
| `v-add-rust-app` | `/usr/local/hestia/bin/v-add-rust-app` |
| `v-delete-rust-app` | `/usr/local/hestia/bin/v-delete-rust-app` |
| Plantillas nginx reverse proxy (nginx + php-fpm) | `/usr/local/hestia/data/templates/web/nginx/php-fpm/rust.tpl` y `rust.stpl` |
| Plantillas nginx PROXY (Apache2 + nginx) | `/usr/local/hestia/data/templates/web/nginx/rust.tpl` y `rust.stpl` |
| Métodos `runCargo` / `createRustApp` / `deleteRustApp` / `changeProxyTemplate` | `/usr/local/hestia/web/src/app/System/HestiaApp.php` |
| Toolchain Rust (rustup + stable) | `/usr/local/rustup`, `/usr/local/cargo`, wrappers en `/usr/local/bin/cargo` y `rustc` |
| Backup de archivos modificados | `/root/hestia-rust-backup-<fecha>/` |

---

## Uso

1. Entra al panel de Hestia.
2. **Web** → tu dominio → **Quick Install App**.
3. Elige **Rust** → **Setup** → **Save**.
   - Usa un dominio con `public_html` vacío.
   - El campo de versión de PHP aparece automáticamente; es irrelevante para Rust.
4. Espera la compilación (la primera vez descarga crates y tarda varios minutos).
5. Prueba:
   - `https://<dominio>/` → página de estado **Rust + Axum · HestiaCP Quick Install App**
   - `https://<dominio>/health` → `ok`
   - `https://<dominio>/api/status` → JSON con dominio, host, socket y uptime

### Servicio systemd

```bash
systemctl status 'hestia-rust-<user>-<dominio>.service'
journalctl -u 'hestia-rust-<user>-<dominio>.service' -n 50 --no-pager
```

### Plantilla web incluida

El starter sirve una página HTML de estado (`templates/index.html`) que consulta
`/api/status` cada 10 s y muestra:

- Estado de la app (`Funcionando`)
- Runtime (Rust), versión, framework (Axum), instalador (Quick Install App)
- Dominio, host, servicio, socket y uptime

La plantilla se lee en cada petición desde
`public_html/rust-app/templates/index.html`, así que puedes editarla y recargar
el navegador sin recompilar. Si el archivo no existe, se usa la copia embebida en
el binario.

| Método | Ruta | Respuesta |
| --- | --- | --- |
| `GET` | `/` | Página HTML de estado |
| `GET` | `/health` | `ok` |
| `GET` | `/api/status` | JSON con estado y datos del servicio |

### Stack Apache2 + nginx proxy

Este proyecto soporta los dos stacks de HestiaCP:

| Stack | Web Template | Proxy Template | Plantilla usada |
| --- | --- | --- | --- |
| nginx + php-fpm | `rust` | — | `data/templates/web/nginx/php-fpm/rust.tpl|stpl` |
| Apache2 + nginx proxy | `default` | `rust` | `data/templates/web/nginx/rust.tpl|stpl` |

En el segundo caso el instalador selecciona automáticamente la plantilla proxy
`rust`. Si el dominio ya existía, también puedes aplicarla a mano:

- Panel: **Web → dominio → Proxy Template → rust → Save**
- CLI:
  ```bash
  /usr/local/hestia/bin/v-change-web-domain-proxy-tpl <user> <dominio> rust
  ```

---

## Verificación

```bash
# Probar el socket directamente
curl --unix-socket /home/<user>/web/<dominio>/public_html/rust-app/rust.sock http://localhost/

# Ver el JSON de estado
curl --unix-socket /home/<user>/web/<dominio>/public_html/rust-app/rust.sock http://localhost/api/status

# Plantilla activa: TPL="rust" (nginx-only) o PROXY="rust" (Apache2+nginx)
/usr/local/hestia/bin/v-list-web-domain <user> <dominio> json | grep -iE '"TPL"|"PROXY"'

# Permisos del socket (esperado: srw-rw-rw-)
ls -l /home/<user>/web/<dominio>/public_html/rust-app/rust.sock

# Configuración nginx
nginx -t

# Diagnóstico completo del instalador
sudo bash install.sh   # opción [5] Verificar instalacion
```

---

## Desinstalación

Desde la consola interactiva: opción **[6] Desinstalar**.

O manualmente:

```bash
# Detener/eliminar el servicio de una app concreta
sudo /usr/local/hestia/bin/v-delete-rust-app <user> <dominio>

# Volver la plantilla a "default"
sudo /usr/local/hestia/bin/v-change-web-domain-tpl <user> <dominio> default
```

La desinstalación global elimina la app, los comandos CLI, las plantillas nginx y
los servicios `hestia-rust-*.service`. Restaura `v-run-cli-cmd` y `HestiaApp.php`
desde el último backup. **No borra** los directorios `public_html/rust-app` de los
dominios.

---

## Estructura del repositorio

```text
Rust-Hestiavp/
├── install.sh                              # Consola interactiva (Pochii-DEV)
├── deploy.sh                               # Instalador no interactivo
├── README.md
├── LICENSE
├── app/
│   └── Rust/                               # Quick Install App
│       ├── RustSetup.php                   # Installer (API 1.10.10)
│       ├── rust-logo.svg                   # Thumbnail (<=300px)
│       └── starter/
│           ├── Cargo.toml                  # Axum 0.8 + Tokio + serde_json
│           ├── src/main.rs                 # Server en UnixListener + endpoints
│           └── templates/
│               └── index.html              # Página de estado (editable)
├── core/
│   ├── bin/
│   │   ├── v-run-cli-cmd                   # 1.10.10 + cargo/rustc en whitelist
│   │   ├── v-add-rust-app                  # Crea/inicia el servicio systemd
│   │   └── v-delete-rust-app               # Elimina el servicio systemd
│   ├── templates/nginx/
│   │   ├── rust.tpl                        # PROXY template HTTP (Apache2 + nginx)
│   │   ├── rust.stpl                       # PROXY template HTTPS (Apache2 + nginx)
│   │   └── php-fpm/
│   │       ├── rust.tpl                    # Web template HTTP (nginx + php-fpm)
│   │       └── rust.stpl                   # Web template HTTPS (nginx + php-fpm)
│   ├── HestiaApp-rust-methods.php          # runCargo/createRustApp/deleteRustApp
│   ├── HestiaApp-proxy-method.php          # changeProxyTemplate
│   └── patch_hestiaapp.py                  # Parcheo idempotente
└── scripts/
    └── install-rust-toolchain.sh           # rustup + stable global
```

---

## Cambios al core de HestiaCP v1.10.10

| Archivo | Cambio |
| --- | --- |
| `bin/v-run-cli-cmd` | Se añaden `cargo` y `rustc` a la lista blanca de comandos. |
| `bin/v-add-rust-app` | Nuevo comando: valida usuario/dominio, genera la unidad systemd, la habilita y la reinicia. |
| `bin/v-delete-rust-app` | Nuevo comando: para, deshabilita y elimina la unidad systemd. |
| `web/src/app/System/HestiaApp.php` | Se añaden `runCargo()`, `createRustApp()`, `deleteRustApp()` y `changeProxyTemplate()`; timeout de 300 s a 900 s. |
| `data/templates/web/nginx/php-fpm/rust.tpl` / `.stpl` | Plantillas web de reverse proxy al socket (stack nginx + php-fpm). |
| `data/templates/web/nginx/rust.tpl` / `.stpl` | Plantillas PROXY de reverse proxy al socket (stack Apache2 + nginx proxy). |
| `web/src/app/WebApp/Installers/Rust/` | Nueva app de Quick Install. |

### Por qué hace falta el parche

En HestiaCP v1.10.10 el Quick Install está pensado solo para apps PHP:

- Recursos admitidos: `archive`, `composer`, `wp`.
- El instalador solo ejecuta comandos vía `bin/v-run-cli-cmd`, cuya whitelist no
  incluía `cargo` ni `rustc`.
- No hay gestión de servicios (systemd) ni plantilla nginx de reverse proxy.

### API 1.10.10 usada

- `RustSetup` extiende `Hestia\WebApp\BaseSetup`.
- `$info` incluye `name`, `group`, `version`, `thumbnail`.
  `supportedPHPVersions` lo añade `BaseSetup` desde
  `$config["server"]["php"]["supported"]`.
- Descubrimiento: `glob(Installers/*/*.php)` con patrón
  `Rust/RustSetup.php` → clase `RustSetup`.
- Hook de instalación: `setupApplication(InstallationTarget $target, array $options)`.

---

## Seguridad y limitaciones

- **Permisos del socket**: el starter crea el socket en modo `0666` para que
  `www-data` (nginx) pueda conectarse. Cualquier proceso local podría hablar con
  la app. Para producción, endurece el starter (`0660` con grupo `www-data`, etc.).
- **Código fuente en `public_html`**: queda protegido porque la plantilla `rust`
  hace proxy de todo al socket. Si vuelves a una plantilla PHP/default, los
  archivos de `public_html/rust-app` podrían quedar accesibles por HTTP.
- **Timeout de build**: se subió a 900 s. En VPS lentos podrías superarlo; compila
  manualmente como el usuario:
  ```bash
  sudo -u <user> -H /usr/local/bin/cargo build --release \
    --manifest-path /home/<user>/web/<dominio>/public_html/rust-app/Cargo.toml
  ```
- **Actualizaciones de HestiaCP**: un update puede sobrescribir
  `bin/v-run-cli-cmd` y `HestiaApp.php`. Tras actualizar, vuelve a ejecutar
  `sudo bash install.sh` (o `deploy.sh`).
- **WebSockets**: la plantilla `rust` no añade `Upgrade`/`Connection` por defecto.
  Añádelas a `rust.tpl`/`rust.stpl` si tu app usa WebSockets y recarga nginx.
- **Un binario por dominio**: el servicio ejecuta `target/release/rust-app`. Si
  cambias el nombre del paquete en `Cargo.toml`, actualiza
  `createRustApp($domain, "<nuevo-binario>")` en `RustSetup.php`.
- **Reinstalar** en un dominio con archivos existentes puede sobrescribir
  `rust-app/`; Hestia muestra el aviso de pérdida de datos.

---

## Solución de problemas

- **La app Rust no aparece en Quick Install App**
  - Comprueba que existe
    `/usr/local/hestia/web/src/app/WebApp/Installers/Rust/RustSetup.php`.
  - Comprueba que hay al menos una versión PHP instalada entre 7.4–8.6
    (`v-list-sys-php`); si no, la app queda deshabilitada.
  - Reinicia el panel (`systemctl restart hestia`) y refresca.
- **"Required PHP version is not supported"**
  - Instala/habilita una versión PHP incluida en `supported` o amplía la lista en
    `RustSetup.php`.
- **Error de compilación / timeout**
  - Verifica `cargo --version` como el usuario y revisa
    `journalctl -u <unidad>` o el mensaje de error devuelto por el instalador.
  - Comprueba conectividad a `crates.io`.
- **502 Bad Gateway**
  - El servicio no está corriendo o el socket no existe:
    `systemctl status 'hestia-rust-...'` y `journalctl -u 'hestia-rust-...'`.
- **Permission denied al conectar al socket**
  - Revisa permisos de `public_html/rust-app/rust.sock` (`srw-rw-rw-`) y de los
    directorios padres (deben permitir traversal a `www-data`).
- **403/404 o se sirve el código fuente**
  - La plantilla activa no es `rust`.
  - En **nginx + php-fpm**: `v-change-web-domain-tpl <user> <dominio> rust`.
  - En **Apache2 + nginx proxy**: `v-change-web-domain-proxy-tpl <user> <dominio> rust`
    (o panel → Proxy Template → rust).
  - Comprueba `v-list-web-domain <user> <dominio> json | grep -iE '"TPL"|"PROXY"'`.
- **La plantilla `rust` no aparece en Proxy Template**
  - Falta instalar `data/templates/web/nginx/rust.tpl` y `rust.stpl`; ejecuta
    `sudo bash install.sh` (opción [1] o [3]) y refresca el panel.

---

## Créditos

Hecho con cariño por **Pochii-DEV** 💜

- Repositorio: <https://github.com/PochiiGreen/Rust-Hestiavp>
- HestiaCP: <https://hestiacp.com/>
- Rust: <https://www.rust-lang.org/>
- Axum: <https://github.com/tokio-rs/axum>

### Referencias técnicas

- Documentación del Quick Install App (v1.10.10):
  <https://hestiacp.com/docs/contributing/quick-install-app>
- Repositorio de ejemplo `hestia-quick-install`:
  <https://github.com/hestiacp/hestia-quick-install>
- Código de HestiaCP etiqueta `1.10.10`:
  <https://github.com/hestiacp/hestiacp/tree/1.10.10>
- Axum `serve::Listener` (implementación para `UnixListener`):
  <https://docs.rs/axum/latest/axum/serve/trait.Listener.html>
- nginx `proxy_pass` con socket Unix:
  <https://nginx.org/en/docs/http/ngx_http_proxy_module.html#proxy_pass>

---

## Licencia

![MIT](https://img.shields.io/badge/License-MIT-22c55e?style=flat-square)

Copyright (c) 2026 PochiiGreen. Ver [LICENSE](LICENSE).
