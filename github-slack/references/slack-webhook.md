# Slack Incoming Webhook Reference

The webhook URL is the credential. Never store it in source, Skill files, scripts, logs, commits, or chat.

Store it in GitHub Actions as `SLACK_WEBHOOK_URL` and reference it as `${{ secrets.SLACK_WEBHOOK_URL }}`.

Basic payload:
```json
{"text":"Pull Request Opened!"}
```

Common failures:
- 400: invalid JSON/payload.
- 403/404: revoked or invalid webhook.
- No message: workflow step did not run, request failed, or Slack configuration is wrong.

If exposed, revoke/regenerate the webhook immediately.