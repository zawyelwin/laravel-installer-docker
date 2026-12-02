FROM node:26-trixie-slim AS node
FROM rust:1.100-slim-trixie AS rust

FROM php:8.5-cli-trixie

# Laravel CLI version (https://github.com/laravel/cli-releases)
ARG CLI_VERSION="0.3.0"
ARG TARGETARCH

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# Set working directory
WORKDIR /app

# Install system dependencies; gcc and libc6-dev are the linker Rust needs to build apps
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    gcc \
    git \
    libc6-dev \
    libpq-dev \
    libssl-dev \
    pkg-config \
    unzip \
    xz-utils \
    zip \
    && docker-php-ext-install pdo_mysql pdo_pgsql pcntl \
    && rm -rf /var/lib/apt/lists/*

# Install composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Install Node.js LTS (Debian's packaged Node is too old for the Laravel frontend tooling)
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

# Install Rust, needed by `laravel new --rust`
ENV RUSTUP_HOME=/usr/local/rustup \
    CARGO_HOME=/usr/local/cargo \
    PATH=/usr/local/cargo/bin:$PATH
COPY --from=rust /usr/local/rustup /usr/local/rustup
COPY --from=rust /usr/local/cargo /usr/local/cargo

VOLUME ["/composer/cache", "/usr/local/cargo/registry"]

# Set Composer home to use the cache volume
ENV COMPOSER_CACHE_DIR=/composer/cache

# Install Laravel CLI from the release tarball, verified against its published checksum
RUN case "${TARGETARCH}" in \
        amd64) target="x86_64-unknown-linux-gnu" ;; \
        arm64) target="aarch64-unknown-linux-gnu" ;; \
        *) echo "Unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
    esac \
    && archive="laravel-cli-${target}.tar.xz" \
    && url="https://github.com/laravel/cli-releases/releases/download/v${CLI_VERSION}/${archive}" \
    && curl -fsSL -o "/tmp/${archive}" "${url}" \
    && expected="$(curl -fsSL "${url}.sha256" | cut -d' ' -f1)" \
    && echo "${expected}  /tmp/${archive}" | sha256sum -c - \
    && tar -xJf "/tmp/${archive}" -C /tmp \
    && install -m 0755 "/tmp/laravel-cli-${target}/laravel" /usr/local/bin/laravel \
    && rm -rf /tmp/*

# Create an entrypoint script
COPY docker-entrypoint.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

# Set the entrypoint
ENTRYPOINT ["docker-entrypoint.sh"]

# Default command
CMD ["laravel"]
