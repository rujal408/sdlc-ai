---
name: gitlab-assign-milestone
description: Create a new GitLab issue with a title and description, then assign it to a milestone
argument-hint: "<MILESTONE_ID> <title> | <description>"
---
# GitLab: Create Issue and Assign to Milestone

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

Parse `$ARGUMENTS` as: `<MILESTONE_ID> <title> | <description>`

Examples:
- `7 Fix login redirect | When a user logs in they should be redirected to /dashboard not /home`
- `3 Add dark mode | Toggle between light and dark theme from the user settings page`

> `MILESTONE_ID` is the numeric `id` field (not `iid`). Use `/gitlab-list-milestones` to look it up.

## Steps

```bash
MILESTONE_ID=$(echo "$ARGUMENTS" | awk '{print $1}')
REST=$(echo "$ARGUMENTS" | cut -d' ' -f2-)
TITLE=$(echo "$REST" | cut -d'|' -f1 | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
DESCRIPTION=$(echo "$REST" | cut -d'|' -f2 | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')

curl -s -X POST "$GITLAB/api/v4/projects/$PROJECT/issues" \
  -H "PRIVATE-TOKEN: $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{
    \"title\": \"$TITLE\",
    \"description\": \"$DESCRIPTION\",
    \"milestone_id\": $MILESTONE_ID
  }" \
  | jq '{ iid: .iid, title: .title, description: .description, milestone: .milestone.title, state: .state, web_url: .web_url }'
```

Report: issue IID, title, description, milestone name, state, and URL.
