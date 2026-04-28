# Rule: architecture

**Enforce modularity, reusability, and size limits across all code.**

---

## File Size Limits

| Artifact | Hard limit | Action when exceeded |
|----------|-----------|----------------------|
| Component file | 150 lines | Split into sub-components |
| Hook file | 80 lines | Extract logic into smaller hooks or utils |
| Service file | 100 lines | Split by resource or concern |
| Utility file | 60 lines | Split by responsibility |
| Route file | 40 lines | Move guards/layouts to their own files |
| Any other file | 200 lines | Refactor before adding more |

These are **hard limits**, not guidelines. If a file is approaching the limit, split it before adding new code — not after.

---

## Function Size Limits

- A function body must not exceed **30 lines**.
- If a function needs more than 30 lines, it is doing more than one thing — extract the secondary concern into a named helper.
- A React component's JSX return must not exceed **70 lines**. Extract sub-trees into named child components.

---

## Component Reusability

**Before writing a new component, check if a reusable one already exists.**

### Rule

> If a UI pattern appears more than once across the codebase, it must be extracted into `shared/components/`. Do not duplicate component code across modules.

### When to extract

| Situation | Action |
|-----------|--------|
| Same UI element used in 2+ modules | Move to `shared/components/` |
| Same UI element used in 2+ places within one module | Move to `modules/<domain>/components/` |
| Component exceeds 150 lines | Split into smaller focused components |
| Component renders 3+ distinct sections | Each section becomes a named child component |

### Naming

- Components in `shared/components/` must be generic and accept props — no hardcoded domain data.
- Name by what it is, not where it's used: `<Card>`, not `<UserCard>` (unless it is genuinely domain-specific and will never be reused).

---

## Logic Reusability

**Before writing a new hook or utility, check if equivalent logic already exists.**

### Rules

- If the same data-fetching logic appears in 2+ hooks, extract the common part into a shared hook in `shared/hooks/`.
- If the same transformation or calculation appears in 2+ places, extract it into `shared/utils/`.
- A hook must do one thing: either fetch data, or manage UI state, or encapsulate a side effect — not all three.
- A utility function must be pure: same input always produces same output, no side effects.

### Checklist before writing new logic

1. Does a hook/util with this responsibility already exist in `shared/`? → **Use it.**
2. Does a hook/util with this responsibility exist in another module? → **Move it to `shared/` and use it.**
3. Is the logic longer than 30 lines? → **Break it into smaller named functions first.**
4. Does the function do more than one thing? → **Extract the secondary concern.**

---

## Detecting Violations

Claude must flag the following as violations before completing any task:

- Any file exceeding its line limit (see table above)
- Any function or component JSX return exceeding its line limit
- Any component, hook, or utility duplicated across two or more locations
- Any component that renders 3+ distinct sections without extracting them into named children
- Any hook that mixes data fetching with unrelated UI state management
