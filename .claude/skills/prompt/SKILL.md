# Skill: prompt

**Purpose:** Paraphrase the user's raw prompt into a clear, precise, and actionable instruction that an AI can understand without ambiguity, then execute that refined prompt.

---

## When to use

Load this skill when the user's request is vague, incomplete, ambiguous, or informally phrased and needs to be clarified before acting on it.

---

## Steps

1. **Receive** the user's raw prompt exactly as written.
2. **Analyze** it for:
   - Ambiguous pronouns or references ("it", "this", "that thing")
   - Missing context (which file, which function, which behaviour)
   - Vague verbs ("fix", "make it better", "do the thing")
   - Implicit assumptions the AI cannot safely infer
3. **Rewrite** the prompt as a single, self-contained instruction that:
   - Names the specific file(s), function(s), or system(s) involved
   - States the exact desired outcome or behaviour
   - Removes filler, hedging, and informal phrasing
   - Preserves the user's original intent — do not add scope
4. **Show** the rewritten prompt to the user in a `> blockquote` labeled **Refined prompt:**.
5. **Execute** the refined prompt immediately — do not ask for confirmation unless the action is destructive.

---

## Output format

```
**Refined prompt:**
> <rewritten prompt here>

---

<response to the refined prompt>
```

---

## Rules

- Never change the user's intent — only clarify it.
- Do not add requirements or features the user did not ask for.
- If the original prompt is already clear and specific, note that briefly and proceed without rewriting.
- Keep the rewritten prompt concise — one to three sentences maximum.
