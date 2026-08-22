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