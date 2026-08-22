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