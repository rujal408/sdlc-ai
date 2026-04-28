---
name: gitlab-start-issue
description: Start a GitLab issue — set state to opened and assign to current user
argument-hint: "<IID>"
---
# GitLab: Start Issue #$ARGUMENTS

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
USER_ID=$(curl -s "$GITLAB/api/v4/user" \
  -H "PRIVATE-TOKEN: $TOKEN" | jq '.id')

curl -s -X PUT "$GITLAB/api/v4/projects/$PROJECT/issues/$ARGUMENTS" \
  -H "PRIVATE-TOKEN: $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{
    \"state_event\": \"reopen\",
    \"assignee_ids\": [$USER_ID]
  }" | jq '{ iid: .iid, title: .title, state: .state, assignees: [.assignees[].name], web_url: .web_url }'
```

Report: issue IID, title, state, assignee, and URL.
