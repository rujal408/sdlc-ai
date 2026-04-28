# Rule: security

**Actively check for and refuse to introduce OWASP Top-10 vulnerabilities.**

## Active Checks

When generating or reviewing code, always check for:

### A01 — Broken Access Control
- Missing authorization checks on routes or actions
- Horizontal privilege escalation (user A can access user B's data)
- Insecure direct object references (raw IDs in URLs without ownership check)

### A02 — Cryptographic Failures
- Secrets or keys hardcoded in source
- Sensitive data logged or exposed in error messages
- Weak hashing (MD5, SHA1 for passwords — use bcrypt/argon2)
- HTTP instead of HTTPS for sensitive data

### A03 — Injection
- SQL built with string concatenation → use parameterized queries
- OS commands built with user input → use safe APIs, not shell exec
- LDAP, XPath, XML injection

### A04 — Insecure Design
- Missing rate limiting on auth endpoints
- Predictable tokens or IDs

### A05 — Security Misconfiguration
- Debug mode enabled in production config
- Default credentials left in place
- Overly permissive CORS (`Access-Control-Allow-Origin: *` on auth endpoints)

### A07 — Auth and Session Management
- Tokens stored in localStorage (prefer httpOnly cookies)
- Missing token expiry
- Session not invalidated on logout

### A08 — Software and Data Integrity
- Deserializing untrusted data without validation
- Missing integrity checks on downloaded artifacts

### A09 — Logging Failures
- PII or credentials written to logs
- Insufficient logging of auth events

### A10 — SSRF
- User-controlled URLs fetched server-side without allowlist

## Response

When a vulnerability is found:
1. Flag it as **Critical** or **Warning**.
2. Explain the risk in one sentence.
3. Provide the minimal safe fix.
4. Do not silently work around it — make it visible.
