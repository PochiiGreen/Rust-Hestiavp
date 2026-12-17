    /**
     * Run a cargo command as the current Hestia user.
     *
     * Cargo/Rust are installed system-wide by scripts/install-rust-toolchain.sh
     * and whitelisted in the patched bin/v-run-cli-cmd.
     */
    public function runCargo(array $arguments): HestiaCommandResult
    {
        try {
            return $this->runUser('v-run-cli-cmd', ['/usr/local/bin/cargo', ...$arguments]);
        } catch (ProcessFailedException $exception) {
            $process = $exception->getProcess();
            $output = trim($process->getOutput());

            throw new RuntimeException(
                sprintf(
                    'Failed to run cargo command "%s"%s',
                    $process->getCommandLine(),
                    $output !== '' ? ': ' . $output : '',
                ),
            );
        }
    }

    /**
     * Create, enable and start the systemd service for a Rust web app.
     */
    public function createRustApp(string $domain, string $binary = 'rust-app'): void
    {
        try {
            $this->runUser('v-add-rust-app', [$domain, $binary]);
        } catch (ProcessFailedException) {
            throw new RuntimeException('Failed to create Rust application service');
        }
    }

    /**
     * Stop, disable and remove the systemd service for a Rust web app.
     */
    public function deleteRustApp(string $domain): void
    {
        try {
            $this->runUser('v-delete-rust-app', [$domain]);
        } catch (ProcessFailedException) {
            throw new RuntimeException('Failed to remove Rust application service');
        }
    }
