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