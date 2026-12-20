# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

**Contents**

- [What this is](#what-this-is)
- [Commands](#commands)
- [Repository facts](#repository-facts)

## What this is

TreeIOHDF5 is **deprecated**. Its last release, 0.2.15, only re-exports
TreeAMR's checkpoint functions (`~/src/jl/TreeAMR`, TreeAMR 0.4.2 and its
milestone M26), so that applications that load it run unchanged on
TreeAMR 0.4. The checkpoints, their design, tests, benchmarks and jobs
are TreeAMR's; change them there. `CODE.md` says what is left here and
why, `PLAN.md` the steps that remain, `HISTORY.md` how the package got
here. `TODO.md`, if there is one, is Erik's: do not modify it. Keep the
tables of contents current.

## Commands

```bash
julia --project=. -e 'using Pkg; Pkg.test()'
```

```bash
julia --project=docs -e 'using Pkg; Pkg.instantiate()'
```

```bash
julia --project=docs docs/make.jl
```

## Repository facts

- Remote `github.com/eschnett/TreeIOHDF5.jl`, branches `main` and
  `gh-pages`. **Registered in General**; TagBot tags each registered
  version.
- `[sources]` in `Project.toml`, `test/Project.toml` and
  `docs/Project.toml` name TreeAMR's pull-request branch until TreeAMR
  0.4.2 is registered; they come out before 0.2.15 is released
  (`PLAN.md`).
- Julia 1.13, the floor of every Tree* package; CI tests 1.13 only.
- Ask Erik before any push, pull request, tag or registration, each time.
