---
name: React Definition of Done
description: Checklist Claude must complete before declaring any React task done — components, code quality, and GitLab hygiene
type: project
---

# Definition of Done — React

> Claude must run through every section below before saying a task is complete.
> If any box is unchecked, fix it first. State which items were verified in the final response.

---

## Component Done Checklist

- [ ] Component is functional (no class components)
- [ ] Props are typed with TypeScript interfaces or PropTypes
- [ ] Component is exported correctly (named export + default export where applicable)
- [ ] No hardcoded strings that should be constants or i18n keys
- [ ] No `console.log()` left behind
- [ ] Loading state handled (skeleton, spinner, or disabled UI)
- [ ] Error state handled (error message or fallback UI)
- [ ] Empty/null state handled (empty list, missing data, null props)

---

## Code Quality Checklist

- [ ] Follows the folder structure convention in `decisions.md`
- [ ] No inline styles unless the value is genuinely dynamic and can't be a utility class
- [ ] No magic numbers — use named constants
- [ ] Every `useEffect` has a correct and complete dependency array, and could not have been replaced by derived state, an event handler, or a `key` prop reset (see `code-standards.md`)
- [ ] No direct DOM manipulation (`document.querySelector`, `innerHTML`, etc.)
- [ ] Reusable logic extracted into a custom hook if the same logic appears in 2+ components
- [ ] State is colocated as close as possible to where it is used (see `code-standards.md`)
- [ ] No unnecessary re-renders introduced (check component extraction and memoization rules)

---

## GitLab Checklist

- [ ] Related GitLab issue status updated (move to In Review / Done as appropriate)
- [ ] Commit message follows the Conventional Commits rule in `conventional-commits.md`
- [ ] No sensitive data, API keys, or secrets committed to the codebase
- [ ] No debug artifacts (commented code, test `console.log`, placeholder copy) left in

---

## Before Saying "Done"

1. Run through every checkbox above in order.
2. If **any** box is unchecked, fix the issue — do not skip or defer.
3. In the final response, list the checklist sections and confirm each was verified.

**Format for sign-off:**

```
Done. Verified:
- Component checklist: all passed
- Code quality checklist: all passed
- GitLab checklist: [issue #X updated / N/A if no issue]
```
