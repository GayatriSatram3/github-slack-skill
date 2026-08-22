# GitHub -> Slack Troubleshooting

| Problem | Check | Fix |
|---|---|---|
| Workflow missing | `.github/workflows/`, YAML, Actions | Correct location/config |
| Workflow not triggered | `on:` event | Match the event being tested |
| Slack request fails | Secret, webhook, JSON | Correct secret/config/payload |
| 400 | Payload | Fix JSON |
| 403/404 | Webhook | Regenerate/update secret |
| Workflow succeeds, no Slack | HTTP error handling | Use `curl --fail` and inspect logs |
| Approval not detected | Event type | Use `pull_request_review` + `submitted` + approved check |
| Secret exposed | Logs/source/history | Revoke/regenerate immediately |

Never print the webhook secret.