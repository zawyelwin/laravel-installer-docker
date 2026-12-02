# Laravel Installer Docker Image

[![Docker Build](https://img.shields.io/docker/cloud/build/zylwin/laravel-installer)](https://hub.docker.com/repository/docker/zylwin/laravel-installer)
[![Docker Pulls](https://img.shields.io/docker/pulls/zylwin/laravel-installer)](https://hub.docker.com/repository/docker/zylwin/laravel-installer)

This repository contains Docker image for the [Laravel CLI](https://github.com/laravel/cli), providing a convenient way to create Laravel projects for those who use docker as their development environment.

The image can create both [Laravel for PHP](https://laravel.com/docs/installation) and [Laravel for Rust](https://laravel.com/rust/docs/installation) applications. It ships with PHP 8.5, Composer, Node.js LTS, Rust and Git.

> **Upgrading from 1.x?** Version 2.0 replaces the Composer-based `laravel/installer` with the Laravel CLI. See [Migrating from 1.x](#migrating-from-1x).


## Usage

### Pull the Docker Image

To pull the Docker image from Docker Hub, run:

```sh
docker pull zylwin/laravel-installer:latest
```


Create docker volumes for the Composer and Cargo caches

```sh
docker volume create composer_cache
docker volume create cargo_cache
```

To create a new Laravel project, run the command below. The CLI asks which language you'd like to use:

```sh
docker run -it --rm -v "$(pwd)":/app -v composer_cache:/composer/cache -v cargo_cache:/usr/local/cargo/registry zylwin/laravel-installer new myapp
```

To skip the language question, pass `--php` or `--rust`:

```sh
docker run -it --rm -v "$(pwd)":/app -v composer_cache:/composer/cache -v cargo_cache:/usr/local/cargo/registry zylwin/laravel-installer new myapp --php
docker run -it --rm -v "$(pwd)":/app -v composer_cache:/composer/cache -v cargo_cache:/usr/local/cargo/registry zylwin/laravel-installer new myapp --rust
```

Run `laravel new --help` to see the remaining options, such as `--database`, `--react`, `--vue`, `--livewire` and `--pest`.

### Configuring a Shell Alias

You may wish to configure a shell alias to execute commands more easily:

```sh
alias laravel='docker run -it --rm -v "$(pwd)":/app -v composer_cache:/composer/cache -v cargo_cache:/usr/local/cargo/registry zylwin/laravel-installer'
alias artisan='laravel artisan'
```

Keep the single quotes: they stop `$(pwd)` from being expanded when the alias is defined, so it mounts the folder you are in each time you run the command.

To make sure this is always available, add the aliases to your shell configuration file in your home directory, such as `~/.zshrc` or `~/.bashrc`, and then reload your shell:

```sh
cat >> ~/.zshrc <<'EOF'
alias laravel='docker run -it --rm -v "$(pwd)":/app -v composer_cache:/composer/cache -v cargo_cache:/usr/local/cargo/registry zylwin/laravel-installer'
alias artisan='laravel artisan'
EOF

source ~/.zshrc

laravel new
```

Now you can use the `laravel` command to create a new Laravel project, and run artisan commands from inside the project folder as `artisan` to create models, migrations, controllers etc. Happy Coding!

```sh
cd myapp
artisan make:model Post -m
laravel composer require laravel/sanctum
```

In a Laravel for Rust project, run the application's commands through `laravel` instead of `artisan`, and use `laravel cargo` for Cargo:

```sh
cd myapp
laravel migrate
laravel cargo add serde
```

### Using with Laravel Sail

[Laravel Sail](https://laravel.com/docs/sail) comes pre-installed as a dev dependency in new Laravel projects. Run `sail:install` to publish the `compose.yaml` and configure your Docker services:

```sh
cd myapp

# Publish compose.yaml and configure your Docker services
artisan sail:install

# Start the development environment
./vendor/bin/sail up
```

### Build the Docker Image

Alternatively, If they want to update anything in the Dockerfile, you can clone this repository and build the image locally using:

```sh
git clone https://github.com/zawyelwin/laravel-installer-docker.git

cd laravel-installer-docker

docker buildx build --platform linux/amd64,linux/arm64 --build-arg CLI_VERSION=$CLI_VERSION -t <your-dockerhub-username>/laravel-installer .
```

## Migrating from 1.x

Version 2.0 is a breaking release:

- **New installer.** The image ships the [Laravel CLI](https://github.com/laravel/cli) (`laravel/cli-releases`) instead of the Composer package `laravel/installer`. The CLI asks for a language first, and its `laravel new` options differ: for example, `--dev`, `--git`, `--github`, `--branch`, `--organization`, `--pnpm`, `--bun`, `--yarn` and `-n/--no-interaction` are not available. Pass `--php` or `--rust` to skip the language prompt in scripts. Run `laravel new --help` for the full list.
- **`latest` moved.** `zylwin/laravel-installer:latest` now points at 2.x. To keep the old installer, pin `zylwin/laravel-installer:5.33.0`, the last 1.x image.
- **Image tags.** Images are tagged with the release version (`2.0.0`, `2.0`) and the bundled CLI version prefixed with `cli-` (for example `cli-0.3.0`), instead of the installer version (`5.33.0`).
- **Debian base.** The image is based on `php:8.5-cli-trixie` instead of Alpine, so images built `FROM` it must use `apt-get` instead of `apk`.
- **Bigger image.** The Rust toolchain makes the image considerably larger than 1.x.
- **Cargo cache.** Mount a volume at `/usr/local/cargo/registry` to cache Rust dependencies between runs, as shown above.

# License

This project is licensed under the [MIT license](LICENSE.md).

# Contributing

Contributions are welcome! If you have any improvements or bug fixes, please feel free to open an issue or submit a pull request.

# Acknowledgements

- [Laravel CLI](https://github.com/laravel/cli)
- Documentation referenced from the [Laravel Documentation](https://laravel.com/docs).
- [Laravel Sail](https://laravel.com/docs/sail) 
- [docked](https://github.com/rails/docked)

