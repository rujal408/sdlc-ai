---
name: gitlab-reopen-issue
description: Re-open a closed GitLab issue
argument-hint: "<IID>"
---
# GitLab: Re-open Issue #$ARGUMENTS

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
curl -s -X PUT "$GITLAB/api/v4/projects/$PROJECT/issues/$ARGUMENTS" \
  -H "PRIVATE-TOKEN: $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"state_event": "reopen"}' \
  | jq '{ iid: .iid, title: .title, state: .state, web_url: .web_url }'
```

Confirm the returned `state` is `"opened"`. If it is still `"closed"`, surface the raw API error.
