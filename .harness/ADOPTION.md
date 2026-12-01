# ADOPTION — existing-repo discovery

Records how (and whether) this harness was attached to a pre-existing codebase. A cold agent
reads this to know whether work marked `COMPLETE` was built under the loop or inherited. See
`AGENTS.md` → "Mode".

## Mode
GREENFIELD — no pre-existing codebase was adopted; everything is built under the loop from F001.

> In **Adopt** mode (an existing repo), replace this file with the discovery below, filled from
> the real code, during the bootstrap's *Adopt procedure*.

## Discovery (fill in Adopt mode; replace the GREENFIELD line above)
- **Adopted on**: <date> — harness attached to an existing codebase.
- **Stack / toolchain**: <languages, frameworks, package manager, test/build runners> — also
  written to `SESSION-CHECKLIST.md` → Commands and `AGENTS.md` → Tech stack.
- **Archetype**: <A full-stack / B DevOps-IaC / C Airflow / D docs-tooling-library> + why.
- **Baseline at adoption**: <the repo's own suite: exact command -> result>. A green baseline is
  the evidence for adopted `COMPLETE` features; red/missing is logged in `BLOCKERS.md` and
  standing it up is the first task.
- **Module map**: <top-level modules/packages and what each does> — feeds `MODULES.md`.
- **Boundaries codified**: <the real import rules written into `rules/layer-boundaries.md`> plus
  any existing violations recorded as debt in `BLOCKERS.md` (don't silently bless them).
- **Reconstructed roadmap**: <which shipped capabilities became F0xx `COMPLETE`, and the next
  `NOT STARTED` increment(s)>.

## Gaps / risks found during adoption
<missing tests, undocumented areas, boundary violations, dead code — triage each into
`BLOCKERS.md` as debt or into `ROADMAP.md` as a future feature>
