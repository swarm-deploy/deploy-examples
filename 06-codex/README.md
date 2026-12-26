# Run Codex CLI in Docker Swarm with bubblewrap

[Compose service](./compose.yaml) · [Seccomp profile](./codex-seccomp.json) · [Startup check](./start.sh)

Run one disposable Codex CLI task with its Linux sandbox enabled. At startup,
Codex runs a sandboxed command that checks its AppArmor label and creates and
removes a file in `/workspace`. This check needs no login or model request.
Once it passes, you can start an interactive session with `docker exec`.

## What the service allows

The container runs as the non-root `node` user with a read-only root filesystem,
all capabilities dropped and `no-new-privileges`. It publishes no ports and
mounts no Docker socket. The home directory, workspace and `/tmp` use tmpfs.
**Replacing the task discards the login and all work.**

The [profile](./codex-seccomp.json) modifies [Moby's default seccomp profile
v0.2.3](https://github.com/moby/profiles/blob/seccomp/v0.2.3/seccomp/default.json)
([Apache 2.0](./LICENSE-moby)). The last 16 rules allow two `clone` flag
combinations, eleven `mount` flag combinations, `unshare(CLONE_NEWUSER)`,
`umount2(MNT_DETACH)` and `pivot_root`. They apply to the entire service.
Review them again when changing the kernel, Docker, bubblewrap or Codex.

**`apparmor=unconfined` removes Docker's AppArmor protection for this service,
including the parent Codex process.** Use a dedicated test node. Keep Ubuntu's
user namespace restrictions and the host profile for `/usr/bin/bwrap` enabled.
The task exits if the sandboxed process lacks the `unpriv_bwrap (enforce)` label.

## Deploy

Use an Ubuntu x86-64 Swarm node with the above AppArmor profile, Docker
Engine API 1.44+ and a swarm-deploy build containing
[service security options](https://github.com/swarm-deploy/swarm-deploy/pull/580).
The controller pinned in `01-basic` is too old for this example.

1. Copy `06-codex/` to the root of your own deployment repository. From that
   root, build and push the [image](./Dockerfile). Replace `registry.example.com`
   with a registry your node can pull from and set the same image reference
   in [compose.yaml](./compose.yaml).

   ```sh
   image=registry.example.com/codex-swarm:0.177.1-1
   docker build --platform linux/amd64 -t "$image" ./06-codex
   docker push "$image"
   ```

2. On a manager, label one eligible node. Replace `NODE` with its name or ID.

   ```sh
   docker node update --label-add codex-sandbox=true NODE
   ```

3. Append the `codex-demo` entry from [stacks.yaml](./stacks.yaml) to your
   controller's stack list and commit the files. Let swarm-deploy sync them.
   Its [Compose converter](https://github.com/swarm-deploy/swarm-deploy/blob/master/docs/compose-converter.md#service-security-options)
   sends the seccomp profile bytes to Swarm. Workers need no copy of the JSON.
   Running `docker stack deploy` directly skips this converter.

## Verify and sign in

On the manager, find the node running the task and check the startup log.

```sh
docker service ps --no-trunc codex-demo_codex
docker service logs codex-demo_codex
```

Wait for `Codex sandbox ready: unpriv_bwrap (enforce), workspace writable`.
If the check fails, verify the host profile and the service security options
before retrying. Do not disable the inner sandbox to get past the check.

To verify which profile Swarm received, compare these hashes on the manager
from the same revision of your deployment repository. They should match.

```sh
sha256sum 06-codex/codex-seccomp.json
docker service inspect codex-demo_codex \
  | jq -er '.[0].Spec.TaskTemplate.ContainerSpec.Privileges.Seccomp.Profile' \
  | base64 -d | sha256sum
```

On the node running the task, sign in with a device code and open Codex.

```sh
cid=$(docker ps -q --filter label=com.docker.swarm.service.name=codex-demo_codex)
docker exec -it "$cid" codex login --device-auth
docker exec -it "$cid" codex --sandbox workspace-write
```

To clean up, run `docker exec "$cid" codex logout` on the task node. Remove
the stack entry, wait for the controller to sync, then run
`docker stack rm codex-demo` and `docker node update --label-rm codex-sandbox NODE`
on the manager.
