# Maintaining deployment examples

## Keep the first deployment small

`01-basic` is a public GitOps source. Keep one `whoami` service and only the
steps needed to start the pinned controller, verify sync and stop the demo.
Apply this rule to manifests, comments and documentation alike.

Do not put optional features in `01-basic`, even behind comments or an
“optional” heading. Put `security_opt` in `02-service-security`, Node Journal
in `03-node-journal`, assistant settings in `04-assistant` and scheduled
replica policies in `05-cron-controller`.

## Updating a reference

- Extend the example that owns the task. Add a numbered directory and a link
  in the root README only for a distinct use case.
- Say what to copy, which prerequisites or placeholders need attention and
  how to check the result. Link to the main project's guides for full options.
- Check settings against the pinned release. If a feature needs a newer build,
  keep it out of the active configuration and state the requirement next to it.
  Link companion PRs in the PR description.
- Use placeholders for credentials. Keep private keys and tokens out of Git.

## Before opening a PR

- Check links, file paths and YAML snippets. Run `docker stack config -c <file>`
  on changed controller stack files.
- Run `sd lint 04-assistant/swarm-deploy.yaml` for the assistant reference.
  Test changed optional blocks both disabled and enabled on a compatible build.
- For `01-basic`, run `sd lint` on a temporary copy of `swarm-deploy.yaml` at
  the repository root so the Git paths resolve. Expect one stack
  (`basic-whoami`) and one service (`whoami`). A zero-stack result misses the
  workload. Remove the temporary copy afterwards.
- Check partial runtime snippets in a complete configuration. Report the
  checks run and distinguish static validation from a live Swarm deployment.
