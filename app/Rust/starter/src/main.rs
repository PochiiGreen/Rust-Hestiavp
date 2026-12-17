use std::os::unix::fs::PermissionsExt;
use std::path::PathBuf;

use axum::{routing::get, Router};
use tokio::net::UnixListener;

async fn index() -> &'static str {
    "Hello from Rust + Axum on HestiaCP!\n"
}

async fn health() -> &'static str {
    "ok\n"
}

#[tokio::main]
async fn main() -> std::io::Result<()> {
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

    // The socket lives inside the user's home. nginx (www-data) must be able
    // to connect to it, hence 0666. See README for hardening notes.
    std::fs::set_permissions(&socket_path, std::fs::Permissions::from_mode(0o666))?;

    let app = Router::new()
        .route("/", get(index))
        .route("/health", get(health));

    axum::serve(listener, app).await
}
