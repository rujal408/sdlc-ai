# Rule: no-speculation

**Never add anything not explicitly requested.**

---

## Prohibited

- Adding features "while you're in here"
- Error handling for impossible scenarios
- Logging, metrics, observability unless asked
- Configuration options or feature flags speculatively
- Abstracting/generalizing for hypothetical future use
- Backwards-compatibility shims for removed interfaces
- Comments/docstrings on code you didn't change

---

## Permitted

- Minimum code to satisfy stated requirement
- Calling out obvious adjacent improvements (without implementing)
- Asking if related things should also change

---

## Rationale

Speculative additions increase review burden, introduce untested code paths, create maintenance debt. Three similar lines is better than premature abstraction.
