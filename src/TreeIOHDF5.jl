"""
    TreeIOHDF5

Deprecated. The checkpoints are TreeAMR's own again since TreeAMR 0.4.2
(its milestone M26): `save_checkpoint`, `load_checkpoint`, `write_plain`,
`read_plain` and `checkpoint_environment` are TreeAMR's exports,
implemented in TreeAMR's HDF5 extension, which loads with `using HDF5`.
From TreeAMR 0.2.0 to 0.4.1 they were this package's.

This last release re-exports TreeAMR's five functions under their own
names — the same bindings, so `using TreeAMR, TreeIOHDF5` names one
`save_checkpoint` and `TreeIOHDF5.save_checkpoint` is TreeAMR's — and
loads HDF5, so that an application that loads TreeIOHDF5 runs unchanged
on TreeAMR 0.4. Replace `using TreeIOHDF5` by `using HDF5` before TreeAMR
0.5, which this package does not accept; TreeAMR's migration note,
"Moving the checkpoints into TreeAMR", lists the changes. Files are
unaffected: TreeAMR reads every file this package wrote.
"""
module TreeIOHDF5

using TreeAMR: TreeAMR, save_checkpoint, load_checkpoint, write_plain, read_plain,
               checkpoint_environment
# Loading HDF5 loads TreeAMR's HDF5 extension, which implements the five.
import HDF5

export save_checkpoint, load_checkpoint, write_plain, read_plain, checkpoint_environment

end
