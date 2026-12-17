use std::os::unix::fs::PermissionsExt;
use std::path::PathBuf;
use std::sync::OnceLock;
use std::time::{Instant, SystemTime, UNIX_EPOCH};

use axum::{response::Html, routing::get, Json, Router};
use serde_json::json;
use tokio::net::UnixListener;

const EMBEDDED_INDEX: &str = include_str!("../templates/index.html");
const APP_VERSION: &str = env!("CARGO_PKG_VERSION");

static START: OnceLock<Instant> = OnceLock::new();

/// Read the HTML template from RUST_TEMPLATE (or templates/index.html) so it
/// can be edited without recompiling. Falls back to the embedded copy.
fn index_template() -> String {
    let path =
        std::env::var("RUST_TEMPLATE").unwrap_or_else(|_| "templates/index.html".to_string());

    std::fs::read_to_string(&path).unwrap_or_else(|_| EMBEDDED_INDEX.to_string())
}

async fn index() -> Html<String> {
    Html(index_template())
}

async fn health() -> &'static str {
    "ok\n"
}

async fn api_status() -> Json<serde_json::Value> {
    let uptime = START
        .get()
        .map(|start| start.elapsed().as_secs())
        .unwrap_or(0);

    let hostname = std::env::var("HOSTNAME").unwrap_or_else(|_| {
        std::fs::read_to_string("/etc/hostname")
            .map(|s| s.trim().to_string())
            .unwrap_or_else(|_| "desconocido".to_string())
    });

    let domain = std::env::var("HESTIA_DOMAIN").unwrap_or_else(|_| "desconocido".to_string());
    let socket = std::env::var("RUST_SOCKET").unwrap_or_else(|_| "rust.sock".to_string());
    let timestamp = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map(|d| d.as_secs())
        .unwrap_or(0);

    Json(json!({
        "ok": true,
        "status": "Funcionando",
        "app": "Rust + Axum",
        "installer": "HestiaCP Quick Install App",
        "framework": "Axum",
        "runtime": "Rust",
        "version": APP_VERSION,
        "domain": domain,
        "hostname": hostname,
        "socket": socket,
        "uptime_seconds": uptime,
        "timestamp": timestamp,
    }))
}

#[tokio::main]
async fn main() -> std::io::Result<()> {
    let _ = START.set(Instant::now());

    // The systemd unit (v-add-rust-app) sets RUST_SOCKET to
    // ~/web/<domain>/public_html/rust-app/rust.sock. The nginx "rust" template
    // proxies every request to that socket.
    let socket_path = std::env::var("RUST_SOCKET").unwrap_or_else(|_| "rust.sock".to_string());
    let socket_path = PathBuf::from(socket_path);

    // Remove a stale socket left over by a previous run/restart.
    if socket_path.exists() {
        let _ = std::fs::remove_file(&socket_path);
    }

    let listener = UnixListener::bind(&socket_path)?;

    // The socket lives inside the web root. nginx (www-data) must be able to
    // connect to it, hence 0666. See README for hardening notes.
    std::fs::set_permissions(&socket_path, std::fs::Permissions::from_mode(0o666))?;

    let app = Router::new()
        .route("/", get(index))
        .route("/health", get(health))
        .route("/api/status", get(api_status));

    axum::serve(listener, app).await
}
