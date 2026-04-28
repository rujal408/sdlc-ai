---
name: gitlab-issues-from-drive
description: Read a task/ticket description from a Google Drive document and create one or more GitLab issues, optionally assigned to an existing milestone
argument-hint: "<Google Drive file ID or URL> [MILESTONE_ID]"
allowed-tools:
  - Bash
  - mcp__claude_ai_Google_Drive__authenticate
---
# Create GitLab Issues from Google Drive Document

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

Parse `$ARGUMENTS` as: `<file_id_or_url> [MILESTONE_ID]`

- First token: Google Drive file ID or full URL
- Second token (optional): numeric milestone `id` to assign the issues to. Use `/gitlab-list-milestones` to look it up if needed.

## Step 1 — Authenticate Google Drive (if needed)

If Google Drive tools are not yet available, call `mcp__claude_ai_Google_Drive__authenticate` and share the authorization URL with the user. Wait for the user to confirm they have completed authorization before continuing.

## Step 2 — Read the Document

Use the Google Drive MCP to fetch the content of the file.

- If the argument is a full URL, extract the file ID:
  - `https://docs.google.com/document/d/<FILE_ID>/edit` → use `<FILE_ID>`
  - `https://drive.google.com/file/d/<FILE_ID>/view` → use `<FILE_ID>`
- If it is a bare file ID, use it directly.

Read the full document content using the available Google Drive read tool.

## Step 3 — Parse and Plan

From the document content, derive one or more issues. Each issue needs:

- `title` — short imperative phrase describing the task (e.g. "Implement password reset flow")
- `description` — full detail from the document: what to build, acceptance criteria, edge cases, references

**Rules for splitting:**
- If the document describes a single task → create one issue
- If the document contains multiple clearly distinct tasks (e.g. sections, numbered items, separate headings) → create one issue per task
- Do not split arbitrarily — preserve the author's intent

Present the plan to the user before creating anything:

```
Issues to create:
1. <title>
   <description preview — first 2 lines>

2. <title>
   <description preview — first 2 lines>

Milestone: <milestone title if MILESTONE_ID provided, else "none">

Create these issues? (y/n)
```

## Step 4 — Create Each Issue (after confirmation)

For each issue:

```bash
curl -s -X POST "$GITLAB/api/v4/projects/$PROJECT/issues" \
  -H "PRIVATE-TOKEN: $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{
    \"title\": \"ISSUE_TITLE\",
    \"description\": \"ISSUE_DESCRIPTION\",
    \"milestone_id\": MILESTONE_ID_OR_NULL
  }" | jq '{ iid: .iid, title: .title, milestone: .milestone.title, state: .state, web_url: .web_url }'
```

If no `MILESTONE_ID` was provided, omit `milestone_id` from the payload entirely.

## Step 5 — Report

- Issues created: numbered list with IIDs, titles, and URLs
- Milestone assigned: title, or "none"
- Source document: the Drive file ID used
- Next step: `/gitlab-start-issue <IID>` to begin working
