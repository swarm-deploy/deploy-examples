# Try Swarm Deploy with a public demo repository

This example deploys a single `whoami` service from the public
`swarm-deploy/deploy-examples` repository. The repository is managed by the
Swarm Deploy project and is intended only as desired state for this disposable
demo. Use a dedicated single-node Swarm manager with access to GitHub and Docker
Hub. The controller uses the manager's Docker socket and publishes ports 8080
and 8082. The demo needs no Git account, application secrets, or API key.

From the repository root:

```sh
cd 01-basic
# On a fresh, dedicated Docker Engine only, initialize the manager first:
# docker swarm init
docker node update --label-add swarm-deploy.data=true "$(docker info --format '{{.Swarm.NodeID}}')"
docker stack deploy --detach=false -c docker-compose.yaml swarm-deploy
```

The label pins the controller to the manager that holds its local SQLite volume.
Once the controller starts, wait for its first Git sync. Open
[basic-whoami in the UI](http://localhost:8080/stacks/basic-whoami) to see
the Git revision and deployment status. Check that the workload has one running replica:

```sh
docker stack services basic-whoami
```

Look for `basic-whoami_whoami` with `1/1` replicas. If the stack has not appeared
yet, check `docker service logs swarm-deploy_swarm-deploy`.
To try changes in a local Git repository, use the
[test environment](https://github.com/swarm-deploy/swarm-deploy/tree/master/testenv).

To stop the demo, remove the controller first so it stops reconciling:

```sh
docker stack rm --detach=false swarm-deploy
docker stack rm --detach=false basic-whoami
```

For a permanent installation, copy the stack manifests into a repository owned
by your team and change `gitops.git.repository` and `gitops.git.branch` in
`swarm-deploy.yaml`. That repository, rather than this demo repository, should
be the authoritative desired state for your cluster.

## Externally managed replicas

For a service whose replica count is controlled externally, configure Compose deploy
labels independently for automatic repair and replica drift detection:

```yaml
services:
  scheduled-job:
    image: example/job:1.0.0
    deploy:
      replicas: 0
      labels:
        org.swarm-deploy.service.sync.policy.selfHeal: "false"
        org.swarm-deploy.service.sync.policy.selfHeal.replicas: "false"
```

Replica drift detection stays enabled by default. Missing services are still reported;
`selfHeal=false` disables repair, while `selfHeal.replicas=false` suppresses replica
drift events and alerts. See
[drift configuration](https://github.com/swarm-deploy/swarm-deploy/blob/master/docs/drift.md)
for policy precedence and scheduled-service recommendations.

### Optional service hardening

To prevent processes from gaining privileges when executing another program,
use a controller that supports `security_opt` and Docker Engine API 1.44 or
later (Docker Engine 25+). If you set `DOCKER_API_VERSION` on the controller,
check that it is at least 1.44.

In your own copy of this demo, use the following `myapp.yaml` on Linux.
Keep the original file when running the pinned demo version.

```yaml
services:
  whoami:
    image: traefik/whoami:v1.11.0
    security_opt: [no-new-privileges]
```

After synchronization, check the deployed service.

```sh
docker service inspect basic-whoami_whoami --format '{{.Spec.TaskTemplate.ContainerSpec.Privileges.NoNewPrivileges}}'
```

The expected result is `true`.
