    /**
     * Change the nginx proxy template for a web domain.
     *
     * Used when HestiaCP runs Apache2 behind the nginx proxy
     * (WEB_SYSTEM=apache2, PROXY_SYSTEM=nginx) so the "rust" proxy template
     * can send requests straight to the Rust Unix socket.
     */
    public function changeProxyTemplate(string $domain, string $template): void
    {
        try {
            $this->runUser('v-change-web-domain-proxy-tpl', [$domain, $template]);
        } catch (ProcessFailedException) {
            throw new RuntimeException(
                sprintf('Failed to change proxy template to "%s"', $template),
            );
        }
    }
