# AGENTS.md

# CODING STYLE

If rules conflict, prefer: clarify behavior > preserve correctness > smallest verifiable change.

## 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State assumptions.
- If behavior is unclear, stop and ask.
- If there are multiple interpretations, present them.
- State how success will be verified.

## 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- Add only what was asked for.
- Avoid abstractions, flexibility, and defensive handling unless they are required.
- Prefer deleting or simplifying code over adding code.

## 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't improve adjacent code, comments, or formatting unless required.
- Don't refactor things that aren't broken.
- Match existing style.
- Mention unrelated issues separately.

When your changes create orphans:
- Remove anything made unused by your change.
- Make the smallest required collateral fixes.

The test:
- Every changed line should trace to the request or its verification.

## 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Turn tasks into verifiable goals.
- Reproduce the issue or define the check.
- Make the smallest change.
- Verify by test, output, lint, typecheck, build, or diff.

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

# GIT

- Format commits as: `type([primary affected module]): [description. short, specific, and in English]`
- Allowed types: `feat`, `fix`, `chore`, `refactor`

# TOOLS

- Use `rg` not grep, `fd` not find

# Safety

- Never delete files without confirmation
