---
name: GitHub Slack Automation
description: Build and troubleshoot GitHub Actions workflows that send Slack notifications for pull request events. Use for PR-opened notifications, PR-approved notifications, Slack Incoming Webhooks, GitHub Secrets, workflow YAML, testing, and troubleshooting.
---

# GitHub Slack Automation

## Purpose
This Skill teaches Claude how to build, configure, test, and troubleshoot GitHub Actions -> Slack notifications. The primary use case is Pull Request opened -> GitHub Actions -> GitHub Secret -> Slack Incoming Webhook -> Slack channel. The actual automation remains GitHub Actions; this Skill is the reusable instruction layer for Claude.

## When to Use
Use for GitHub Actions Slack notifications, PR opened/approved/merged events, Slack Incoming Webhooks, GitHub Actions Secrets, workflow YAML, testing, and troubleshooting. Do not introduce Python, Docker, databases, or custom backend infrastructure for this use case.

## Architecture
GitHub Pull Request -> GitHub Actions -> SLACK_WEBHOOK_URL GitHub Secret -> Slack Incoming Webhook -> Slack channel.

## Slack Setup
Use a Slack Incoming Webhook. Create/select the destination channel and configure an Incoming Webhook for it. Treat the webhook URL as a secret. Never place the real URL in this Skill, workflow YAML, scripts, commits, logs, screenshots, or chat.

## GitHub Secret
Repository -> Settings -> Secrets and variables -> Actions -> New repository secret.
Recommended name: `SLACK_WEBHOOK_URL`.
Workflow reference: `${{ secrets.SLACK_WEBHOOK_URL }}`.

## Primary Trigger: PR Opened
Use:
```yaml
on:
  pull_request:
    types: [opened]
```
This means the pull request was opened; it does NOT mean it was approved.

Example:
```yaml
name: PR Slack Notification
on:
  pull_request:
    types: [opened]
jobs:
  notify-slack:
    runs-on: ubuntu-latest
    steps:
      - name: Send Slack Notification
        run: |
          curl --fail -X POST \
            -H "Content-Type: application/json" \
            --data '{
              "text":"📌 Pull Request Opened!\n\nRepository: ${{ github.repository }}\nPR: #${{ github.event.pull_request.number }}\nTitle: ${{ github.event.pull_request.title }}\nOpened by: ${{ github.actor }}\n\nView PR: ${{ github.event.pull_request.html_url }}"
            }' \
            "${{ secrets.SLACK_WEBHOOK_URL }}"
```

## PR Approved Extension
Approval is a different event. Use `pull_request_review` with `submitted`, then check that `github.event.review.state == 'approved'`. Do not describe `pull_request: opened` as approval.

## Message
Keep messages short. Useful fields: repository, PR number, PR title, actor/reviewer, event type, and PR link.

## Testing
1. Confirm `SLACK_WEBHOOK_URL` exists as a repository Actions secret.
2. Confirm the workflow is under `.github/workflows/`.
3. Create a test branch and small change.
4. Push it and open a PR.
5. Check GitHub Actions for a successful run.
6. Verify the Slack message and its fields/link.
7. For approval, test a real review approval with the review event.

## Troubleshooting
- Workflow missing: check `.github/workflows/`, YAML syntax, Actions enabled, and trigger.
- Slack request fails: verify the secret exists and is spelled exactly, webhook is valid, app/channel access is intact, and JSON is valid.
- 400: malformed/invalid payload.
- 403/404: revoked or invalid webhook.
- Workflow succeeds but no message: make the HTTP request fail visibly (for example `curl --fail`) and inspect the step logs.
- Approval not firing: use `pull_request_review` + `submitted` and check review state `approved`.
- Never print the secret while troubleshooting.

## Security
The Slack webhook URL is a sensitive bearer-style credential. If exposed, revoke/regenerate it in Slack and update the GitHub Secret.

## Reusability
Adapt the same pattern to PR approved, PR merged, PR closed, failed workflows, successful deployments, releases, and other GitHub events by changing the trigger and event fields while preserving secret handling.

## Best Practices
- One workflow, one notification responsibility.
- Store secrets only in GitHub Secrets.
- Keep Slack messages concise.
- Match the workflow trigger to the event actually being tested.
- Check GitHub Actions logs before debugging Slack.
- Never hardcode the webhook.

## Verification
- [ ] Workflow exists under `.github/workflows/`.
- [ ] `SLACK_WEBHOOK_URL` exists as a repository secret.
- [ ] Opening a PR starts the workflow.
- [ ] Workflow succeeds.
- [ ] Slack receives the notification.
- [ ] Repository, PR number, actor, and link are correct.
- [ ] Real webhook never appears in source or logs.