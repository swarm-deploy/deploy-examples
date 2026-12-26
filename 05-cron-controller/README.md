# Connect Cron Controller

Use this reference to show scheduled runs on the **Cron** page and make
them available to the assistant. [Cron Controller](https://github.com/swarm-deploy/cron-controller)
connects to a Swarm manager and exposes gRPC on a private overlay network.

## Connect the services

1. Create the external overlay network `cron-internal` and attach both
   controllers. Keep port `9443` private.
2. Pin Cron Controller to one manager with the label `cron-controller.data=true`
   and a writable local directory at `/mount/cron-controller`. Replace
   `postgres-backup:latest` in [docker-compose.yaml](./docker-compose.yaml)
   with your backup image before using the example.
3. Mount [cron-controller.yaml](./cron-controller.yaml) on Cron Controller.
   Merge [swarm-deploy.yaml](./swarm-deploy.yaml) into the swarm-deploy
   runtime configuration. Choose the same transport on both sides.

**Mutual TLS** is configured in the example. Mount the following Docker
secrets under `/run/secrets/`. Each certificate must include the indicated
DNS name in its subject alternative names.

| Service | DNS name | Secrets |
| --- | --- | --- |
| Cron Controller | `cron-controller` | `cron-ca.pem`, `cron-server.pem`, `cron-server.key` |
| swarm-deploy | `swarm-deploy` | `cron-ca.pem`, `swarm-deploy-client.pem`, `swarm-deploy-client.key` |

For **plaintext** on a trusted network, remove both `grpc.tls` and `cron.tls`.
Also remove the TLS secret mounts and declarations from Compose.

## Let the scheduler control replicas

The `nightly-backup` service starts at zero replicas. Cron Controller starts
the task at midnight in Moscow. The restart condition `none` keeps Swarm
from repeating it after it exits.

When swarm-deploy manages the service, keep both deploy labels from
[docker-compose.yaml](./docker-compose.yaml).

- `org.swarm-deploy.service.sync.policy.replicasManaged: "false"` gives the
  scheduler control over replicas during deployments and suppresses replica
  drift alerts. Setting only `selfHeal.replicas: "false"` suppresses replica
  drift detection but leaves deployment ownership with swarm-deploy.
- `org.swarm-deploy.service.sync.policy.selfHeal: "false"` disables automatic
  repair. A missing service can still be reported.

After sync, open **Cron** and look for `nightly-backup`. Check the run history
after the scheduled time. See [replica ownership](https://github.com/swarm-deploy/swarm-deploy/blob/master/docs/drift.md#replica-ownership-during-deployments)
for updates during an active run.
