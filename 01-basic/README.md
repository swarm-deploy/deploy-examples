# First deployment with Swarm Deploy

Deploy one `whoami` service from this public repository on a disposable,
single-node Swarm manager. You need access to GitHub and Docker Hub.
The demo uses the manager's Docker socket and publishes ports 8080 and 8082
without authentication. Use an isolated host.

Keep this example limited to the first deployment. Optional service settings
and integrations belong in the [separate examples](../README.md).

## Start the controller

Run these commands from the repository root.

```sh
cd 01-basic
# On a fresh, dedicated Docker Engine only, initialize the manager first:
# docker swarm init
docker node update --label-add swarm-deploy.data=true "$(docker info --format '{{.Swarm.NodeID}}')"
docker stack deploy --detach=false -c docker-compose.yaml swarm-deploy
```

The label pins the controller to the manager that holds its local SQLite volume.

## Verify the first sync

Wait for the first Git sync. Open
[basic-whoami](http://localhost:8080/stacks/basic-whoami) to see the Git
revision and deployment status. Check the replica count on the manager.

```sh
docker stack services basic-whoami
```

Look for `basic-whoami_whoami` with `1/1` replicas. If the stack has not
appeared yet, check `docker service logs swarm-deploy_swarm-deploy`.

## Stop the demo

Remove the controller first so it stops reconciling the workload.

```sh
docker stack rm --detach=false swarm-deploy
docker stack rm --detach=false basic-whoami
```

The local SQLite volume and the node label remain on the manager.
