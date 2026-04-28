# Claude Code — Developer Setup Guide

This document explains the Claude Code configuration in this repository. Read it before using Claude to build features, fix bugs, or manage GitLab issues.

---

## What This Setup Does

Claude is configured to act as a senior software engineer on this project. It knows the folder structure, coding standards, state management patterns, and GitLab workflow. It enforces rules automatically and will refuse or flag violations before completing a task.

---

## Directory Structure

```
.claude/
  CLAUDE.md              # Main agent config — identity, principles, active rules
  CLAUDE.local.md        # Your personal overrides (gitignored, never committed)
  settings.json          # Model config, behavior flags, hook registration
  settings.local.json    # Your GitLab credentials (gitignored, never committed)
  rules/                 # Constraint files — all active by default
  memory/                # Persistent context Claude reads every session
  skills/                # Slash-command modules for common workflows
  hooks/
    pre-commit.sh        # Runs before every agent-initiated commit
```

---

## One-Time Setup

### 1. Set your GitLab credentials

Open `.claude/settings.local.json` and add your values under the `env` key:

```json
{
  "env": {
    "GITLAB_URL": "http://localhost",
    "PROJECT_ID": "7",
    "GITLAB_TOKEN": "your-token-here"
  }
}
```

Generate a token at `http://localhost/-/user_settings/personal_access_tokens` with `api` scope.
This file is gitignored — never commit it.

### 2. Verify the agent config

`CLAUDE.md` is the root config. `CLAUDE.local.md` is your personal override file (gitignored).
Add personal preferences there without touching `CLAUDE.md`.

---

## Rules

All files in `.claude/rules/` are active for every session. Claude enforces these automatically.

| Rule file | What it enforces |
|-----------|-----------------|
| `code-standards.md` | Component isolation, memoization, Context/store patterns, lazy loading, restricted `useEffect` |
| `no-comments.md` | No comments unless logic is genuinely non-obvious |
| `no-speculation.md` | No features, abstractions, or error handling beyond what was asked |
| `confirm-destructive.md` | Explicit confirmation before deleting files, force-pushing, dropping data |
| `conventional-commits.md` | All commit messages follow the Conventional Commits spec |
| `security.md` | Active checks for OWASP Top-10 vulnerabilities on every code change |

You do not need to invoke these manually — Claude loads them at the start of every session.

---

## Memory Files

Memory files give Claude persistent context across sessions. They live in `.claude/memory/`.

| File | Purpose |
|------|---------|
| `decisions.md` | Architectural decisions — state management, styling, folder structure, API patterns, and 6 hard rules Claude must never break |
| `definition-of-done.md` | Checklist Claude runs before marking any task complete — component, code quality, and GitLab hygiene |

### Key decisions already recorded

- **State management:** `createStore` factory with `useSyncExternalStore` — no Redux, Zustand, or Jotai
- **Styling:** Tailwind CSS — no inline styles, no `.css` files, use `clsx`/`cn` for conditional classes
- **Folder structure:** Module-based — each domain module owns `components/`, `pages/`, `hooks/`, `services/`, `utils/`, `constants/`, `index.ts`
- **API calls:** Plain async functions in `services/` consumed by custom hooks in `hooks/` — no TanStack Query or SWR
- **`useEffect`:** Last resort only — derive during render, fetch in hook async logic, use event handlers for user actions

Update `decisions.md` whenever a new architectural decision is made.

---

## Skills (Slash Commands)

Skills are invoked with `/skill-name` in the prompt. They automate common workflows.

### GitLab Skills

| Command | What it does |
|---------|-------------|
| `/gitlab-issues` | List all open issues for the project |
| `/gitlab-start-issue <IID>` | Assign issue to yourself and set to opened |
| `/gitlab-issue-status <IID>` | Check the current state of an issue |
| `/gitlab-reopen-issue <IID>` | Re-open a closed issue |
| `/gitlab-create-milestones` | Plan and create a new milestone with issues |
| `/gitlab-list-milestones` | List all milestones and their issues |
| `/gitlab-milestone-status <ID>` | Check progress of a specific milestone |
| `/gitlab-assign-milestone <MILESTONE_ID> <title> \| <description>` | Create a new issue with title and description, assigned to a milestone |

### Google Drive → GitLab Skills

These skills read a Google Drive document and create GitLab items from its content. On first use, Claude will prompt you to authorize Google Drive access via OAuth.

| Command | What it does |
|---------|-------------|
| `/gitlab-milestone-from-drive <file-id-or-url>` | Read a feature/sprint doc from Drive and create a milestone with issues from it |
| `/gitlab-issues-from-drive <file-id-or-url> [MILESTONE_ID]` | Read a task doc from Drive and create one or more issues, optionally assigned to a milestone |

**Accepted Drive input formats:**
- Full URL: `https://docs.google.com/document/d/FILE_ID/edit`
- Bare file ID: `1BxiMVs0XRA5nFMdKvBdBZjgmUUqptlbs74OgVE2upms`

### Utility Skills

| Command | What it does |
|---------|-------------|
| `/prompt <your vague request>` | Refines an ambiguous prompt into a precise instruction, then executes it |

---

## Hooks

`.claude/hooks/pre-commit.sh` runs automatically before every agent-initiated commit.

It blocks commits that contain:
- Likely secrets (`PRIVATE KEY`, `api_key =`, `password =`, `token =`, etc.)
- `.env` files staged for commit

If a commit is blocked, remove the flagged content and retry.

---

## Typical Developer Workflow

### Starting a feature

```
/gitlab-issues                        # find the issue to work on
/gitlab-start-issue 42               # assign it to yourself
```

Then describe the task to Claude — it will read `decisions.md` and `code-standards.md` before writing any code.

### During development

Claude will automatically:
- Follow the module-based folder structure
- Use the `createStore` pattern for shared state
- Apply Tailwind utility classes
- Flag security issues before they land
- Refuse to prop-drill more than 2 levels

### Finishing a task

Claude runs through `definition-of-done.md` before saying it's done. The final response will include:

```
Done. Verified:
- Component checklist: all passed
- Code quality checklist: all passed
- GitLab checklist: issue #42 updated
```

### Committing

Claude will write a Conventional Commits message automatically. The pre-commit hook runs secrets scanning before the commit lands.

---

## Models

Configured in `settings.json`:

| Mode | Model |
|------|-------|
| Default | `claude-sonnet-4-6` |
| Fast | `claude-haiku-4-5-20251001` |
| Powerful | `claude-opus-4-6` |

---

## What Claude Will Never Do (Without Explicit Confirmation)

- Delete files, drop database objects, or force-push
- Add state management libraries beyond `createStore`
- Use class components
- Statically import heavy libraries (charts, PDF, editors)
- Leave `console.log` or commented-out code in committed files
- Use `useEffect` to derive state, transform data, or fetch in a component body
- Prop-drill more than 2 levels
- Commit `.env` files or files containing secrets
