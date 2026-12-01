# CLAUDE.md — this repository runs on a build harness

This repo is governed by a portable, closed-loop build **harness**. Its rules are tool-neutral
and shared with every other agent via one canonical file.

> **Canonical operating contract: [`.harness/AGENTS.md`](.harness/AGENTS.md). Read it in full
> before doing anything, and follow it even where it overrides your defaults.**

This file is only a pointer — do not duplicate the contract here; edit `.harness/AGENTS.md`.
The import below loads the contract every session; Claude-only usage lives in `.claude/`.

@.harness/AGENTS.md
