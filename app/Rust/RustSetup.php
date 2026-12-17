<?php

declare(strict_types=1);

namespace Hestia\WebApp\Installers\Rust;

use Hestia\WebApp\BaseSetup;
use Hestia\WebApp\InstallationTarget\InstallationTarget;

use function file_get_contents;

/**
 * Quick Install App: Rust (Axum)
 *
 * Compatible with Hestia Control Panel v1.10.10.
 *
 * HestiaCP creates ~/web/<domain> with mode 551 (not writable by the user), so
 * the Rust project lives inside the user-writable web root at
 * public_html/rust-app. The installer compiles it with cargo and registers a
 * systemd service (v-add-rust-app). The "rust" nginx template is a pure
 * reverse proxy: every request is forwarded to the per-domain Unix socket, so
 * the source code and the compiled binary are not served as static files.
 */
class RustSetup extends BaseSetup
{
    protected array $info = [
        "name" => "Rust",
        "group" => "framework",
        "version" => "latest",
        "thumbnail" => "rust-logo.svg",
    ];

    protected array $config = [
        "form" => [],
        "database" => false,
        // The starter sources are embedded in this installer folder and copied
        // with createFile(), so no archive/composer/wp resource is required.
        "resources" => [],
        "server" => [
            "nginx" => [
                "template" => "rust",
            ],
            "php" => [
                // HestiaCP v1.10.10 requires at least one supported PHP version
                // for an app to be installable, even for a non-PHP app.
                "supported" => ["7.4", "8.0", "8.1", "8.2", "8.3", "8.4", "8.5", "8.6"],
            ],
        ],
    ];

    protected function setupApplication(InstallationTarget $target, array $options): void
    {
        $domain = $target->domain->domainName;

        // ~/web/<domain>/public_html/rust-app
        $projectDir = $target->getDocRoot("rust-app");

        $this->appcontext->addDirectory($projectDir);
        $this->appcontext->addDirectory($projectDir . "/src");
        $this->appcontext->addDirectory($projectDir . "/templates");

        $this->appcontext->createFile(
            $projectDir . "/Cargo.toml",
            file_get_contents(__DIR__ . "/starter/Cargo.toml"),
        );
        $this->appcontext->createFile(
            $projectDir . "/src/main.rs",
            file_get_contents(__DIR__ . "/starter/src/main.rs"),
        );
        $this->appcontext->createFile(
            $projectDir . "/templates/index.html",
            file_get_contents(__DIR__ . "/starter/templates/index.html"),
        );

        // Compile the Axum starter as the target user (cargo is whitelisted in
        // the patched v-run-cli-cmd and Rust is installed system-wide).
        $this->appcontext->runCargo([
            "build",
            "--release",
            "--manifest-path",
            $projectDir . "/Cargo.toml",
        ]);

        // Create + enable + start the systemd unit and expose the socket.
        $this->appcontext->createRustApp($domain, "rust-app");

        // Apache2 + nginx proxy stack (WEB_SYSTEM=apache2, PROXY_SYSTEM=nginx):
        // BaseSetup only changes the Apache2 template, so select the "rust"
        // nginx PROXY template so requests go straight to the Rust socket.
        if (!empty($_SESSION["PROXY_SYSTEM"])) {
            $this->appcontext->changeProxyTemplate($domain, "rust");
        }
    }
}
