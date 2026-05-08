# stack-template

Starter scaffold for a Docker Compose stack that sits behind a Traefik reverse proxy on a shared external network.

## What's in the box

- `Makefile` — `make help` lists everything. Common targets: `up`, `down`, `restart`, `bounce`, `pull`, `update`, `logs`, `ps`, and `env` (bootstraps `.env` from `env.example`).
- `env.example` — template for the `.env` file. Includes the Traefik knobs (`APP_HOST`, `TRAEFIK_NETWORK`, `TRAEFIK_ENTRYPOINT`) any Traefik-fronted service needs.
- `.gitignore` — keeps real `.env` files out of git.

You'll need to add your own `compose.yml`.

## Using this template

1. Copy the directory to a new stack location.
2. `make env` to create `.env` from `env.example`, then edit `.env` with real values.
3. Drop in a `compose.yml`. For Traefik-routed services, attach the service to the external `traefik` network and add the standard labels:
   ```yaml
   networks:
     - default
     - traefik
   labels:
     - "traefik.enable=true"
     - "traefik.docker.network=${TRAEFIK_NETWORK}"
     - "traefik.http.routers.<name>.rule=Host(`${APP_HOST}`)"
     - "traefik.http.routers.<name>.entrypoints=${TRAEFIK_ENTRYPOINT}"
     - "traefik.http.routers.<name>.tls=true"
     - "traefik.http.services.<name>.loadbalancer.server.port=<container-port>"
   ```
   And declare the network as external at the bottom of the file:
   ```yaml
   networks:
     traefik:
       external: true
       name: ${TRAEFIK_NETWORK}
   ```
4. `make up`.

## Assumptions

- A Traefik instance is already running and is attached to the Docker network named in `TRAEFIK_NETWORK` (defaults to `cluster-network-pool`).
- If that network does not exist, `docker compose up` will fail with `network not found` — create it first or remove the Traefik bits from `compose.yml`.
