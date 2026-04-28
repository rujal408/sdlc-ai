---
name: gitlab-milestone-status
description: Check the status of a specific GitLab milestone and list its issues
argument-hint: "<MILESTONE_IID>"
---
# GitLab: Milestone Status #$ARGUMENTS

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

Fetch milestone summary:

```bash
curl -s "$GITLAB/api/v4/projects/$PROJECT/milestones?iid=$ARGUMENTS" \
  -H "PRIVATE-TOKEN: $TOKEN" \
  | jq '.[0] | {
      id: .id,
      iid: .iid,
      title: .title,
      state: .state,
      due_date: .due_date,
      start_date: .start_date,
      open_issues: .statistics.reopened_issues,
      closed_issues: .statistics.closed_issues,
      web_url: .web_url
    }'
```

Then list issues belonging to this milestone:

```bash
MILESTONE_ID=$(curl -s "$GITLAB/api/v4/projects/$PROJECT/milestones?iid=$ARGUMENTS" \
  -H "PRIVATE-TOKEN: $TOKEN" | jq '.[0].id')

curl -s "$GITLAB/api/v4/projects/$PROJECT/milestones/$MILESTONE_ID/issues" \
  -H "PRIVATE-TOKEN: $TOKEN" \
  | jq '.[] | { iid: .iid, title: .title, state: .state, assignees: [.assignees[].name] }'
```
