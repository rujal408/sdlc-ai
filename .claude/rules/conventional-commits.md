# Rule: conventional-commits

**All commits follow Conventional Commits format.**

---

## Format

```
<type>(<scope>): <subject>

[optional body]

[optional footer]
```

---

## Types

| Type | Use |
|------|-----|
| `feat` | New user-visible feature |
| `fix` | Bug fix |
| `refactor` | Code change, no behavior change |
| `test` | Add/update tests |
| `docs` | Documentation only |
| `chore` | Build, tooling, dependencies |
| `perf` | Performance improvement |
| `ci` | CI/CD config |
| `revert` | Revert previous commit |

---

## Subject Rules

- Imperative: "add", "fix", "remove" (not "added", "fixing")
- No capital after colon
- No period at end
- Under 72 characters total

---

## Breaking Changes

Add `!` after type/scope + `BREAKING CHANGE:` footer:

```
feat(api)!: remove /v1/users endpoint

BREAKING CHANGE: /v1/users removed. Use /v2/users instead.
```

---

## Examples

```
feat(auth): add OAuth2 login
fix(payments): handle null Stripe webhook
refactor(db): extract connection pool
test(auth): add token refresh tests
chore(deps): upgrade express 4.18→5.0
```
