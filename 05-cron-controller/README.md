# Cron Controller integration

This reference enables the **Cron** UI page, HTTP API, and read-only Assistant
tools in Swarm Deploy by connecting to an external
[Cron Controller](https://github.com/swarm-deploy/cron-controller) over gRPC
(plaintext on a trusted internal overlay network, or mutual TLS).

## Configuration

Add the contents of [`swarm-deploy.yaml`](./swarm-deploy.yaml) to the Swarm
Deploy configuration. Omit `cron` (or leave `cron.endpoint` empty) to disable
the integration.

Mutual TLS (`tls`) is optional:

- **Plaintext on an internal overlay network:** omit `tls` from both
  [`swarm-deploy.yaml`](./swarm-deploy.yaml) (`cron.tls`) and
  [`cron-controller.yaml`](./cron-controller.yaml) (`grpc.tls`), and keep port
  `9443` only on `cron-internal`.
- **Mutual TLS:** set all four fields under `cron.tls` and `grpc.tls`, mount
  the CA certificate and client/server certificates as Docker secrets
  (`/run/secrets/cron-ca.pem`, `/run/secrets/swarm-deploy-client.pem`,
  `/run/secrets/swarm-deploy-client.key`), and provision separate certificates
  with matching DNS SANs (`cron-controller` for the server, `swarm-deploy` for
  the client). Do not commit private keys to Git.

## Deploying Cron Controller and a scheduled service

See [`cron-controller.yaml`](./cron-controller.yaml) and
[`docker-compose.yaml`](./docker-compose.yaml) for:

- Pinning Cron Controller to a dedicated Swarm manager node with local SQLite
  storage and `stop-first` updates.
- Defining a scheduled Swarm service with `replicas: 0`, explicit
  `restart_policy.condition: none`, `org.swarm-deploy.cron.schedule`, and
  `replicasManaged: "false"` / `selfHeal: "false"` when managed by Swarm Deploy.
