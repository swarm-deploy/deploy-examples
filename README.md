# Swarm Deploy examples

Runnable and reference configurations for
[Swarm Deploy](https://github.com/swarm-deploy/swarm-deploy).

- [`01-basic`](./01-basic) starts a disposable single-node demo and deploys a
  public `whoami` workload from this repository without Git credentials or an
  API key.
- [`02-service-security`](./02-service-security) shows how to prevent privilege
  gains on Linux with a compatible controller and Docker API.
- [`03-node-journal`](./03-node-journal) documents the optional Node Journal
  integration and shows how to keep its SQLite database on a dedicated local
  disk.
- [`04-assistant`](./04-assistant) contains a fuller configuration reference for
  the optional assistant, notifications, resource rotation, and related
  operational settings.
- [`05-cron-controller`](./05-cron-controller) documents the optional Cron
  Controller integration (plaintext on an internal network or mutual TLS) and the
  scheduled Swarm service contract.

The repository is maintained by the Swarm Deploy project and is suitable as the
desired-state source only for disposable demonstrations. For a permanent
installation, copy the required manifests into a repository owned by your team
and configure that repository as the authoritative GitOps source.

For development and integration testing of the current Swarm Deploy checkout,
use the
[`testenv`](https://github.com/swarm-deploy/swarm-deploy/tree/master/testenv)
from the main repository.
