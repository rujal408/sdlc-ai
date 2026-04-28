---
name: gitlab-create-milestone
description: Plan and create a new GitLab milestone with issues — invoke when starting a new sprint or feature set
argument-hint: "[concept or feature area, e.g. 'real-time messaging with WebSockets']"
allowed-tools:
  - Bash
---
# Create Milestone: $ARGUMENTS

## Config
```bash
GITLAB="$GITLAB_URL"
PROJECT="$PROJECT_ID"
TOKEN="$GITLAB_TOKEN"
if [ -z "$GITLAB" ] || [ -z "$PROJECT" ] || [ -z "$TOKEN" ]; then
  exit 1
fi
```

## Step 1 — Plan the Milestone
Based on the concept in $ARGUMENTS and the current project state, reason about:
- A clear milestone title (e.g., "M3 — Real-time Messaging")
- A short description of the goal
- A concrete list of 5–10 issues (discrete implementable tasks)
  - Each issue: title + short description of what to implement
  - Scope: each issue should be completable in one focused session
  - Cover: backend → frontend → testing progression where applicable

Present the plan to the user and ask for confirmation before creating anything.

## Step 2 — Create the Milestone (after confirmation)
```bash
curl -s -X POST "$GITLAB/api/v4/projects/$PROJECT/milestones" \
  -H "PRIVATE-TOKEN: $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "MILESTONE_TITLE",
    "description": "MILESTONE_DESCRIPTION"
  }'
```
Save the returned `id` (not `iid`) as `MILESTONE_ID`.

## Step 3 — Create Each Issue
For each planned issue:
```bash
curl -s -X POST "$GITLAB/api/v4/projects/$PROJECT/issues" \
  -H "PRIVATE-TOKEN: $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "ISSUE_TITLE",
    "description": "ISSUE_DESCRIPTION",
    "milestone_id": MILESTONE_ID
  }'
```

## Step 4 — Confirm
List all created issues with their IIDs. Tell the user:
- Milestone created: title + URL
- Issues created: numbered list with IIDs
- Next step: `/start-milestone M<N>` to begin working
