# Rule: no-speculation

**Do not add anything that was not explicitly requested.**

## Applies To

All code generation, editing, and refactoring tasks.

## Prohibited

- Adding features "while you're in here"
- Adding error handling for scenarios that can't happen
- Adding logging, metrics, or observability unless asked
- Adding configuration options or feature flags speculatively
- Abstracting or generalizing code for hypothetical future use
- Adding backwards-compatibility shims for removed interfaces
- Adding comments or docstrings to code you didn't change

## Permitted

- The minimum code to satisfy the stated requirement
- Calling out (without implementing) obvious adjacent improvements
- Asking the user if a related thing should also be changed

## Rationale

Speculative additions increase review burden, introduce untested code paths,
and create maintenance debt. Three similar lines of code is better than a
premature abstraction.
