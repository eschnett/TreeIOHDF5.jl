# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

**Contents**

- [Read first, and where things go](#read-first-and-where-things-go)
- [Commands](#commands)
- [Rules and sharp edges](#rules-and-sharp-edges)
- [Repository facts](#repository-facts)

## Read first, and where things go

TreeIOHDF5 is checkpoint and restart for TreeAMR meshes through HDF5, a
**companion package** of TreeAMR (`~/src/jl/TreeAMR`): it uses TreeAMR's
internals, listed in TreeAMR's `CODE.md`, "Companion interface", and so
accepts only the TreeAMR versions it was tested against. Read `CODE.md`
before changing anything non-trivial. The markdown files follow
TreeAMR's map:

- `README.md` — for users: what it does, an example, the status.
- `CLAUDE.md` — this file: commands, rules, repository facts. Keep it
  short.
- `CODE.md` — the current design and the reasons for it, present tense;
  mark only what is not settled, as **(open)** or **(proposed)**.
- `PLAN.md` — the concrete next steps, each with how one knows it is done.
- `HISTORY.md` — who decided what and when, designs tried and replaced,
  superseded measurements. TreeAMR's milestone records (M9a, M7 steps 6
  and 6b, M12 step 6), under which this code was built, stay in TreeAMR's
  `HISTORY.md`.
- `TODO.md`, if there is one, is Erik's: do not modify it.

When the implementation shows the design was wrong or incomplete, fix
`CODE.md` to describe the current state and record in `HISTORY.md` what
changed, when and why. Keep the tables of contents current (`##` and
`###` for `CODE.md`, `PLAN.md`, `HISTORY.md`; `##` for `README.md` and
this file), and update every reference to a heading you rename.

## Commands

The tests run in tiers, each within a budget, by the rules of TreeAMR's
`TESTING.md`, which hold for every Tree* repository; `CODE.md`, "Tests",
says what is in which tier here. The tier variable is
`TREEIOHDF5_TEST_TIER` (`quick` unless set; `gate`, `full`). A run sizes
itself by its core budget (`TREE_TEST_CORES`, three unless set), never
by the machine, and takes the machine-wide test lock. The layout over
processes, the tiers and the lock are TreeAMR's shared test code,
`test/shared/TreeTests.jl`, which `runtests.jl` includes from the TreeAMR
it tests against.

**Before opening a pull request, run the local run**: the quick tier, in
three processes of one thread, then the MPI test, its serial reference
and its two `mpiexec` jobs one after the other (294 s measured; the
budget is 5 min):

```bash
JULIA_NUM_PRECOMPILE_TASKS=3 julia --project=. -e 'using Pkg; Pkg.test()'
```

A single test file, or several, in one process, whatever their tier:

```bash
julia --project=test test/runtests.jl restart_tests
```

**Before a merge, the gate**: the gate tier on a cluster, on the pull
request's head commit, as `jobs/gate.toml` (a CPU node: bounds-checked,
on threads, and the MPI test under the site's MPI) and
`jobs/gate-gpu.toml` (the device round trip on CUDA). `ci/gate.sh` finds
TreeAMR's script in the test environment, which must be instantiated,
and runs it on this repository: it snapshots the commit, submits both
and reports; with `--post` it sets the commit status `gate`, which a
session may do on the head commit of a pull request it opened and
nowhere else. `TESTING.md` is the standing answer for these jobs; the
benchmark jobs below still need Erik's:

```bash
ci/gate.sh submit --site symmetry --post
```

```bash
ci/gate.sh collect --site symmetry --post
```

GitHub runs the quick tier on a pull request and on `main`, and the gate
tier on a schedule (`HISTORY.md`, "CI").

On a fresh clone, instantiate the test and docs environments first.
They take TreeAMR from General and this package as `..`, through
`[sources]`:

```bash
julia --project=test -e 'using Pkg; Pkg.instantiate()'
```

Docs build, the only place the guide's doctest runs:

```bash
julia --project=docs -e 'using Pkg; Pkg.instantiate()'
```

```bash
julia --project=docs docs/make.jl
```

The device round trip, `device_tests.jl`, with `TREEAMR_TEST_BACKEND=metal`
(or `cuda`) in a scratch environment that has the device package beside
the test dependencies; the test environment must not gain one. The
local run's device half on the laptop, and the gate's on CUDA:

```bash
TREEAMR_TEST_BACKEND=metal julia --project=<env> test/runtests.jl device_tests
```

`bench/checkpoint.jl` times `save_checkpoint` and `load_checkpoint` for
each HDF5 filter setting, on a smooth wave pulse and a blast wave with a
uniform atmosphere, and prints the file size, the ratio and GB/s for a
save with `sync = false`, one with the default `sync = true` (which adds
the flush to stable storage: `fsync`, or `F_FULLFSYNC` on macOS, where
`fsync` does not wait), and a load. It runs in the benchmarks' own
environment, `bench/Project.toml`, which takes this checkout by path and
adds MPI and the filter packages (H5Zzstd, H5Zlz4, H5Zbitshuffle); in
the test environment it measures the built-in filters only — never add
the filter packages to `test/Project.toml`. `TREEAMR_BENCH_DIR` puts the
files on the file system under test. A load right after a save reads
the page cache; `CODE.md`'s "Throughput and filters" under "Checkpoint
and restart" has the numbers and that caveat:

```bash
julia --project=bench -e 'using Pkg; Pkg.instantiate()'
```

```bash
julia --project=bench bench/checkpoint.jl
```

Cluster jobs are SimLaunch specs in `jobs/` (`~/src/jl/SimLaunch`, its
`SPEC.md` and `CONVERTING.md`; Symmetry's profile is Erik's own, in
`~/.config/simlaunch/sites/`): `checkpoint-mpi.jl` is the checkpoint
throughput on Symmetry's BeeGFS under MPICH_jll, `checkpoint-stress.jl`
and `checkpoint-stress-hpcx.jl` run `bench/checkpoint_stress.jl`, the
reproducers of the multi-node checkpoint loss, from `save_checkpoint`
(now the part-file writer, verified by serial loads on two nodes;
`STRESS_IO`) down to plain `pwrite`, and `checkpoint-smoke.toml` runs
the benchmark at a size that takes seconds, on the laptop or anywhere.
The study's project is `bench/`, so the snapshot is taken of it and the
specs' commands are relative to it. Each spec's header says how to run
it and what differs from the script it replaced; `simlaunch submit …
--dry-run` shows the batch script without a connection. Submitting is a
job on a cluster: ask Erik first. Which runs of a job finished is the
submitter's to check (`simwatch --print <directory>`), and `submit --run
<label>` names the missing ones.

```bash
simlaunch snapshot bench --study <study>
```

```bash
simlaunch prepare <study> --site local --spec jobs/checkpoint-smoke.toml
```

```bash
simlaunch submit <study> jobs/checkpoint-smoke.toml --site local --wait
```

The hand-written scripts they replaced were deleted on 2026-11-18, after
each spec's run on Symmetry had been compared with theirs (`PLAN.md`,
"Cluster jobs through SimLaunch"). `bench/checkpoint_inspect.jl` and
`bench/checkpoint_layout.jl` read a damaged shared file of step 6.
Nothing writes one file from several processes any more; anything that
would must be checked with the stress reproducers first.

## Rules and sharp edges

- **A checkpoint stores what cannot be recomputed**; do not add JLD2 or
  `Serialization`, and rename with `Base.Filesystem.rename`, not
  `mv(…; force = true)` (`CODE.md`, "Rules that span several files" and
  "Checkpoint and restart").
- **No file of a checkpoint has two writers or two openers.** Do not
  reintroduce parallel HDF5 or MPI-IO ("Checkpoints without parallel
  I/O" under "Checkpoints over MPI").
- **The file format is TreeAMR's, and stays readable.** The group
  `/TreeAMR.jl`, the format names, `format_version` and `features`, and
  `treeamr_version` (TreeAMR's version) are what every file since M9a
  holds; an additive field with an obvious default needs no bump, a
  change of meaning does ("Versioning").
- **Never call MPI here.** Every message goes through TreeAMR's
  communicator verbs.
- **Use only the companion interface** of TreeAMR (TreeAMR's `CODE.md`,
  "Companion interface"); a name outside it is a change to TreeAMR's
  list first. `[compat] TreeAMR` lists exact versions: append one, in a
  compat-only release, once the suite passes against it.
- Conventions are TreeAMR's: 4-space indent, about 90 columns, explicit
  `return`, `ArgumentError`s that say why, testset names that are
  claims.

## Repository facts

- Remote: `github.com/eschnett/TreeIOHDF5.jl`, branches `main` and
  `gh-pages`. 0.1.0 is the first version registered in General; TagBot
  tags each registered version with the `DOCUMENTER_KEY` deploy key.
  Work on a branch, and do not commit, push, tag or register without
  being asked.
- The test helpers `oracles.jl`, `tables.jl`, `ball.jl`,
  `ghost_oracles.jl`, `wave.jl` and `burgers.jl` are verbatim copies of
  TreeAMR's; the `CODE.md` they cite is TreeAMR's.
- Julia 1.13 is the floor, as for TreeAMR (`HISTORY.md`, "The Julia
  floor"); CI tests 1.13 only. A pull request and a push to `main` run
  the quick tier on Linux, bounds checks forced, in two jobs; the gate
  tier, macOS (arm64) and coverage run on a schedule, daily when `main`
  changed and every Monday, and Markdown-only changes run nothing
  (`HISTORY.md`, "CI"). So **run the local run before opening a pull
  request**, which is the arm64 run the pull request does not get, **and
  the gate before it is merged** ("Commands").
- All `Manifest.toml` files and `docs/build/` are gitignored.
