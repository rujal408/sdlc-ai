---
name: gitlab-list-milestones
description: List all GitLab milestones and their issues grouped by milestone
argument-hint: ""
---
# GitLab: List All Milestones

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

Fetch all milestones:

```bash
curl -s "$GITLAB/api/v4/projects/$PROJECT/milestones?per_page=50" \
  -H "PRIVATE-TOKEN: $TOKEN" \
  | jq '.[] | { id: .id, iid: .iid, title: .title, state: .state, due_date: .due_date }'
```

For each milestone, fetch its issues:

```bash
curl -s "$GITLAB/api/v4/projects/$PROJECT/milestones/<MILESTONE_ID>/issues?per_page=100" \
  -H "PRIVATE-TOKEN: $TOKEN" \
  | jq '.[] | { iid: .iid, title: .title, state: .state, assignees: [.assignees[].name] }'
```

Present as a grouped table:

```
Milestone: M1 — Auth (state: closed, due: 2026-03-01)
  #4  Add login page             closed   Alice
  #5  JWT token validation       closed   Bob

Milestone: M2 — Dashboard (state: active, due: 2026-05-01)
  #9  Build chart component      opened   Alice
  #10 Connect to API             closed   Bob
```
