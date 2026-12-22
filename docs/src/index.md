# TreeIOHDF5.jl

**Deprecated.** The checkpoints are TreeAMR's own again since TreeAMR
0.4.2 (TreeAMR's milestone M26): `save_checkpoint`, `load_checkpoint`,
`write_plain`, `read_plain` and `checkpoint_environment` are TreeAMR's
exports, implemented in TreeAMR's HDF5 extension, which loads with
`using HDF5`. Their documentation is
[TreeAMR's](https://eschnett.github.io/TreeAMR.jl/dev/api/io/), and so is
the file format.

From TreeAMR 0.2.0 to 0.4.1 the checkpoints were this package's. Its
last release, 0.2.15, re-exports TreeAMR's five functions under their own
names — the same bindings, so `using TreeAMR, TreeIOHDF5` names one
`save_checkpoint` — and loads HDF5, so that an application that loads
TreeIOHDF5 runs unchanged on TreeAMR 0.4. It does not accept TreeAMR 0.5.

To move off it, replace `using TreeIOHDF5` by `using HDF5`, drop
TreeIOHDF5 from `[deps]` and `[compat]`, add `HDF5 = "0.17"`, and bound
TreeAMR by `"0.4.2"`; TreeAMR's migration note, [Moving the checkpoints
into TreeAMR](https://eschnett.github.io/TreeAMR.jl/dev/migration-checkpoints/),
has the details. Files are unaffected: TreeAMR reads every file this
package wrote.

```@docs
TreeIOHDF5
```
