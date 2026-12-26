# Prevent privilege gains in a Linux service

Use `security_opt` to prevent a process from gaining privileges when it
executes another program. This example requires a swarm-deploy build with
[Swarm security options](https://github.com/swarm-deploy/swarm-deploy/pull/580)
and Docker Engine API 1.44 or later. If the controller sets
`DOCKER_API_VERSION`, it must also be at least 1.44.

Add this service to a Compose file managed by swarm-deploy in your own GitOps
repository. The command below assumes the stack is named `sandbox`.

```yaml
services:
  whoami:
    image: traefik/whoami:v1.11.0
    security_opt: [no-new-privileges]
```

After Git sync, inspect the service on a Swarm manager.

```sh
docker service inspect sandbox_whoami --format '{{.Spec.TaskTemplate.ContainerSpec.Privileges.NoNewPrivileges}}'
```

The expected result is `true`.
