#=========================================================================#
# Rust (Axum) nginx PROXY template - HTTP                                 #
# Para HestiaCP con Apache2 + nginx como proxy (WEB_SYSTEM=apache2,       #
# PROXY_SYSTEM=nginx). Aparece en: Web -> domain -> Proxy Template -> rust #
#=========================================================================#

server {
	listen      %ip%:%proxy_port%;
	server_name %domain_idn% %alias_idn%;
	access_log  /var/log/%proxy_system%/domains/%domain%.log combined;
	access_log  /var/log/%proxy_system%/domains/%domain%.bytes bytes;
	error_log   /var/log/%proxy_system%/domains/%domain%.error.log error;

	include %home%/%user%/conf/web/%domain%/nginx.forcessl.conf*;

	location ~ /\.(?!well-known\/|file) {
		deny all;
		return 404;
	}

	location / {
		proxy_pass http://unix:%docroot%/rust-app/rust.sock:;
		proxy_http_version 1.1;
		proxy_set_header Host $host;
		proxy_set_header X-Real-IP $remote_addr;
		proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
		proxy_set_header X-Forwarded-Proto $scheme;
		proxy_read_timeout 60s;
		proxy_buffering off;
	}

	location /error/ {
		alias %home%/%user%/web/%domain%/document_errors/;
	}

	include %home%/%user%/conf/web/%domain%/nginx.conf_*;
}
