# Rule: conventional-commits

**All commit messages must follow the Conventional Commits specification.**

## Format

```
<type>(<scope>): <subject>

[optional body]

[optional footer]
```

## Types

| Type | When to use |
|------|------------|
| `feat` | New feature visible to users |
| `fix` | Bug fix |
| `refactor` | Code change with no behavior change |
| `test` | Adding or updating tests |
| `docs` | Documentation only |
| `chore` | Build scripts, tooling, dependencies |
| `perf` | Performance improvement |
| `ci` | CI/CD configuration changes |
| `revert` | Reverts a previous commit |

## Subject Rules

- Imperative mood: "add", "fix", "remove" — not "added", "fixing", "removes"
- No capital first letter after the colon
- No period at the end
- Under 72 characters total

## Breaking Changes

Add `!` after the type/scope, and a `BREAKING CHANGE:` footer:

```
feat(api)!: remove deprecated /v1/users endpoint

BREAKING CHANGE: /v1/users is removed. Use /v2/users instead.
```

## Examples

```
feat(auth): add OAuth2 login via GitHub
fix(payments): handle null response from Stripe webhook
refactor(db): extract connection pool into separate module
test(auth): add integration tests for token refresh flow
chore(deps): upgrade express from 4.18 to 5.0
```
