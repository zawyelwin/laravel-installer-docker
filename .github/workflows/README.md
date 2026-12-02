# GitHub Actions Setup Guide

This document explains how to set up the required secrets and configure the GitHub Actions workflows.

## Required Secrets

### Docker Hub Authentication

To enable automatic pushing of Docker images to Docker Hub, you need to configure these secrets:

1. **`DOCKERHUB_USERNAME`** - Your Docker Hub username (e.g., `zylwin`)
2. **`DOCKERHUB_TOKEN`** - A Docker Hub access token

#### How to create a Docker Hub access token:

1. Log in to [Docker Hub](https://hub.docker.com)
2. Go to Account Settings → Security
3. Click "New Access Token"
4. Give it a name like "GitHub Actions"
5. Copy the token (you won't see it again!)
6. Add it to your GitHub repository secrets

#### How to add secrets to your repository:

1. Go to your GitHub repository
2. Click on **Settings** tab
3. In the left sidebar, click **Secrets and variables** → **Actions**
4. Click **New repository secret**
5. Add both `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN`

## Workflows Overview

### 1. Docker Build and Push (`docker-build.yml`)

**Triggers:** Push to main/master, tag push, pull requests

**What it does:**
- Builds multi-platform Docker images (linux/amd64, linux/arm64)
- Extracts the Laravel CLI version from the Makefile
- Pushes images to Docker Hub on non-PR events
- Runs a smoke test first (bundled tools, `laravel new --php`, `laravel new --rust`) and only publishes if it passes
- Creates tags: `latest`, `cli-<CLI version>`, semver tags from git tags, and git refs
- Uses GitHub Actions cache for faster builds

### 2. Lint and Validate (`lint.yml`)

**Triggers:** Push to main/master, pull requests

**What it does:**
- Runs Hadolint for Dockerfile best practices
- Runs ShellCheck for shell script validation
- Validates Dockerfile structure and entrypoint script

### 3. Release (`release.yml`)

**Triggers:** Tag push (v*)

**What it does:**
- Creates a GitHub Release with automatic changelog
- Includes Docker image tag and usage instructions
- Extracts Laravel CLI version from Makefile

## Workflow Status Badges

Add these badges to your README.md:

```markdown
[![Docker Build](https://github.com/zawyelwin/laravel-installer-docker/actions/workflows/docker-build.yml/badge.svg)](https://github.com/zawyelwin/laravel-installer-docker/actions/workflows/docker-build.yml)
[![Lint](https://github.com/zawyelwin/laravel-installer-docker/actions/workflows/lint.yml/badge.svg)](https://github.com/zawyelwin/laravel-installer-docker/actions/workflows/lint.yml)
```

### 4. Check Laravel CLI Release (`check-installer-release.yml`)

**Triggers:** Daily schedule, manual dispatch

**What it does:**
- Checks `laravel/cli-releases` for a new Laravel CLI release
- Opens a PR bumping `CLI_VERSION` in the `Dockerfile` and `Makefile`

## Updating the Laravel CLI Version

When a new version of the Laravel CLI is released, the daily check opens a PR for it. To do it by hand:

1. Update `CLI_VERSION` in the `Makefile` and the `Dockerfile`
2. Merge to `main`; the image is published as `latest` and `cli-<version>`
3. To cut a release of this image, tag it: `git tag -a v2.0.1 -m "Release v2.0.1"`
4. Push the tag: `git push origin v2.0.1`; the workflows publish `2.0.1` and `2.0` and create the GitHub Release

## Testing Workflows Locally

You can test workflows locally using [act](https://github.com/nektos/act):

```bash
# Install act
brew install act

# Run workflows locally
act push
act pull_request
```

## Troubleshooting

### Docker Hub authentication fails
- Verify `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN` secrets are set correctly
- Ensure the token has "Read, Write, Delete" permissions
- Check that your Docker Hub account is active

### Multi-platform builds fail
- The workflows use QEMU emulation which may be slow
- Build times are typically 5-15 minutes for multi-platform builds
