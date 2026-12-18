# caddy

This is an unofficial build for caddy, with additional features:

- DNS challenge for SSL
- Add Cloudflare IP ranges to trusted proxies
- [Caddy Gen](caddy-gen/) to generate configuration automatically when a service is up or down

## Layout

- `Dockerfile`: the image, packaging the caddy and caddy-gen binaries from `bin/`
- `caddy/`: `build.sh`, which builds Caddy with plugins via xcaddy, and the image's `entry-point.sh`
- `caddy-gen/`: the caddy-gen Go module
- `justfile`: all build, test and dev commands, used locally and in CI
- `check.sh`: run on a schedule to dispatch a build when Caddy publishes a release

## Build

```bash
just test                       # test caddy-gen
just build 2.10.2               # caddy + caddy-gen for amd64 and arm64 into bin/ (xcaddy needs linux/amd64)
just image 2.10.2               # build the image for this machine from bin/
```

CI (`.github/workflows/build.yml`) builds and pushes `gera2ld/caddy:latest` and `gera2ld/caddy:<version>` when `check.sh` dispatches a new Caddy release, or when run manually with a version. To ship a caddy-gen change, run it manually with the current Caddy version.

## Usage

```yaml
services:
  caddy:
    image: gera2ld/caddy:latest
    restart: always
    ports:
      - 80:80
      - 443:443
      - 443:443/udp
    volumes:
      - caddy_data:/data
      - ./site:/srv
      - ./caddy:/etc/caddy

      # Needed by caddy-gen
      - /var/run/docker.sock:/var/run/docker.sock

    environment:

      # Needed by caddy-gen
      - CADDY_GEN_ENABLED=1
      - CADDY_GEN_NETWORK=gateway
      - CADDY_GEN_OUTFILE=/etc/caddy/sites/docker-sites.caddy
      - CADDY_GEN_NOTIFY={"command":["caddy","reload","--config","/etc/caddy/Caddyfile"]}

    networks:
      - caddy

volumes:
  caddy_data:

networks:
  caddy:
    external: true
    name: caddy
```
