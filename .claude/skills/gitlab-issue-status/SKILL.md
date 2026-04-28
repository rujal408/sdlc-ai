---
name: gitlab-issue-status
description: Check the status of a specific GitLab issue
argument-hint: "<IID>"
---
# GitLab: Issue Status #$ARGUMENTS

## Config
```bash
GITLAB="$GITLAB_URL"
PROJECT="$PROJECT_ID"
TOKEN="$GITLAB_TOKEN"
if [ -z "$GITLAB" ] || [ -z "$PROJECT" ] || [ -z "$TOKEN" ]; then
  echo "Missing env vars. Set GITLAB_URL, PROJECT_ID, GITLAB_TOKEN in .claude/settings.local.json"
  exit 1
fi
```

## Steps

```bash
curl -s "$GITLAB/api/v4/projects/$PROJECT/issues/$ARGUMENTS" \
  -H "PRIVATE-TOKEN: $TOKEN" \
  | jq '{
      iid: .iid,
      title: .title,
      state: .state,
      milestone: .milestone.title,
      assignees: [.assignees[].name],
      labels: .labels,
      created_at: .created_at,
      updated_at: .updated_at,
      web_url: .web_url
    }'
```
