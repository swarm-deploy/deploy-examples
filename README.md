# Swarm Deploy examples

Start with [**01-basic**](./01-basic) to deploy one `whoami` service on a
disposable Swarm manager, check the first Git sync and remove the stacks.
No Git credentials, secrets or model API key are required.

The other examples are references. Copy the parts you need into your own
[Swarm Deploy](https://github.com/swarm-deploy/swarm-deploy) installation.

| Task | Example |
| --- | --- |
| Prevent privilege gains with `security_opt` on Linux | [02-service-security](./02-service-security) |
| Show node events and store the journal on a local disk | [03-node-journal](./03-node-journal) |
| Configure the assistant, its model, authentication and storage | [04-assistant](./04-assistant) |
| Connect Cron Controller and let it manage scheduled replicas | [05-cron-controller](./05-cron-controller) |
| Run Codex CLI with bubblewrap in Docker Swarm | [06-codex](./06-codex) |

Only use this public repository as a GitOps source for the disposable demo.
For a permanent installation, point the controller at a repository your team
controls. To test local changes to swarm-deploy, use
[testenv](https://github.com/swarm-deploy/swarm-deploy/tree/master/testenv).

## Adding an example

Keep `01-basic` limited to the first deployment. Put optional settings such
as `security_opt` in the relevant reference, even if the addition is only a
comment or a README snippet. See [contribution rules](./AGENTS.md).
