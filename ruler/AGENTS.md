# AGENTS.md

<!-- Run /init to auto-populate (or CLAUDE_CODE_NEW_INIT=1 for interactive setup) -->
<!-- Keep under 200 lines. If removing a line wouldn't cause mistakes, cut it -->
<!-- HTML comments like these are stripped from context — free for maintainer notes -->

## Project Overview

<!-- Fill in what Claude can't discover from reading code:
- Name: [PROJECT_NAME]
- Stack: [e.g., Next.js 15, Tailwind, Prisma]
- Description: [What this project does]
- Apps:
- apps/web → Next.js frontend
- apps/api → Go backend
- packages/ui → shared UI
-->

## Architecture

<!-- Architecture Rules:
- Business logic must stay in domain layer
- API routes must remain thin
- Never call database directly from controllers
- Shared types live in packages/contracts
-->

## Build, Test & Verify

<!-- The #1 way to improve Claude's output: give it verification commands.
- Install: `bun install`
- Dev: `bun dev`
- Build: `bun run build`
- Test (all): `bun test`
- Test (single): `bun test path/to/test`
- Lint: `bun run lint`
- Type check: `bunx tsc --noEmit`
-->

## Critical Constraints

<!-- negative constraints is more effective than positive guidance:
- Do not introduce Redux
- Do not use class components
- Do not refactor unrelated modules
- Never bypass repository layer
-->

## Additional docs

<!--
- Frontend rules: @docs/frontend-rules.md
- API contracts: @docs/api-contracts.md
-->
