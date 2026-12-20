# TreeIOHDF5.jl — Design

TreeIOHDF5 0.2.15 is the last release of a package that held
[TreeAMR](https://github.com/eschnett/TreeAMR.jl)'s checkpoints from
TreeAMR 0.2.0 to 0.4.1. The checkpoints are TreeAMR's own again since
TreeAMR 0.4.2 (TreeAMR's milestone M26): their design, the file format
and the reasons for both are TreeAMR's `CODE.md`, "Checkpoint and
restart" and "Checkpoints over MPI"; why they went back is TreeAMR's
`HISTORY.md`, "Code structure". This package's own history is in
[HISTORY.md](HISTORY.md).

**Status.** Deprecated: 0.2.15 re-exports TreeAMR's functions, for
TreeAMR 0.4 only; what remains, the release and the archiving, is in
[PLAN.md](PLAN.md).

**Contents**

- [What the last release is](#what-the-last-release-is)
- [Tests](#tests)

## What the last release is

`src/TreeIOHDF5.jl` takes `save_checkpoint`, `load_checkpoint`,
`write_plain`, `read_plain` and `checkpoint_environment` from TreeAMR and
exports them, and imports HDF5, which loads TreeAMR's HDF5 extension
that implements them. Nothing else is left.

- **The same bindings, not wrappers.** `TreeIOHDF5.save_checkpoint` *is*
  `TreeAMR.save_checkpoint`, so `using TreeAMR, TreeIOHDF5` exports one
  binding twice, which Julia accepts without a warning, and code that
  names the function through either package calls one function. A
  wrapper of its own would clash with TreeAMR's export.
- **An ordinary bound, `TreeAMR = "0.4.2"`.** TreeIOHDF5 used TreeAMR's
  internals until 0.2.14 and so listed exact TreeAMR versions; 0.2.15
  uses TreeAMR's exports only, which semantic versioning covers. Every
  TreeIOHDF5 release up to 0.2.14 lists TreeAMR versions up to 0.4.1, so
  none of them loads beside TreeAMR 0.4.2, where its functions would
  clash with TreeAMR's.
- **TreeAMR 0.4 only.** The bound stops before 0.5, by which time an
  application has replaced `using TreeIOHDF5` by `using HDF5`.

## Tests

`test/runtests.jl`, one process: each of the five names is TreeAMR's
binding, and TreeAMR's HDF5 extension is loaded; a fresh process that
loads both packages prints no warning and finds one `save_checkpoint`;
and a checkpoint round-trips through the re-exports, recording no
`treeiohdf5_version`. The checkpoints' own tests, the files this package
wrote among them, are TreeAMR's `test/checkpoint_*`. Until TreeAMR 0.4.2
is registered, `Project.toml`, `test/Project.toml` and `docs/Project.toml`
take TreeAMR from its pull request's branch through `[sources]`.
