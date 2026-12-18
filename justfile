# Binaries go to bin/<name>-linux-<arch>, which Dockerfile copies into the image.

host_arch := if arch() == "aarch64" { "arm64" } else { "amd64" }

default:
  @just --list

# Build caddy with plugins (xcaddy runs on linux/amd64 only)
build-caddy version arch=host_arch:
  CADDY_VERSION=v{{version}} GOOS=linux GOARCH={{arch}} caddy/build.sh

# Build caddy-gen
build-caddy-gen arch=host_arch:
  cd caddy-gen && CGO_ENABLED=0 GOOS=linux GOARCH={{arch}} \
    go build -ldflags '-s -w' -trimpath -o ../bin/caddy-gen-linux-{{arch}} ./cmd/caddygen

# Build all binaries for every image platform
build version:
  just build-caddy {{version}} amd64
  just build-caddy {{version}} arm64
  just build-caddy-gen amd64
  just build-caddy-gen arm64

# Build the image locally for this machine, from binaries already in bin/
image version:
  docker build --build-arg CADDY_VERSION={{version}} -t gera2ld/caddy:{{version}} .

# Run caddy-gen locally
dev:
  cd caddy-gen && go run ./cmd/caddygen

# Test caddy-gen
test:
  cd caddy-gen && go vet ./... && go test ./...
