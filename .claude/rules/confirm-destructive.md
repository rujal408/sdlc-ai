# Rule: confirm-destructive

**Always confirm before taking destructive actions.**

---

## Destructive Actions (Require Confirmation)

| Action | Example |
|--------|---------|
| Delete files | `rm`, `unlink`, removing entries |
| Drop database | `DROP TABLE`, truncate |
| Force push | `git push --force` |
| Hard reset | `git reset --hard` |
| Kill processes | `kill -9`, `docker rm -f` |
| Remove dependencies | `npm uninstall` when may break others |
| Modify CI/CD | `.github/workflows/`, `Jenkinsfile` |
| Public actions | Push code, create/close PRs |

---

## Confirmation Format

Before taking a destructive action:

```
About to: <action>
Affected: <files, tables, branches, systems>
Reversible: yes / no / only if <condition>

Proceed? (y/n)
```

---

## Exceptions

- User said "do it", "yes", or "go ahead" in same turn
- Action described in detail in original request and clearly authorized
- Pre-authorized in CLAUDE.md or AGENTS.md

---

## Rationale

One confirmation costs one round-trip. An unauthorized destructive action costs lost work, broken deployments, or unintended messages.
