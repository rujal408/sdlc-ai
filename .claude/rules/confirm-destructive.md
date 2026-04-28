# Rule: confirm-destructive

**Always confirm with the user before taking a destructive or hard-to-reverse action.**

## Destructive Actions (require confirmation)

| Action | Example |
|--------|---------|
| Delete files | `rm`, `unlink`, removing entries from a manifest |
| Drop database objects | `DROP TABLE`, `DROP INDEX`, truncating data |
| Force push | `git push --force`, `git push --force-with-lease` |
| Hard reset | `git reset --hard`, `git checkout --` |
| Overwrite uncommitted changes | `git restore`, `git checkout <file>` |
| Kill or stop processes | `kill -9`, `docker rm -f` |
| Remove dependencies | `npm uninstall`, `pip uninstall` when it may break others |
| Modify CI/CD pipelines | Changes to `.github/workflows/`, `Jenkinsfile`, etc. |
| Actions visible to others | Pushing code, creating/closing PRs, sending messages |

## Confirmation Format

Before taking a destructive action, state clearly:

```
About to: <action description>
Affected: <files, tables, branches, or systems>
Reversible: yes / no / only if <condition>

Proceed? (y/n)
```

## Exceptions

- The user has explicitly said "do it", "yes", or "go ahead" in the same turn.
- The action was described in detail in the user's original request and is clearly authorized.
- A CLAUDE.md or AGENTS.md setting has pre-authorized the action class.

## Rationale

The cost of confirming is one round-trip. The cost of an unauthorized destructive
action can be lost work, broken deployments, or unintended messages sent to others.
