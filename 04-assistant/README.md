# Basic configuration example

This example contains basic configurations for deploy public repositories.
- `pull` mode
- non-auth polling
- init jobs (for secrets rotation)
- UI and API on `8080` port (`GET /api/v1/stacks`, `POST /api/v1/sync`, `GET /api/v1/events`, `GET /api/v1/services`, `POST /api/v1/assistant/chat`)
- event history persisted on disk with `event.history.capacity` limit
- optional UI/API basic authentication via `web.security.authentication.basic.htpasswdFile`
- optional AI assistant (`assistant.enabled`) with long-poll chat API
- Health Server on `8082` port

Your steps:
- Optional for UI/API auth: create htpasswd secret, for example
  `docker run --rm httpd:2.4-alpine htpasswd -nbB admin change-me | docker secret create basic.htpasswd -`
- Run `docker stack deploy --with-registry-auth -c docker-compose.yaml swarm-deploy --detach=false`

## Assistant storage

By default, the assistant shares the main SQLite file. To give it its own file,
uncomment `assistant.databasePath` in `swarm-deploy.yaml` and restart Swarm Deploy.
The example path is relative to the runtime configuration and uses the existing
persistent volume. Each file keeps its own data.

Use a Swarm Deploy version that includes [dedicated assistant storage](https://github.com/swarm-deploy/swarm-deploy/pull/480).

## Service retrieval

The example uses `assistant.model.embeddingName: ""`: service context is retrieved lexically,
without embedding-provider requests. Omitting the field has the same effect. To enable semantic
retrieval, set an explicit embedding model supported by the configured OpenAI-compatible endpoint.
An empty value no longer falls back to `assistant.model.name`; deployments that relied on that
behavior must now set the embedding model explicitly.

Disabling embeddings leaves the saved cache untouched and skips background embedding updates.
After re-enabling and restarting, a valid cache can be reused. Missing or stale vectors keep
retrieval lexical until service-catalog updates rebuild the affected entries.

## Reasoning effort

Set `assistant.model.openai.reasoningEffort` to `none`, `minimal`, `low`, `medium`,
`high`, `xhigh`, or `max` when supported by the configured endpoint and model. For example:

```yaml
assistant:
  model:
    openai:
      reasoningEffort: low
```

This fragment adds to the full configuration in `swarm-deploy.yaml`. The setting is forwarded
as `reasoning_effort` in every assistant chat completion, including tool-loop calls,
service-target resolution, and postmortem generation. Embedding requests do not receive it.
The example leaves it empty, preserving the provider default. Omission has the same effect;
`none` is an explicit value and differs from omission. Unknown values fail configuration
validation when the assistant is enabled. Restart Swarm Deploy after changing the setting.

Support for effort values, sampling parameters, token limits, and tool calling depends on the
endpoint and model. This setting does not enable provider-specific thinking extensions or
retry without the selected effort. It requires a Swarm Deploy version containing
[the reasoning-effort implementation](https://github.com/swarm-deploy/swarm-deploy/pull/526).

## Check setup guidance on the configured model

Use a fresh chat for each prompt and check the actual answer, including its opening paragraph.

| Prompt | Expected answer |
|---|---|
| «Как установить Prometheus?» | Opens with one GitOps/Swarm installation. Provides the Compose service, a minimal `prometheus.yml` wired as a Swarm config, and a way to verify a scrape target after sync. No binary, standalone Docker, or Helm walkthrough. |
| «Как развернуть Redis?» | Gives the managed-stack Compose change and a check appropriate to Redis. No unsolicited platform survey. |
| «Сравни установку через Helm и через Docker Swarm» | Compares both requested environments. |
