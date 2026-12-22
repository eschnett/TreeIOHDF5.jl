# TreeIOHDF5.jl

**Deprecated.** The checkpoints are
[TreeAMR](https://github.com/eschnett/TreeAMR.jl)'s own again since
TreeAMR 0.4.2: `save_checkpoint`, `load_checkpoint`, `write_plain`,
`read_plain` and `checkpoint_environment` are TreeAMR's exports, loaded
with `using HDF5`. From TreeAMR 0.2.0 to 0.4.1 they were this package's.

[![CI](https://github.com/eschnett/TreeIOHDF5.jl/actions/workflows/CI.yml/badge.svg)](https://github.com/eschnett/TreeIOHDF5.jl/actions/workflows/CI.yml)
[![Documentation](https://img.shields.io/badge/docs-dev-blue.svg)](https://eschnett.github.io/TreeIOHDF5.jl/dev)

See [CODE.md](CODE.md) for what this last release is and why,
[HISTORY.md](HISTORY.md) for how the checkpoints got here and back, and
[PLAN.md](PLAN.md) for the steps that remain.

**Contents**

- [Status](#status)
- [Moving off it](#moving-off-it)
- [Testing](#testing)

## Status

The last release, 0.2.15, re-exports TreeAMR's five checkpoint functions
under their own names — the same bindings, so `using TreeAMR,
TreeIOHDF5` names one `save_checkpoint`, and `TreeIOHDF5.save_checkpoint`
is TreeAMR's — and loads HDF5, so that an application that loads
TreeIOHDF5 runs unchanged on TreeAMR 0.4. It does not accept TreeAMR
0.5. Files are unaffected: TreeAMR reads every file this package wrote,
and TreeIOHDF5 0.2.14 reads the files TreeAMR writes.

## Moving off it

```julia
using TreeAMR, HDF5        # was: using TreeAMR, TreeIOHDF5
```

In `Project.toml`, drop TreeIOHDF5 from `[deps]` and `[compat]`, add
`HDF5 = "0.17"`, and bound TreeAMR by `"0.4.2"`. TreeAMR's migration
note, "Moving the checkpoints into TreeAMR", has the details.

## Testing

```julia
using Pkg
Pkg.test("TreeIOHDF5")
```
