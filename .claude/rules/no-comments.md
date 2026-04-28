# Rule: no-comments

**Do not add comments unless the logic is genuinely non-obvious.**

## Applies To

All code generation and editing tasks.

## Prohibited

- Restating what the code does in plain English ("// increment counter")
- Section dividers ("// --- helpers ---")
- TODO comments unless the task is explicitly deferred
- Docstrings for functions whose name + types are self-explanatory
- Comments on code you did not change

## Permitted

- Explaining *why* a non-obvious approach was chosen
- Warning about a subtle invariant or gotcha
- Linking to an external spec, RFC, or issue that explains the design
- Required docstrings in languages/codebases where they are enforced by convention

## Example

```ts
// BAD — obvious from code
const total = price + tax; // add tax to price

// GOOD — explains the why
// Stripe rounds to the nearest cent before charging; we must match that here
// or reconciliation will fail. See: https://stripe.com/docs/currencies#zero-decimal
const chargeAmount = Math.round(total * 100);
```
