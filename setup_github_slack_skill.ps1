#Requires -Version 7.0
[CmdletBinding()]
param([switch]$Force)
$ErrorActionPreference='Stop'; Set-StrictMode -Version Latest
$ScriptRoot=if($PSScriptRoot){$PSScriptRoot}else{(Get-Location).Path}
$SkillRoot=Join-Path $ScriptRoot 'github-slack'; $RefDir=Join-Path $SkillRoot 'references'; $TemplateDir=Join-Path $SkillRoot 'templates'
$Utf8NoBom=New-Object System.Text.UTF8Encoding($false)
function Write-SkillFile { param([string]$Path,[string]$Content)
  if((Test-Path -LiteralPath $Path)-and -not $Force){Write-Host "SKIP (exists): $Path" -ForegroundColor Yellow;return}
  $dir=Split-Path -Parent $Path; if(-not(Test-Path -LiteralPath $dir)){New-Item -ItemType Directory -Path $dir -Force|Out-Null}
  [IO.File]::WriteAllText($Path,$Content,$Utf8NoBom); Write-Host "OK: $Path" -ForegroundColor Green
}
foreach($d in @($SkillRoot,$RefDir,$TemplateDir)){if(-not(Test-Path -LiteralPath $d)){New-Item -ItemType Directory -Path $d -Force|Out-Null}}
$skill=@'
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
'@
$check=@'
# GitHub -> Slack Automation Checklist

## Skill
- [ ] `github-slack` is the uploaded Skill folder.
- [ ] `SKILL.md` is directly inside it.
- [ ] No real webhook exists in Skill files.

## Slack
- [ ] Workspace and destination channel exist.
- [ ] Incoming Webhook is configured.
- [ ] Real URL is kept secret.

## GitHub Secret
- [ ] Repository -> Settings -> Secrets and variables -> Actions.
- [ ] Secret `SLACK_WEBHOOK_URL` exists.

## Workflow
- [ ] File is under `.github/workflows/`.
- [ ] PR-opened trigger is `pull_request` with `types: [opened]`.
- [ ] Workflow references `${{ secrets.SLACK_WEBHOOK_URL }}`.
- [ ] HTTP request sends JSON by POST.

## Test
- [ ] Create branch.
- [ ] Make small change.
- [ ] Push branch.
- [ ] Open PR.
- [ ] GitHub Actions runs.
- [ ] Slack receives notification.
- [ ] Message fields and PR link are correct.

## Approval Extension
- [ ] Use `pull_request_review`.
- [ ] Listen for `submitted`.
- [ ] Check review state is `approved`.
'@
$webhook=@'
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
'@
$actions=@'
# GitHub Actions Reference

Workflow location: `.github/workflows/`.

PR opened:
```yaml
on:
  pull_request:
    types: [opened]
```

PR approval:
```yaml
on:
  pull_request_review:
    types: [submitted]
```
Then check `github.event.review.state == 'approved'`.

Useful PR fields:
- `${{ github.repository }}`
- `${{ github.actor }}`
- `${{ github.event.pull_request.number }}`
- `${{ github.event.pull_request.title }}`
- `${{ github.event.pull_request.html_url }}`

Review fields include `${{ github.event.review.state }}` and `${{ github.event.review.user.login }}`.
'@
$trouble=@'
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
'@
$workflow=@'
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
'@
$message=@'
# Slack PR Notification Template

## Pull Request Opened

📌 *Pull Request Opened*

Repository: `${{ github.repository }}`
PR: `#${{ github.event.pull_request.number }}`
Title: `${{ github.event.pull_request.title }}`
Opened by: `${{ github.actor }}`

View PR:
`${{ github.event.pull_request.html_url }}`

## Pull Request Approved

Use the review event and include repository, PR number/title, reviewer, approval state, and PR link.

Never put the Slack webhook URL in this file.
'@
Write-SkillFile (Join-Path $SkillRoot 'SKILL.md') $skill
Write-SkillFile (Join-Path $SkillRoot 'CHECKLIST.md') $check
Write-SkillFile (Join-Path $RefDir 'slack-webhook.md') $webhook
Write-SkillFile (Join-Path $RefDir 'github-actions.md') $actions
Write-SkillFile (Join-Path $RefDir 'troubleshooting.md') $trouble
Write-SkillFile (Join-Path $TemplateDir 'slack-pr-notification.yml') $workflow
Write-SkillFile (Join-Path $TemplateDir 'notification-message.md') $message
$expected=@((Join-Path $SkillRoot 'SKILL.md'),(Join-Path $SkillRoot 'CHECKLIST.md'),(Join-Path $RefDir 'slack-webhook.md'),(Join-Path $RefDir 'github-actions.md'),(Join-Path $RefDir 'troubleshooting.md'),(Join-Path $TemplateDir 'slack-pr-notification.yml'),(Join-Path $TemplateDir 'notification-message.md'))
$pattern='hooks\.slack\.com/services/[A-Za-z0-9/]+'; $found=$false
foreach($f in $expected){if(Test-Path -LiteralPath $f){if((Get-Content -LiteralPath $f -Raw)-match $pattern){$found=$true;Write-Host "WARNING: possible real webhook in $f" -ForegroundColor Red}}}
Write-Host '';Write-Host '===============================================';Write-Host 'GitHub Slack Automation Skill - Setup Complete';Write-Host '===============================================';Write-Host "Skill folder: $SkillRoot";Write-Host '';Write-Host 'Files:';foreach($f in $expected){Write-Host "  $(if(Test-Path -LiteralPath $f){'[x]'}else{'[ ]'}) $f"}
if($found){Write-Host 'SECURITY CHECK FAILED.' -ForegroundColor Red;exit 1};Write-Host '';Write-Host '[x] No real-looking Slack webhook URL found.' -ForegroundColor Green;Write-Host '';Write-Host 'Upload the github-slack folder itself to Claude; SKILL.md must be directly inside it.';exit 0
