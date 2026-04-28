---
name: gitlab-issues
description: List all issues for a GitLab project — reads GITLAB_URL, PROJECT_ID, GITLAB_TOKEN from env
argument-hint: "[optional: 'opened' | 'closed' | 'all'  — defaults to 'opened']"
---
# GitLab: List Issues

## Step 1 — Resolve config

Read credentials from environment (set in `.claude/settings.local.json`):

```bash
GITLAB="${GITLAB_URL}"
PROJECT="${PROJECT_ID}"
TOKEN="${GITLAB_TOKEN}"
```

If any of the three are empty, stop and tell the user:

```
Missing config. Open .claude/settings.local.json and fill in:
  "env": {
    "GITLAB_URL":   "http://your-gitlab",
    "PROJECT_ID":   "7",
    "GITLAB_TOKEN": "glpat-xxxx"
  }
```

## Step 2 — Resolve filter

Parse `$ARGUMENTS` to determine the state filter:

| Argument | API `state` param |
|----------|-------------------|
| `closed` | `closed` |
| `all`    | (omit param — returns both) |
| anything else / empty | `opened` |

## Step 3 — Fetch project info

```bash
curl -s "$GITLAB/api/v4/projects/$PROJECT" \
  -H "PRIVATE-TOKEN: $TOKEN" \
  | jq '{ id: .id, name: .name, web_url: .web_url }'
```

If the response has `"message": "404 Project Not Found"`, stop and report:
> Project ID `$PROJECT` not found at `$GITLAB`. Check PROJECT_ID in settings.local.json.

## Step 4 — Fetch issues (paginated)

```bash
curl -s "$GITLAB/api/v4/projects/$PROJECT/issues?state=opened&per_page=100&page=1" \
  -H "PRIVATE-TOKEN: $TOKEN" \
  | jq '[.[] | {
      iid:       .iid,
      title:     .title,
      state:     .state,
      labels:    .labels,
      milestone: .milestone.title,
      assignees: [.assignees[].name],
      created_at: .created_at,
      web_url:   .web_url
    }]'
```

Replace `state=opened` with the filter from Step 2.
If the response array length is 100, fetch page 2 and continue until a page returns fewer than 100 items.

## Step 5 — Present results

Print a summary header first:

```
Project: <name> (<web_url>)
Issues:  <total count> <state>
```

Then a table grouped by milestone (unmilestoned issues go under "No Milestone"):

```
── No Milestone ──────────────────────────────────────────
  #12  Fix login redirect bug          opened   Alice
  #15  Update README                   opened   —

── M2 — Dashboard (due: 2026-05-01) ─────────────────────
  #9   Build chart component           opened   Alice
  #10  Connect to API                  opened   Bob
```

Columns: `#iid`, `title` (truncate at 50 chars), `state`, `assignee` (first one, or `—` if none).

If zero issues match, print:
> No `<state>` issues found for project `<name>`.
