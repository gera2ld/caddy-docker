# caddy-gen

Generate Caddy configuration for docker sites automatically.

## Usage

caddy-gen is built into the `gera2ld/caddy` image (see the [root README](../README.md)) and runs alongside Caddy when `CADDY_GEN_ENABLED` is set.

Create a Docker network for all services that are reverse-proxied by Caddy, e.g. `gateway` here.

See `caddy-gen.example.yml` for a full example.

```yaml
services:
  caddy:
    image: gera2ld/caddy
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock
      - ./caddy:/etc/caddy
    environment:
      - CADDY_GEN_ENABLED=1
      - CADDY_GEN_NETWORK=gateway
      - CADDY_GEN_OUTFILE=/etc/caddy/sites/docker-sites.caddy
      - CADDY_GEN_NOTIFY={"command":["caddy","reload","--config","/etc/caddy/Caddyfile"]}
```

Then include the generated `docker-sites.caddy` in your Caddyfile.

```caddy
import path/to/docker-sites.caddy
```

Given a service with the following compose file:

```yaml
services:
  my-service:
    # ...
    labels:
      virtual.bind: |
        80 my-service.example.com
        host:tls {
          internal
        }

networks:
  default:
    external: true
    name: gateway
```

Caddy config will be generated automatically to proxy `my-service.example.com` to `my-service:80`.

## Development

caddy-gen is written in Go.

### Building

Commands live in the root `justfile`; run them from the repo root:

```bash
just build-caddy-gen  # bin/caddy-gen-linux-<arch>
just dev              # run locally
just test
```

### Environment Variables

- `CADDY_GEN_NETWORK`: The Docker network to monitor (default: `gateway`)
- `CADDY_GEN_OUTFILE`: The output file for Caddy configuration (default: `docker-sites.caddy`)
- `CADDY_GEN_NOTIFY`: JSON configuration for notifying Caddy to reload. Without `containerId` the command runs locally, which is what the `gera2ld/caddy` image uses: `{"command":["caddy","reload","--config","/etc/caddy/Caddyfile"]}`. With `containerId` it runs via `docker exec` in that container: `{"containerId":"caddy","workingDir":"/etc/caddy","command":["caddy","reload"]}`

### Label Format

The `virtual.bind` label supports the following format:

```
PORT [PATH] HOSTNAME1 [HOSTNAME2...]
DIRECTIVE1
DIRECTIVE2
```

- `PATH`: Optional path prefix for the reverse proxy
- `PORT`: The port to proxy to
- `HOSTNAME`: One or more hostnames to match
- `DIRECTIVE`: Optional directives, prefixed with `host:` for host-level directives or without prefix for proxy-level directives
