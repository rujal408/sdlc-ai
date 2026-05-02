# Rule: security

**Check for and refuse OWASP Top-10 vulnerabilities.**

---

## Active Checks

### A01 — Broken Access Control
- Missing authorization checks on routes/actions
- Horizontal escalation (user A accesses user B's data)
- Insecure direct object references (IDs in URLs without ownership check)

### A02 — Cryptographic Failures
- Secrets hardcoded
- Sensitive data in error messages or logs
- Weak hashing (MD5, SHA1 for passwords — use bcrypt/argon2)
- HTTP for sensitive data (use HTTPS)

### A03 — Injection
- SQL with string concatenation → parameterized queries
- OS commands with user input → safe APIs
- LDAP, XPath, XML injection

### A04 — Insecure Design
- Missing rate limiting on auth endpoints
- Predictable tokens/IDs

### A05 — Misconfiguration
- Debug mode in production
- Default credentials
- Overly permissive CORS on auth

### A07 — Auth/Session
- Tokens in localStorage (use httpOnly cookies)
- Missing token expiry
- Session not invalidated on logout

### A08 — Integrity
- Deserializing untrusted data
- Missing integrity checks on artifacts

### A09 — Logging
- PII/credentials in logs
- Insufficient auth event logging

### A10 — SSRF
- User URLs fetched server-side without allowlist

---

## Response

When found:
1. Flag as **Critical** or **Warning**
2. Explain risk (one sentence)
3. Provide minimal safe fix
4. Make it visible (don't silently work around)
