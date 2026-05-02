# Rule: architecture

**File limits, function limits, component reusability, logic reusability, modularity.**

---

## Hard File Limits

| Type | Limit | Action |
|------|-------|--------|
| Component | 150 lines | Split into sub-components |
| Hook | 80 lines | Extract into smaller hooks/utils |
| Service | 100 lines | Split by resource or concern |
| Utility | 60 lines | Split by responsibility |
| Route | 40 lines | Move guards/layouts to own files |
| Other | 200 lines | Refactor before adding |

These are **hard limits**. Refactor before exceeding.

---

## Function Limits

- Body: max 30 lines. Exceeding = multiple concerns → extract.
- Component JSX return: max 70 lines. Exceeding = extract sub-trees into named children.

---

## Component Reusability

If a UI pattern appears 2+ times, extract to `shared/components/`. Never duplicate component code.

| Situation | Action |
|-----------|--------|
| Same element in 2+ modules | `shared/components/` |
| Same element 2+ times in one module | `modules/<domain>/components/` |
| Component >150 lines | Split |
| 3+ sections | Each becomes named child |

Name by what it is, not usage: `<Card>` not `<UserCard>` (unless genuinely domain-specific).

---

## Logic Reusability

| Situation | Action |
|-----------|--------|
| Same data-fetch in 2+ hooks | Extract to `shared/hooks/` |
| Same transform 2+ places | Extract to `shared/utils/` |
| Hook does 2+ things | Split (one concern per hook) |
| Util has side effects | Move to hook or component |

**Before writing logic:**
1. Does this exist in `shared/`? → Use it.
2. Exists in another module? → Move to `shared/` and use it.
3. >30 lines? → Break into smaller functions first.
4. Multiple concerns? → Extract secondary concern.

---

## Violation Detection

Flag before completing any task:
- File exceeding line limit
- Function/component JSX exceeding line limit
- Component/hook/util duplicated 2+ locations
- Component with 3+ sections not extracted to named children
- Hook mixing data fetching with unrelated UI state management
