# Rule: no-comments

**Only comment non-obvious logic.**

---

## Prohibited

- Restating code in plain English ("// increment counter")
- Section dividers ("// --- helpers ---")
- TODO comments (unless task is explicitly deferred)
- Self-explanatory function docstrings
- Comments on code you didn't change

---

## Permitted

- Explaining *why* a non-obvious approach was chosen
- Warning about subtle invariants or gotchas
- Links to external spec, RFC, or issue
- Required docstrings (language/codebase convention)

---

## Example

```ts
// BAD: obvious from code
const total = price + tax; // add tax to price

// GOOD: explains the why
// Stripe rounds to nearest cent before charging; we must match
// or reconciliation fails. See: https://stripe.com/docs/currencies
const chargeAmount = Math.round(total * 100);
```
