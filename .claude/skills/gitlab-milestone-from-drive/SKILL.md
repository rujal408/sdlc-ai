---
name: gitlab-milestone-from-drive
description: Read a feature/sprint description from a Google Drive document and create a GitLab milestone with issues from it
argument-hint: "<Google Drive file ID or URL>"
allowed-tools:
  - Bash
  - mcp__claude_ai_Google_Drive__authenticate
---
# Create GitLab Milestone from Google Drive Document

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

## Step 1 — Authenticate Google Drive (if needed)

If Google Drive tools are not yet available, call `mcp__claude_ai_Google_Drive__authenticate` and share the authorization URL with the user. Wait for the user to confirm they have completed authorization before continuing.

## Step 2 — Read the Document

Use the Google Drive MCP to fetch the content of the file identified by `$ARGUMENTS`.

- If `$ARGUMENTS` is a full URL, extract the file ID from the URL pattern:
  - `https://docs.google.com/document/d/<FILE_ID>/edit` → use `<FILE_ID>`
  - `https://drive.google.com/file/d/<FILE_ID>/view` → use `<FILE_ID>`
- If `$ARGUMENTS` is already a bare file ID, use it directly.

Read the full document content using the available Google Drive read tool.

## Step 3 — Parse and Plan

From the document content, extract or infer:

1. **Milestone title** — use the document title or a heading that describes the sprint/feature goal. Format as `M<N> — <goal>` (look up existing milestones to pick the right number).
2. **Milestone description** — a 1–2 sentence summary of the goal taken from the document.
3. **Issues list** — break the document content into 5–10 discrete, implementable tasks. For each issue derive:
   - `title` — short imperative phrase (e.g. "Add user login page")
   - `description` — what to implement, acceptance criteria, or relevant detail from the document

Present the full plan to the user in this format and ask for confirmation before creating anything:

```
Milestone: <title>
Description: <description>

Issues:
1. <title> — <description>
2. <title> — <description>
...

Create this milestone and all issues? (y/n)
```

## Step 4 — Create the Milestone (after confirmation)

```bash
MILESTONE_RESPONSE=$(curl -s -X POST "$GITLAB/api/v4/projects/$PROJECT/milestones" \
  -H "PRIVATE-TOKEN: $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{
    \"title\": \"MILESTONE_TITLE\",
    \"description\": \"MILESTONE_DESCRIPTION\"
  }")

MILESTONE_ID=$(echo "$MILESTONE_RESPONSE" | jq '.id')
echo "Milestone created: $(echo "$MILESTONE_RESPONSE" | jq -r '.title') (id: $MILESTONE_ID)"
```

## Step 5 — Create Each Issue

For each issue in the plan:

```bash
curl -s -X POST "$GITLAB/api/v4/projects/$PROJECT/issues" \
  -H "PRIVATE-TOKEN: $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{
    \"title\": \"ISSUE_TITLE\",
    \"description\": \"ISSUE_DESCRIPTION\",
    \"milestone_id\": $MILESTONE_ID
  }" | jq '{ iid: .iid, title: .title, web_url: .web_url }'
```

## Step 6 — Report

List all created issues with their IIDs and URLs. Tell the user:
- Milestone created: title + URL
- Issues created: numbered list with IIDs and titles
- Source document: the Drive file ID used
- Next step: `/gitlab-start-issue <IID>` to begin working on an issue
