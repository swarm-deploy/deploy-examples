# Cron Controller integration

This reference enables the **Cron** UI page, HTTP API, and read-only Assistant
tools in Swarm Deploy by connecting to an external
[Cron Controller](https://github.com/swarm-deploy/cron-controller) over mutual
TLS.

## Configuration

Add the contents of [`swarm-deploy.yaml`](./swarm-deploy.yaml) to the Swarm
Deploy configuration, and mount the CA certificate and Swarm Deploy client
certificate/key as Docker secrets (`/run/secrets/cron-ca.pem`,
`/run/secrets/swarm-deploy-client.pem`, `/run/secrets/swarm-deploy-client.key`).
Omit `cron` (or leave `cron.endpoint` empty) to disable the integration.

Do not commit private keys to Git. Provision separate client and server
certificates with matching DNS SANs (`cron-controller` for the server,
`swarm-deploy` for the client) and keep `9443` on an internal overlay network.

## Deploying Cron Controller and a scheduled service

See [`cron-controller.yaml`](./cron-controller.yaml) and
[`docker-compose.yaml`](./docker-compose.yaml) for:

- Pinning Cron Controller to a dedicated Swarm manager node with local SQLite
  storage and `stop-first` updates.
- Defining a scheduled Swarm service with `replicas: 0`, explicit
  `restart_policy.condition: none`, `org.swarm-deploy.cron.schedule`, and
  `replicasManaged: "false"` / `selfHeal: "false"` when managed by Swarm Deploy.
