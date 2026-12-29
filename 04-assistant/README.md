# Configure the AI assistant

This is a reference for an existing installation. The Git URL, application
images, chat IDs and webhook URL are placeholders. For a runnable first
deployment, use [01-basic](../01-basic).

## Add the assistant to your controller

1. Copy the `assistant` section from [swarm-deploy.yaml](./swarm-deploy.yaml).
   Choose a model that supports tool calls and set its OpenAI-compatible
   endpoint. The token must match that endpoint.
2. Mount the token as `/run/secrets/openai_api_token` on the controller.
   [docker-compose.yaml](./docker-compose.yaml) shows how to mount an existing
   Swarm secret. Keep the token out of Git.
3. Restrict access before exposing the UI. For Basic auth, enable the
   `basic.htpasswd` secret in both places in Compose and the matching
   `web.security` block in the runtime file. For a trusted proxy, enable only
   the proxy block and replace the example addresses with your direct proxies.
   See [authentication](https://github.com/swarm-deploy/swarm-deploy/blob/master/docs/authentication.md).
4. Restart the controller with the updated configuration. Open the assistant
   on a service page and ask “How many replicas are running?” Compare the
   answer with `docker stack services <stack>`.

The example allows all registered tools with `tools: []`. To limit access,
choose a [tool allowlist](https://github.com/swarm-deploy/swarm-deploy/blob/master/docs/assistant/configuration.md#tool-access).

## Optional settings

- **Storage.** Uncomment `database.assistant.dsn` to use the controller's
  persistent volume for a separate SQLite file. A new file starts with empty
  chats. [Existing data stays in its original file](https://github.com/swarm-deploy/swarm-deploy/blob/master/docs/operations/sqlite.md#change-the-assistant-file).
- **Service search.** Empty or omitted `assistant.model.embeddingName` uses
  lexical search without embedding requests. Set a supported embedding model
  for semantic search. Disabling it preserves the cache.
- **Reasoning.** Leave `assistant.model.openai.reasoningEffort` empty for the
  provider default. Set a supported value such as `low` to override it.
  `none` is an explicit choice. See [model settings](https://github.com/swarm-deploy/swarm-deploy/blob/master/docs/assistant/configuration.md#model-settings).

## Read traces from the assistant

The pinned controller 0.16.16 has no trace reader. Keep the example as shipped
until you use a build with `integrations.traceExplorer`. Run
[Trace Explorer](https://github.com/swarm-deploy/trace-explorer) with access
to your trace store on a trusted private network shared with the controller.
Keep the gRPC port private because programmatic clients can read raw traces.

Add this top-level block to the controller configuration and restart it.

```yaml
integrations:
  traceExplorer:
    endpoint: trace-explorer:9090
```

For a stack-prefixed service, use its network name such as
`infra_trace-explorer:9090`. Trace tool arguments and results are stored in
chat history. Recorded payloads, including SQL and headers, can reach the model.

Ask the assistant to list OpenTelemetry services and inspect a known trace ID.
Then ask for the SQL or events of that span without repeating the IDs.
If you restrict `assistant.tools`, allow `trace_service_list`,
`trace_operation_list`, `trace_search` and `trace_get` as needed. The assistant
supplies `tool_load` automatically. For a log-to-trace lookup, also allow
`service_logs_get` or `service_task_logs_get` and include `trace_id` in structured
application logs. A Swarm service name can differ from the OpenTelemetry name.
MCP is optional. Removing the endpoint disables reads after restart and
leaves `system.tracing` export and sampling unchanged.

## Use the full reference

If you use the controller stack as a starting point, label the manager
`swarm-deploy.data=true` and set `gitops.git.repository` to your own repository.
Configure the notification destinations and supply `telegram_bot_token`, or
remove `notifications` and both references to the token in Compose.

The example expects [stacks.yaml](./stacks.yaml), [networks.yaml](./networks.yaml)
and [myapp.yaml](./myapp.yaml) at the root of that repository. Replace both
API image references and provide the external `db_password` secret and
`api_env` config. The migration runs before rollout and needs a reachable
database. On a fresh stack, deploy Postgres first, then add the API service.

The optional [application revision](https://github.com/swarm-deploy/swarm-deploy/blob/master/docs/release-management.md)
identifies the commit used to build the API image.

## Check setup guidance on the configured model

Use a fresh chat for each prompt and check the actual answer, including its opening paragraph.

| Prompt | Expected answer |
|---|---|
| «Как установить Prometheus?» | Opens with one GitOps/Swarm installation. Provides the Compose service, a minimal `prometheus.yml` wired as a Swarm config, and a way to verify a scrape target after sync. No binary, standalone Docker, or Helm walkthrough. |
| «Как развернуть Redis?» | Gives the managed-stack Compose change and a check appropriate to Redis. No unsolicited platform survey. |
| «Сравни установку через Helm и через Docker Swarm» | Compares both requested environments. |
