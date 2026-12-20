# TreeIOHDF5.jl — History

How the checkpoints got where they are: the decisions and their dates,
the designs tried and replaced, and measurements of code that no longer
exists. The current design is in [CODE.md](CODE.md).

**The design document cited below.** Until 0.2.15 this package's
`CODE.md` held the checkpoints' design; with the return to TreeAMR it
went to TreeAMR's `CODE.md`, as "Checkpoint and restart" and
"Checkpoints over MPI", and a section of `CODE.md` named below is
there now.

**Step numbers.** "M9a", "M7 step 6", "step 6b" and the like are the
milestones and steps of TreeAMR, under which this code was built; their
records are in
[TreeAMR's HISTORY.md](https://github.com/eschnett/TreeAMR.jl/blob/main/HISTORY.md#milestones).

**Contents**

- [The split from TreeAMR](#the-split-from-treeamr)
- [The return to TreeAMR](#the-return-to-treeamr)
- [The Julia floor](#the-julia-floor)
- [Checkpoint and restart](#checkpoint-and-restart)
  - [A limb type's name on Julia 1.14](#a-limb-types-name-on-julia-114)
  - [Every stored state unified](#every-stored-state-unified)
  - [M25: sets declared by components](#m25-sets-declared-by-components)
  - [M21: a symmetry of the patches' own](#m21-a-symmetry-of-the-patches-own)
  - [M20: the appendix](#m20-the-appendix)
- [Checkpoints over MPI](#checkpoints-over-mpi)
  - [Parallel checkpoints](#parallel-checkpoints)
- [CI](#ci)
- [Cluster jobs](#cluster-jobs)

## The split from TreeAMR

The checkpoints left TreeAMR on 2026-10-08, decided with Erik; TreeAMR's
`HISTORY.md`, "Code structure", has the decision and its reasons. Until
then they were TreeAMR's package extension `TreeAMRHDF5Ext`
(`ext/TreeAMRHDF5Ext.jl`) over the weak dependency HDF5 (`[compat]`
0.17), because TreeAMR's only hard dependency was KernelAbstractions, and
an application that never checkpoints should not load HDF5 and its
binaries; TreeAMR's `src/checkpoint.jl` held the docstrings, stubs
without methods, and an error hint that said to load HDF5 while the
extension was not loaded. The move kept the file format, and added the
provenance field `treeiohdf5_version`. The test that the functions say
to load HDF5 when it is not loaded went with the error hint.

Outflow faces came to TreeAMR on 2026-10-13 (TreeAMR's `HISTORY.md`,
"Domain and boundaries"), stored with the reflecting faces in one field
of face kinds, so the field this package read, `forest.reflecting`, went
away; it reads `reflecting_faces` and `outflow_faces` instead, and its
files gained the `outflow` attribute and feature.

## The return to TreeAMR

On 2026-12-19 Erik decided that the split had been a mistake: the two
packages stayed too tightly coupled. Of this package's 26 releases in
the ten weeks after it, 13 changed nothing in `src/` and only appended a
TreeAMR version to the exact-version list, and every other one followed
a TreeAMR milestone whose format decisions were taken in TreeAMR's
design. The checkpoints went back to TreeAMR in its 0.4.2, as its HDF5
extension (TreeAMR's M26; its `HISTORY.md`, "Code structure", has the
record and the decisions). The code, its tests, its design and this
history were copied into TreeAMR from be81e82 (0.2.14), without their
git history, which stays here. This package's last release, 0.2.15,
re-exports TreeAMR's functions as the same bindings, so that the
downstreams run unchanged on TreeAMR 0.4, and takes an ordinary bound on
TreeAMR, since it uses exports only.

## The Julia floor

The package supported Julia 1.11 and later, TreeAMR's floor, until
0.1.1; CI tested 1.11 and the latest release, and the documentation was
built on the latest. On 2026-10-16 Erik raised the floor of all the
Tree* packages to Julia 1.13, because supporting the earlier versions
slows development and is not useful at the moment. Release 0.1.2 makes
that change and accepts TreeAMR 0.2.3, the matching TreeAMR release,
whose only change is the same floor; nothing else changed. CI and the
documentation build run on 1.13 only. No code in `src/`, `test/`,
`docs/` or `bench/` depended on the Julia version.

The rename rule in `CODE.md` ("Rules that span several files") gave
1.11 as the reason not to use `mv(…; force = true)`: there it removed
the target before renaming. On 1.13 `mv(…; force = true)` tries a plain
rename first, but when that fails it still removes the target and
retries, and finally copies; a checkpoint must never be left with
neither the old file nor the new one, so the rule stands, now without
the version.

## Checkpoint and restart

*(Designed 2026-09-29 as M9a, before implementation, and decided with
Erik the same day except where marked; implemented, and its throughput
measured, the same day — see "Throughput and filters" below.)*

The checkpoint (M9a) was designed on 2026-09-29, before implementation, and decided with Erik the same day; it was implemented, and its throughput measured, the same day. Format version 1 was written through M7's step 6; version 2, the files per I/O process, came with step 6b (decided 2026-10-02 with Erik). The checksums were added in M7 on 2026-10-02, decided with Erik after a parallel file came back damaged; not using HDF5's own checksums was decided the same day with Erik, and checked. Version 2 bumped the format after all, for the part files, which a reader must understand; the checksums alone would not have. The element-type name was amended in the implementation: the design said `string(T)`. `sync = true` was added on 2026-09-29, after the first implementation, which left it as an open question. Rotating forests were designed for M12 on 2026-10-03 and amended in M12 step 6 the same day (the attribute and the feature go together). Forests of patches were added for TreeAMR's M17 on 2026-11-02, under the feature `patches` and with no format bump; TreeAMR's plan for M17 had said, in its PLAN.md, "a format version", and the precedent of M12, M14 and M16, each a feature without a bump, decided it (the reasons are in CODE.md, "Forests of patches"). The original plan was that under M7 each rank compresses its own chunks.

**Parallel I/O and M7** (the facts checked 2026-09-29 against the HDF
Group's "Collective Calling Requirements in Parallel HDF5
Applications", "A Brief Introduction to Parallel HDF5" and "HDF5
Parallel Compression", and HDF5.jl's MPI page; the design is not
decided).

- In parallel HDF5 only raw data transfers — `H5Dwrite`, `H5Dread` —
  may run independently per rank, and any number of them. Every call
  that creates or changes the file's structure or metadata is
  collective: creating, opening, flushing and closing the file;
  creating groups, datasets and attributes; writing an attribute;
  extending a dataset. All ranks make the same call with the same
  arguments, so every rank pays for every object, and that cost does
  not fall as ranks are added. A layout whose object count grows with
  the blocks or the ranks — one dataset per variable, level and
  component, as in CarpetIOHDF5 — makes metadata the part that does not
  scale.
- Writing a filtered (compressed) dataset in parallel needs HDF5 ≥
  1.10.2 and collective writes. A chunk that several ranks write is
  given one owner, and the others send it their parts.
- This layout keeps the object count fixed: about a dozen, two more per
  field set, plus the application's plain data, and none of it depends
  on the number of blocks or ranks. Each rank's blocks are one
  contiguous hyperslab of every dataset, since an M7 rank holds a
  contiguous range of the curve and the curve is the block axis. And a
  chunk is one block, so under compression every chunk has one writer
  and none moves between ranks.
- The alternative many codes use is one file per I/O process plus a
  wrapper file (CarpetIOHDF5's per-process output, AthenaK's per-rank
  restart, a Conduit Blueprint root file). It is easy to write and
  needs no collective metadata, but it is awkward to read back on a
  different rank count, where each reader must find the files that
  hold its range; SAMRAI's restart requires the same process count
  unless a separate redistribution tool is run.
- **Decided:** M9a is serial. Which parallel design M7 uses is
  benchmarked first, on Symmetry and other HPC systems; this layout is
  the candidate, not a commitment. If the shared file does not hold up,
  M7 bumps `format_version`, and that is accepted. *(Amended
  2026-10-01, decided with Erik: parallel HDF5 into this layout is part
  of M7, with `format_version` unchanged, and the benchmark became M7's
  step 6 instead of a precondition — the shared file is built and then
  measured, and the per-process files remain the fallback if it does
  not hold up. The design, and the check that the stock HDF5_jll is
  already a parallel build, are under
  [Distributed meshes](https://github.com/eschnett/TreeAMR.jl/blob/main/CODE.md#distributed-meshes).)* *(Step 6 of M7 built it:
  the version-1 layout written and read by every rank of a distributed
  forest at once, a file loading on any rank count; what it settled is
  under "Parallel checkpoints" there.)* *(Measured on Symmetry's
  BeeGFS in step 6, 2026-10-02: the shared file lost data between
  nodes until ROMIO's read-modify-write was turned off, and its rate
  did not grow with nodes; it is to be replaced by files per I/O
  process, decided that day with Erik. The account is under "Parallel
  checkpoints".)* *(Step 6b, decided 2026-10-02 with Erik: the shared
  file is replaced by one file per I/O process and an index — the
  alternative of the fourth bullet — with every file written by one
  process and opened by one, and `format_version` becomes 2. The
  awkwardness that bullet names is met by an index that lists every
  part's block range, so a reader on any rank count knows which part
  holds which blocks; the design is "Checkpoints without parallel I/O"
  in [Distributed meshes](https://github.com/eschnett/TreeAMR.jl/blob/main/CODE.md#distributed-meshes).)*

**Formats considered** (a survey, 2026-09-29). No existing standard
fits a leaf-only octree checkpoint. VTKHDF has no non-overlapping AMR
type: its `OverlappingAMR` must be sorted by level, and VTK's
non-overlapping AMR exists only in the XML `.vthb` format. Conduit
Blueprint associates fields with vertices or elements only, so it has
no face or edge centering. openPMD's mesh-refinement extension is still
an open pull request. AMReX, Chombo and Carpet store overlapping
hierarchies, with coarse data under fine. For checkpoints the norm is a
code's own versioned HDF5 schema — Parthenon, FLASH, Athena++,
CarpetIOHDF5 — or its own binary format (AMReX, AthenaK, p4est).
Parthenon's `.rhdf` is the closest model, and the one followed here:
one dataset per variable over all blocks in Z-order, a block table,
collective hyperslab writes with one block per chunk, restart on any
rank count, and one integer format version. What is done differently
is keys relative to their root, no stored coordinates, and a features
list beside the version. JLD2 is set aside because it records Julia
type names, which ties a file to the definitions that wrote it, and
because it has no MPI.

M9a left open (2026-09-29) the parallel I/O design for M7: one shared file, as the version-1 layout allows, against one file per I/O process plus a wrapper file, to be benchmarked on Symmetry and other HPC systems first. Decided 2026-10-01 with Erik: the shared file, with its throughput on a cluster file system to be measured in M7's step 6. Measured there, 2026-10-02: on BeeGFS the shared file lost data between nodes until ROMIO's read-modify-write was turned off, and did not get faster with nodes; it was replaced by one file per I/O process with an index file, decided that day with Erik. The missing-filter refusal was found on 2026-09-29, measuring M9a.

### A limb type's name on Julia 1.14

Until 2026-12-06 a limb type was named in a file, and matched on load,
by what `show` printed in a module importing only Base, which already
replaced `string(T)` in M9a (above). On 2026-12-06 the suite, run
against TreeAMR's M24 branch on Symmetry, whose site Julia is
1.14.0-beta2, failed four tests in `checkpoint_tests.jl`: Julia 1.14
prints `MultiFloat{Float32, 2}` by its alias, `Float32x2`, so a file
written under 1.13 — the version-1 fixtures among them — refused to load
under 1.14 even with `types = (Float32x2,)`. The same suite passed in
full under Julia 1.13 on Trillium, so M24 was not involved. The name is
now formed from the type's structure (CODE.md, "Element types" under
"Checkpoint and restart"), which spells every type as 1.13 printed it,
except where 1.13 itself chose an alias (`MultiFloats.Float16x{3}`). A
load still accepts the printed spelling, and an alias the type's own
module binds to it, so files written either way load under either
version. The format is unchanged: a file that holds a name the new code
writes differently (an alias, or `NTuple{4, Float32}` for a tuple of
limbs) still loads by the printed spelling, and needed no bump
("Versioning"). The refusal that lists the types a caller passed names
them the new way, and the tests assert on names that do not depend on
the running Julia.

### Every stored state unified

TreeAMR 0.3.3 (2026-12-01) made it a rule that every state an
application stores is unified (Erik's decision that day): each
right-hand side ends with `unify!(du, …)`, and a regridded state is
filled with the new schedule before it is gathered; `isunified` checks
it. The library needed no change, since a checkpoint stores and loads
the state bit for bit. Its tests did not follow the rule: the quadrant's
and the MPI workload's right-hand sides did not unify, the chunked
drivers saved the working array straight from `regrid!`, and the
`name => fs` form was documented as right for a working array from
`fill_by_coordinates!` or `regrid!`, neither of which is unified on a
set with a vertex-like dimension. 0.2.2 brings them under the rule and
checks with `isunified` that a restart's state loads unified, serially
and at every rank count. The compat entry became `=0.3.3` alone, not
appended to (Erik, 2026-12-01): the suite calls `isunified`, which
earlier versions lack, and only versions the suite runs against are
listed; a user of TreeAMR 0.3.0 to 0.3.2 keeps TreeIOHDF5 0.2.1, which
0.2.2 adds no library code to.

TreeAMR 0.3.4 (2026-12-03) changed nothing under its `src/`; it is the
first release that holds the shared test code of the Tree* packages.
0.2.3 is the compat-only release that appends `=0.3.4`. The suite ran
against TreeAMR's commit before that release was registered, as a
cluster job from a scratch copy whose `[sources]` named TreeAMR's
checkout (TreeAMR's `jobs/downstream.toml`), on a CPU node of Fir, job
8372730: 1247 tests passed on 8 threads in 3 min 49 s.

TreeAMR 0.3.5 (2026-12-04) refuses two layouts that its glues cannot
unify: an edge or face set across a glue that exchanges two axes, also
when the set is interpolated across its glues or built as a unify
schedule, and a patch corner's line in a unify schedule for a set that
copies across its glues. Neither touches the companion interface, and
no checkpoint the suite writes uses such a layout. 0.2.4 is the
compat-only release that appends `=0.3.5`. The suite ran against
TreeAMR's commit 0221112 the same way, on the 24 host cores of one of
Trillium's H100 nodes (an EPYC 9654), its GPU unused, since Symmetry's
AMD nodes were all taken and Nibi's queue had a four-hour wait: job
1485226, 1247 tests passed on 8 threads in 4 min 27 s.

TreeAMR 0.3.6 (2026-12-06) lets a field set declare its variables as
components of Cartesian tensors (its M24). `FieldSet` gains the field
`components`, which a checkpoint does not store: a set declared by
components holds in `parity`, `rotation` and `halfturn` what the
keywords would, so it reloads with identical tables, and saving the
components is a later feature of the format. 0.2.5 is the compat-only
release that appends `=0.3.6`. The suite ran against TreeAMR's commit
7a47855, whose code is the released 0.3.6's, on Julia 1.13 on the host
cores of one of Trillium's H100 nodes, since Symmetry's AMD nodes were
down or reserved: job 1488568, 1250 tests passed on 8 threads in 8 min
12 s. Run first on Symmetry under its site Julia, 1.14.0-beta2, it
failed 4 tests that name MultiFloats' type, which Julia 1.14 prints by
its alias; that is fixed apart from this release (eschnett/TreeIOHDF5.jl#22).

### M25: sets declared by components

TreeAMR's M24 (0.3.6) let a field set be declared by its tensor
components, from which it derived the keyword declarations; this package
saved those keywords, so a set declared by components came back declared
by keywords, and no `SetGroup`, which needs components, could be formed
from it. TreeAMR's M25 (TreeGRRMHD's AMR-16) added components in a
patch's chart basis, whose sets have no keyword declaration at all. Erik
decided on 2026-12-07, in TreeAMR's review of M25, that this package
saves the components of every set declared by them and lists a feature
only for a file holding a chart set, rather than refusing chart sets or
saving the derived tables, which would tie the file to a layout M25
itself changed (TreeAMR's `HISTORY.md`, M25). The components are plain
arrays beside the keywords (`CODE.md`, "Sets declared by components"),
and the feature is `chart_basis`. Written by this branch, a Cartesian
set's file loads in TreeIOHDF5 0.2.7 with TreeAMR 0.3.6 as the same set,
declared by keywords, and a chart group's file is refused there by the
feature. The tests that compared a restarted set's `factors` and
`rotvars`, and the oracle that counted groups by `factorcol`, compare
and count by M25's tables, through TreeAMR's `tables.jl`, copied as its
other test helpers are. Until TreeAMR released M25, the branch took
TreeAMR from M25's branch through `[sources]`; 0.2.9 takes it from
General again and appends `=0.3.9`, the release that carries M25.

### M21: a symmetry of the patches' own

TreeAMR 0.3.1 (its M21, 2026-11-30) gave a forest of patches faces of its
own and turned glue entries, and `patch_keywords` new fields. TreeAMR was
released before this package was tested against it; with `[compat]
TreeAMR = "=0.3.0"` that was safe, since nothing installed the two
together, but merely appending `=0.3.1` would have saved such a forest
without its symmetry. 0.2.1 adds the feature `patch_symmetry`, its own
attribute for the turn's plane rather than the brick's `rotating`, and
appends `=0.3.1`. The suite passes against both TreeAMR 0.3.0 and 0.3.1;
the round trips of a quarter turn as glue entries (2D, and 3D under a
patch's own mirror), a half turn, and two swapped patches with mirror and
outflow faces of their own are bit for bit in the forest's arguments,
its digest and the fill, and each damaged file is refused with its
reason.

### M20: the appendix

TreeAMR's M20 (ghosts interpolated across a glue) gives a vertex set over
a forest of patches an appendix: the glued high face planes its blocks
own, after the cores in the state vector, a number of points that varies
from block to block. Erik chose on 2026-11-24 how a checkpoint stores it,
between two layouts:

- **A dataset of its own** (chosen): `data` stays the cores, and each
  part gets an `appendix` of its blocks' appendices and an
  `appendix_crc32c`, one checksum per block. Exactly the owned points;
  about 200 lines, since the appendix needed a stream of its own, its
  pieces cut by per-block lengths that both ends derive from the leaves.
- **Closed blocks**: such a set stored as `(N+1)^D` per block, the
  planes a block does not own padded. The per-block streaming and
  checksums would have served unchanged, about 60 lines, and a Python
  reader would get a regular array. Against it: the padding on most block
  faces, which a reader must skip and a renderer would show as seams, and
  the storage, `((N+1)/N)^D − 1` for every block of the set — 42 %, 20 %
  and 9.7 % in 3D at `N = 8`, 16 and 32 (27 %, 13 % and 6.3 % in 2D) —
  against about 3.6 % for the appendix itself on TreeMultiPatch's
  seven-patch ball at `N = 32`. Closed blocks with real values on every
  plane, which visualization wants for any vertex-centered set, need a
  ghost fill with the application's hook, and are the visualization
  sidecar's (M9b) to write.

TreeAMR 0.3 (its M22, closed blocks) made the question moot: every block
owns both face planes of a vertex-like dimension, so the state vector is
the closed blocks with real values on every plane, and the appendix is
gone from TreeAMR and from here. Ported in TreeAMR's M22 step 10
(2026-11-26): a set with a vertex-like dimension stores its closed
blocks under the feature `closed_blocks`, the `appendix` datasets and
the part table's `appendix_crc32c` are no longer written, and a file of
the half-open layout with a vertex-like set (M20's appendix included) is
refused, as the review of M22's step 10 plan decided pending Erik's
answer on what such a file becomes. The `walls` attribute of AMR-8's
symmetric walls went with them: TreeAMR 0.3 has no `walls` keyword.

Erik decided the four questions of the port on 2026-11-26, each a reply
to the option put to him: the feature `closed_blocks` on every file
written from 0.3 ("yes"); a half-open file with a vertex-like set
refused with a pointed message ("refuse"), so no converter is built and
its cell and element sets load on their own; `interpolated_glue` files
of the half-open layout refused ("yes"); and TreeIOHDF5 0.2.0 released
right after TreeAMR 0.3.0 ("yes"). The refusal now says why the missing
planes cannot be recovered without a fill, and that the file's other
sets load.

## Checkpoints over MPI

Checkpoints without parallel I/O were decided on 2026-10-02 with Erik, as M7's step 6b, replacing the shared file: one writer and one opener per file, the removal of `TreeAMRHDF5MPIExt`, `open_parallel_file`, `librarycomm` and the hints, `io = :node` as the default, and the file names were decided then; the integer `io` clamp and the contiguous groups for non-contiguous nodes were decided while implementing it. The external links for tools were recommended to Erik and included.

M7 step 6b implemented the checkpoints without parallel I/O on 2026-10-02 and amended its design. After the first Symmetry run, job 568077, the gathering changed: there each member's blocks were one message, received and then written with nothing in flight, and one I/O process for eight ranks on a node saved at 0.80 GB/s, against 1.47 for step 6's shared file. The pipelined form (checksums first, pieces of at most 64 MiB, the next piece in flight) measured again made no difference that the noise lets one see; it is kept for the memory it bounds, and the likelier reason is under step 6b's record.

**What the feasibility check found** (2026-10-01, in a scratch
environment on the development machine: Apple M3 Pro, HDF5.jl 0.17.4,
HDF5_jll 2.2.2+0, which is libhdf5 2.2.0, and MPI.jl 0.20.27).

- *Parallel HDF5 needs nothing chosen.* Every one of HDF5_jll 2.2.2's
  60 artifacts is an MPI build, tagged by MPI ABI: `mpich`, `mpiabi`,
  `openmpi` and `mpitrampoline`, all four on `x86_64-linux-gnu` and on
  `aarch64-apple-darwin`, and `microsoftmpi` on Windows. MPIPreferences
  selects the one matching the MPI binary. So `HDF5.has_parallel()` is
  `true` out of the box, and has been all along under M9a, which loads
  the same MPI build and never opens a file in parallel.
- *Both binaries work.* On Julia 1.11.9 with the default binary,
  MPICH_jll 5.0.2, the `mpich` artifact loads. On Julia 1.13.1 it is
  MPIABI_jll with the `mpiabi` artifact, because a `LocalPreferences.toml`
  in the global v1.13 environment selects it on this machine. That
  preference stacks into every project, and subprocesses must see the
  same one as the `mpiexec` that launches them; launching them with
  `MPI.mpiexec()` from a parent with the same load path ensures that.
- *What was run.* Under `mpiexec -n 2` and `-n 3`,
  `h5open(path, "w", comm, info)` created a file with an attribute and
  a dataset written by column, on both Julia versions. On 1.13, a
  contiguous dataset and a chunked one with `Deflate(1)` were written
  collectively by last-axis hyperslab, one chunk per column, with one
  rank's slab empty, and read back correctly, serially and in
  parallel.
- *What was not.* Linux CI was not run. Its artifact exists for the
  default binary, and step 3, which adds MPI to the test environment,
  will show it there. `MPI.has_cuda()` exists in MPI.jl 0.20.27 and
  returns `false` for MPICH_jll here.

### Parallel checkpoints

**Parallel checkpoints** (parallel HDF5 in M7, decided 2026-10-01 with
Erik; *superseded 2026-10-02*, decided with Erik, by "Checkpoints
without parallel I/O" below, after the four-node account at the end of
this item. What follows is kept as the record of the design that was
built in step 6 and measured, and as the reason for its replacement.)
One shared file, with the version-1 layout unchanged:
`format_version` stays 1, and a file restarts on any rank count, serial
included, which is what "No coordinates, and no partition" was for.

- *Where the code goes.* The MPI-specific calls —
  `h5open(path, mode, comm, info)`, the `mpio` file access, the
  collective transfer property — come from HDF5.jl's own MPI
  extension, which loads only with MPI. So they go into a second
  extension, `TreeAMRHDF5MPIExt`, triggered by HDF5 and MPI together.
  `TreeAMRHDF5Ext` gains hooks, dispatched on the forest's communicator
  type, for opening the file, for creating objects and for the slab
  each rank reads and writes, with today's code as the serial methods.
- *Collective metadata.* Every rank creates every group, dataset and
  attribute with the same arguments, which the layout keeps to a fixed
  dozen or so at any rank count (see "Parallel I/O and M7" under
  [Checkpoint and restart](https://github.com/eschnett/TreeAMR.jl/blob/main/CODE.md#checkpoint-and-restart)). Attribute values
  must agree, so the provenance is formed on rank 0 and broadcast,
  since `created`, `hostname` and `nthreads` differ between ranks. It
  gains `nranks` (decided 2026-10-01 with Erik), an additive field
  whose obvious default for an older file is 1, so the format does not
  change.
- *Raw data by hyperslab.* Each rank writes and reads the last-axis
  hyperslab of its own blocks, `blockrange`, in every dataset: the leaf
  columns `root`, `level` and `coords`, and each field set's `data`.
  The transfers are collective, as a filtered dataset requires. With
  filters a chunk is one block and variable, so every chunk has exactly
  one writer. A rank with no blocks takes part with an empty slab.
- *Durability.* The write still goes to `path * ".partial"`. Under
  `sync = true` the flush has to reach every rank's writes, not only
  rank 0's: on a parallel file system each client caches its own, and
  an `fsync` on rank 0 flushes none of the others'. So the ranks make a
  collective `H5Fflush`, which the MPI-IO driver turns into
  `MPI_File_sync` on every rank (confirmed in step 6 against libhdf5
  2.2.0's source, below), and then close the file collectively. Rank 0 then
  flushes the file itself as today (`F_FULLFSYNC` on macOS, where a
  plain `fsync` does not reach the drive), renames it and flushes the
  directory. A barrier follows, so that no rank returns before the
  rename.
- *Errors.* Everything that can be refused — the field sets, the
  forest, the path, the plain data — is checked before the first
  collective HDF5 call, and the verdict is agreed by `allgather`, so a
  refusal is raised on every rank with the same reason. An error inside
  a collective HDF5 call on one rank cannot be recovered portably,
  since the others are waiting in it. It is fatal to the job, as in any
  MPI code, and documented as such.
- *Plain data and the do-block are collective.* `write_plain` and the
  `f(app)` callback run on every rank with the same data, because an
  attribute written collectively has one value. `write_plain` checks
  this by gathering a digest of the encoded bytes, and refuses data
  that differ between ranks; that is step 6's refusal test.
- *Loading.* Every rank reads all of the leaf columns, since the forest
  is replicated, builds the forest with `comm` through the validated
  `leaves` path, and reads its own slab of each field set into its
  state vector.

*(Step 6, where this was implemented; what it settled, and where it
amends the bullets above:)*

- *Where the code goes* (amended). `TreeAMRHDF5MPIExt` holds one call,
  `open_parallel_file(::MPI.Comm, path, mode)`, which is HDF5.jl's
  `h5open(path, mode, comm, info)`. The collective transfer property is
  HDF5.jl's own `dxpl_mpio = :collective`, which needs no MPI, and
  everything else is in `TreeAMRHDF5Ext` beside the serial code. The
  hooks dispatch not on the communicator type, which the HDF5 extension
  cannot name (it is `TreeAMRMPIExt`'s, and the load order of two
  extensions is not defined), but on an `Access` chosen by `commsize`:
  `Alone` for one rank, whose methods are M9a's calls unchanged, and
  `Ranked` otherwise. The extension reaches MPI through two stubs in
  `src/`: `librarycomm(comm)`, whose method in `TreeAMRMPIExt` returns
  the duplicate, and `open_parallel_file`, whose fallback refuses with
  the reason. A forest over a one-rank MPI communicator takes the
  serial path, and its file is a serial file with `nranks = 1`.
- *Who writes what.* Every rank creates every group, dataset and
  attribute with the same arguments, and writes every attribute. A
  dataset over the blocks — `root`, `level`, `coords` and each `data` —
  is written by last-axis hyperslab in one collective transfer, an
  empty rank with an empty selection (`H5Sselect_none`, which HDF5.jl
  does not wrap). Every other dataset — the extents, the provenance,
  the plain data — is written by rank 0 alone with an independent
  transfer, and read by every rank. That is legal because parallel
  HDF5 allocates an unfiltered dataset's storage when it creates it
  (`H5D__create` in `H5Dint.c`), and it keeps a value from being written
  `P` times over to the same bytes.
- *No variable-length data in a parallel file* (found in step 6).
  libhdf5 refuses to write variable-length data through the MPI-IO
  driver (`H5D__write`: "Parallel IO does not support writing VL or
  region reference datatypes yet"), from any number of ranks, and
  HDF5.jl stores an array of strings as variable-length. Attributes are
  not affected (the `features`, `centering` and `parity` arrays wrote
  and read back), nor are scalar strings, which HDF5.jl stores at a
  fixed length. So in a parallel file a plain-data array of strings is
  fixed-length UTF-8, NUL-padded to its longest string; `read` returns
  the same `Array{String}`, so the item reads back the same, with the
  same `type` and `eltype`, and the format version is unchanged. A
  string in such an array that holds a NUL is refused before anything
  is written, since the padding would lose it. The M9a reader (0.1.4)
  reads a parallel file, fixed-length strings and filtered data
  included (checked).
- *Provenance* is rank 0's, gathered to every rank by an `allgatherv` to
  which the other ranks contribute nothing, so no broadcast verb was
  added. `nranks` follows `nthreads`; a serial file carries `nranks = 1`
  (decided here: the field is then in every file M7 writes, and a file
  without it is from before M7, which `read_provenance` reads as 1).

- *Durability, confirmed.* In libhdf5 2.2.0, `H5Fflush` reaches
  `H5F__flush` (`H5VLnative_file.c`), which calls `H5F__flush_phase2`
  with `closing = false` and so `H5FD_flush` and the driver's
  `H5FD__mpio_flush`, which calls `MPI_File_sync` unless the file is
  closing (`H5FDmpio.c`). So a flush as the file closes does not sync,
  and the explicit collective flush before the close is needed. In
  MPICH's ROMIO, `MPI_File_sync` is `ADIOI_GEN_Flush`, an `fsync` on
  each rank that wrote through its own descriptor, which under
  collective buffering are the aggregators that did the writing. Then
  rank 0 does what a serial save does — `F_FULLFSYNC` on macOS, where
  the ranks' `fsync` stops short of the drive, then the rename, then the
  directory — and an `allgather` of whether it succeeded is the barrier,
  so every rank returns once the checkpoint is in place, or throws.
  Whether BeeGFS honours each client's `fsync` is the file system's,
  and is not something a test here can see.
- *Collective metadata reads are not enabled.* Each rank reads the
  file's metadata independently, which is always correct, and keeps a
  do-block that reads on rank 0 alone legal. At thousands of ranks the
  independent reads of one small object header may become the cost
  (`H5Pset_all_coll_metadata_ops` is the remedy); the Symmetry
  measurement is where that would show. *(At up to 8 ranks on one node,
  and at 32 on four nodes, step 6, it did not.)*
- *Errors inside a collective call* remain fatal, as above. A
  `write_plain` refused in the do-block is agreed, so every rank leaves
  the block together and closes the file collectively, and the partial
  file is removed (tested).

*(Step 6 on four nodes of Symmetry, 2026-10-02: what amends the bullets
above, and withdraws the step's earlier reading that its one-node
measurement stood for the design. The account, with the jobs, is in the step's record under
[Milestones](https://github.com/eschnett/TreeAMR.jl/blob/main/HISTORY.md#milestones).)* **The shared file is to be replaced**
(decided 2026-10-02 with Erik, after what follows): writing one file
from several nodes is judged not reliable enough, and the parallel
checkpoint becomes one without parallel I/O — a subset of the ranks are
I/O processes, each writes a file of its own, an index file ties them
together, and on reading each file is opened by one process. The
checksums and the reproducers below carry over to it; the hints and the
shared-file layout need not.

- *No read-modify-write* (amends "Raw data by hyperslab", which took a
  rank writing only its own bytes to be enough). A checkpoint saved by
  32 ranks on four nodes came back with one rank's slab of the leaf
  coordinates zeroed. ROMIO, the MPI-IO of MPICH and MPICH_jll, knows
  no BeeGFS and drives it with its generic POSIX driver ("UFS"), which
  turns some writes into a read-modify-write of a wider range: data
  sieving, for an independent write with a noncontiguous file view,
  under an `fcntl` write lock over the extent; and collective
  buffering, which writes each aggregator's whole file domain after
  reading it if anything in it is not being written, under no lock
  outside atomic mode (read in MPICH 5.0's `ad_write_str.c` and
  `ad_write_coll.c`). On a POSIX file system that is safe, since a
  write that has returned is visible to every reader and a lock
  excludes every other locker. Symmetry's BeeGFS clients break both:
  they hold a node's writes until a flush (`tuneFileCacheType =
  buffered`), and their `fcntl` locks are local to the node
  (`tuneUseGlobalFileLocks = false`, in `/etc/beegfs/beegfs-client.conf`
  and the client's `/proc` view). The first is shown directly: a rank's
  completed `write`, read after a barrier by a rank on another node,
  was not there in 5 of 300 trials, and never between ranks of one
  node (28 of the 32 pairs tried). The second is read from the
  configuration and was not tested. HDF5 had placed the first chunks of the filtered data before the leaf
  columns, so rank 0's write of its chunks spanned the columns; data
  sieving read them while another node still held a rank's
  coordinates, and wrote the zeros back. The explanation is the one
  consistent with all of the evidence in the step's record — under data
  sieving the loss is always whole slabs of ranks on nodes other than
  rank 0's, the rank whose write spans them, and under collective
  buffering whole file domains of aggregators; it vanishes with both off,
  it appears below HDF5 with nothing but MPI-IO calls, and the file
  system's configuration and visibility are as described — but no
  trace of an individual write's journey was taken. The destroyed write
  itself took no lock, so global locks alone would not have saved it.
- *The hints* (the remedy for ROMIO). Every parallel file is opened
  with `romio_ds_write = disable` and `romio_cb_write = disable`, so
  each rank writes exactly its own bytes. On the reproducer (four nodes,
  32 ranks, filtered saves through `save_checkpoint`) damaged saves went
  from 12 in 200 (6 %) to 0 in 1000, where the old rate predicts about
  60; and at two nodes, in the throughput benchmark, saves without the
  hints were refused by the checksums in both of two rounds and saves
  with them never. The cost is in filtered saves of data that compress
  well, where each chunk becomes a write of its own: blast with zstd(1)
  at 16 ranks saved at 1.40 GB/s with the hints against 1.88 without,
  while unfiltered saves and pulse did not change (the step's record).
  **Not covered: Open MPI.** Its own MPI-IO, OMPIO, the default of the
  HPC-X that step 7 measured between nodes, ignores the
  `romio_` keys; whether OMPIO reads or writes back anything it was
  not given was not established, since HDF5_jll's Open MPI build loads
  its own Open MPI rather than HPC-X's and the run was stopped by the
  change of plan above. Enabling `tuneUseGlobalFileLocks` on the BeeGFS
  clients, which only the administrators can do, would restore ROMIO's
  locking between data-sieving ranks, but not, by the reading above,
  the visibility of unlocked writes that the observed loss needed.

- *NFS, for comparison.* ROMIO on the NFS `/home` of the same nodes —
  whose NFS driver locks around its writes, though which driver ran was
  not checked — lost nothing with data sieving (0 damaged in 1000) or with collective
  buffering forced on (0 in 200). Plain `pwrite`s of adjacent ranges
  from several nodes, no MPI-IO involved, lost whole pages there in 98
  of 200 trials — NFS's page cache, and the reason ROMIO locks — while
  on BeeGFS the same `pwrite`s were exact in 200 of 200. Neither file
  system is coherent between nodes; they fail differently, and a
  shared file is safe only when the MPI-IO layer knows how each fails.

## CI

On 2026-11-05 Erik moved all eight Tree* repositories to two CI tiers at
once; TreeAMR's `HISTORY.md` ("Development environment and CI") has the
measurements. A pull request runs the Linux cells only, uninstrumented;
a push to `main`, a weekly schedule and manual dispatch add the macOS
cells and coverage; Markdown and `docs/` changes and tags run nothing.
Here the four cells had taken 9–14 min, so the gain is mostly the
skipped runs (14 of the last 15 commits on `main` touched only Markdown
or `docs/`) and the macOS slots, which the account shares across the
repositories. Coverage moved from both one-thread cells to the macOS
one alone, because Linux runners miscompile under coverage and bounds
checks together (TreeGeneralizedHarmonic's CI.yml has the probes).

On 2026-12-04, at Erik's request, the suite moved to the tiers and runs
of TreeAMR's `TESTING.md`, taking its layout, tiers and lock from
TreeAMR's shared test code (in TreeAMR from 0.3.4). Before, one process
ran every file, the MPI test's jobs starting beside it where the machine
had 8 threads and 24 GB: about 3 min on the laptop, and 11 min 44 s of
tests in the one-thread Linux cell of the last pull request on GitHub
(eschnett/TreeIOHDF5.jl#20), over the quick run's budget of ten minutes.
What changed:

- **`checkpoint_tests.jl` became three files.** On the laptop's budget of
  three cores it ran alone in one process for 151 s, and the MPI test,
  which a budget of three cannot run beside the other files, after it
  for 171 s: 332 s against the local run's 300. Split into the round
  trip and the refusals (`checkpoint_tests.jl`), the restarts
  (`restart_tests.jl`) and the forests beyond a brick
  (`geometry_tests.jl`), with what they share in `helpers/checkpoint.jl`,
  the three took 93, 59 and 96 s side by side, and the run 294 s. Each
  testset moved whole; the "unified state" testset went with the
  restarts, whose quadrant driver it uses, and the brick's file with the
  patches, whose `refine_first!` it uses.
- **The MPI jobs are sized by the core budget**, not the machine
  (`concurrent_launches`), and no longer start at the start of the
  suite: the MPI test runs in a process of its own, so starting them
  earlier saves nothing. `mpi_tests.jl` imports HDF5 through the helper,
  where it had relied on `checkpoint_tests.jl` running first.
- **CI** runs the quick tier on a pull request and on `main`, in two
  jobs, the plain files and the MPI test, and the gate tier on a daily
  schedule (when `main` changed, and every Monday) on Linux at one and
  four threads, macOS and a coverage cell on Linux without forced bounds
  checks. Precompiled code is built for a fixed CPU and the cache keyed
  by it, as in TreeAMR.
- **The gate**, `jobs/gate.toml` and `jobs/gate-gpu.toml`, submitted and
  collected by `ci/gate.sh`, which runs TreeAMR's script on this
  repository.

TreeAMR 0.3.7 (2026-12-09) fixed the shared runner's last line: every
process of a suite had ended with its own `TreeIOHDF5 tests, …` line,
so a run killed at its time limit before the suite's own line was
read as passed (eschnett/TreeAMR.jl#68). The processes now print their
group's label instead. 0.2.7 is the compat-only release that appends
`=0.3.7`. The gate tier ran against TreeAMR's release commit d6277cc
from a scratch copy whose `[sources]` named that checkout, on one of
Trillium's nodes (job 3064127): bounds-checked 113 s, on threads 100 s,
the MPI test 75 s, with one `TreeIOHDF5 tests, ` line in each log and
the groups under their labels.

TreeAMR 0.3.8 (2026-12-10) makes a schedule's build on a forest of
patches several times faster and builds the same schedule
(eschnett/TreeAMR.jl#76). The companion interface is unchanged, so
nothing changes here; 0.2.8 is the compat-only release that appends
`=0.3.8`. Its gate ran on the release's own commit with TreeAMR 0.3.8
resolved from General; the pull request has the jobs and their times.

TreeAMR 0.3.10 (2026-12-11) gives a group's and a pair's members their
own boundary hooks in `regrid!` (eschnett/TreeAMR.jl#81, TreeGRRMHD's
AMR-22). The companion interface is unchanged, so nothing changes here;
0.2.10 is the compat-only release that appends `=0.3.10`. Its gate ran
on the release's own commit with TreeAMR 0.3.10 resolved from General;
the pull request has the jobs and their times.

TreeAMR 0.3.11 (2026-12-12) compiles point location and the chain rule
through an atlas on a device for a forest of patches without folds, the
full thirteen-patch ball (eschnett/TreeAMR.jl#83). The companion
interface is unchanged, so nothing changes here; 0.2.11 is the
compat-only release that appends `=0.3.11`. Its gate ran on the
release's own commit with TreeAMR 0.3.11 resolved from General; the pull
request has the jobs and their times.

TreeAMR 0.3.12 (2026-12-14) takes a group or a pair as an element of
`adapt_to_initial_data!`'s several-set form (eschnett/TreeAMR.jl#89,
TreeGRRMHD's AMR-23), and adds `kept_blocks`, which blocks a regrid
keeps at their level beside a glue (eschnett/TreeAMR.jl#90). The
companion interface is unchanged, so nothing changes here; 0.2.12 is the
compat-only release that appends `=0.3.12`. Its gate ran on the
release's own commit with TreeAMR 0.3.12 resolved from General; the pull
request has the jobs and their times.

TreeAMR 0.4.0 (eschnett/TreeAMR.jl#92, TreeAMR's M18) moves to
KernelAbstractions 0.10, whose CPU backend is PoCL: every function a
kernel calls is device code on the CPU too. The companion interface and
`src/` are unchanged; the tests were not. A first gate against TreeAMR's
branch, before any change here (2026-12-15, on Symmetry), failed four
testsets of `geometry_tests.jl`. Two were the copy of `ghost_oracles.jl`
and a closure in `rotating_checkpoint_sets` capturing `other` as a
`Symbol`, which no kernel takes ("passing non-bitstype argument");
TreeAMR's 0.4.0 copies of `ghost_oracles.jl` and `ball.jl` capture
`Val(other)` and allocate nothing, and the closure here does the same.
The other two were the `Float32x2` cases of the rotating and half-turn
checkpoints: a kernel compiles `outofplane_factor` for every `other`, its
periodic branch included, where `π * t` forms `π` in `Float32x2` through
`BigFloat` (`mpfr_const_pi`). That branch now converts the host's
`Float64(π)`, the same `Float64` value; TreeAMR's tests pass no
`Float32x2` there, and its copy took the line later, in
eschnett/TreeAMR.jl#94 (2026-12-16), which made the copy here verbatim
again. The suite's
own failure in that log, a process that did not succeed, was the process
that ran `geometry_tests.jl`. 0.2.13 appends `=0.4.0` and requires
KernelAbstractions 0.10. Until 0.4.0 was registered (2026-12-15),
`[sources]` in `Project.toml` and `test/Project.toml` named TreeAMR's
branch, since `Pkg.test` resolves the package's own environment first,
and the gate passed against it; its gate ran again on the release's own
commit with TreeAMR 0.4.0 resolved from General. The pull request has the
jobs and their times.

TreeAMR 0.4.1 (2026-12-17, eschnett/TreeAMR.jl#95) caps a CPU launch by
owner at 64 work-items a workgroup, which stops the PoCL crash
TreeGRRMHD met in its stage solve. The companion interface is unchanged,
so nothing changes here; 0.2.14 is the compat-only release that appends
`=0.4.1`. Before TreeAMR's merge its gate passed against TreeAMR's
branch (2026-12-16, Symmetry: threads 216 s, MPI 311 s, bounds-checked
203 s); its gate ran again on the release's own commit with TreeAMR
0.4.1 resolved from General. The pull request has the jobs and their
times.

## Cluster jobs

On 2026-11-17 Erik asked for the Symmetry job scripts to become specs of
SimLaunch (`~/src/jl/SimLaunch`), following its `CONVERTING.md`: the
setup stage (a scratch environment that developed this checkout and
TreeAMR beside it, `MPIPreferences`, precompilation) became `simlaunch
prepare`, the `#SBATCH` lines the site profile's, the loops over ranks,
nodes, meshes and `io` the runs of a spec in Julia, the output files
each run's own job directory, and the summaries `[after]` commands
(`bench/stress_summary.sh` for the stress jobs). The ROMIO hint sets,
which the scripts wrote into the file directory, are files in
`bench/romio_hints/`. What did not carry over, each said in its spec's
header:

- **The filter packages.** `checkpoint-mpi.jl` measures the built-in
  settings only: SimLaunch's environments are the project, its test
  dependencies and the device or MPI packages, with no kind for H5Zzstd,
  H5Zlz4 and H5Zbitshuffle. A second project that needs further packages
  in a job is the reason to ask SimLaunch for a key.
- **Binding of fewer than eight ranks a node.** The script bound each
  rank to a block of 64 / ranks cores; SimLaunch binds a rank to one NUMA
  domain or leaves it unbound, so only the runs with eight ranks a node
  are bound, each to its domain.
- **Variables that name a file of the project, and launcher options.**
  `ROMIO_HINTS`, and in the HPC-X job `--mca io romio321` as the variable
  `OMPI_MCA_io`, are set by `env` in each run's `prefix`, text passed
  through as written.
- **Choices made at submission.** The cases of the stress jobs, the node
  count, `TREEAMR_MPI=system` and `STRESS_BASEDIR` are edits of the spec
  (or another recipe of the site's profile), not arguments.

On 2026-11-18 SimLaunch (its commit 6aff4b7) closed two of these, and
Erik asked for the specs to follow: `placement = "numa"` gives a rank
the D/R domains from i·D/R on, so every run of `checkpoint-mpi.jl` is
bound, its rank to the cores the script's `--cpu-bind=cores` gave it;
and a run's `vars` reach every rank under either launcher, so the
HPC-X job sets `OMPI_MCA_io` there. The same release writes `prefix`
and `vars` as they are, without expanding `$PROJECT`, so a run names
its ROMIO hint set by `STRESS_HINTS` and `bench/checkpoint_stress.jl`
points `ROMIO_HINTS` at the file before MPI starts.

The filter packages came back the same day, without a key: SimLaunch
(at 55fc0a2) keeps its environment kinds, and the benchmarks got a
project of their own, `bench/Project.toml`, which takes this checkout by
the path `..` and adds MPI, HDF5, TreeAMR and H5Zzstd, H5Zlz4 and
H5Zbitshuffle. The study is a snapshot of `bench/`: SimLaunch follows
the path source up, copies the whole checkout and makes `bench/` the
study's project, so the specs' commands lost their `bench/` and need no
`env = "test"`; the package's and the test environment's Project.toml
are unchanged, and so is CI. (The first reading, that without an
environment kind for it such a project would be ignored, was wrong: the
snapshot of a subdirectory is the way.) `checkpoint-mpi.jl` measures every filter
setting again, as the script did, and asks for 6 hours. Checked on the
laptop only (study `treeio-bench`): `snapshot`, `prepare` and the smoke
spec, whose two runs measured all seven settings.

Later that day SimLaunch (at d020f5e) moved Symmetry's profile out of
the package into the user's own, `~/.config/simlaunch/sites/symmetry.toml`,
unchanged, and added `domains_per_rank`, which binds a rank to a fixed
number of domains whatever the number of ranks. The specs keep a rank's
share: `checkpoint-mpi.jl` gives a rank the cores of a node divided by
its ranks, which one domain a rank could not hold, and the stress jobs
are not placed. The three generated scripts came out byte for byte as at
55fc0a2, so job 605468, then two hours into its run, went on.

The scripts stay until a run of each spec has been compared with theirs
(`PLAN.md`, "Cluster jobs through SimLaunch").
`bench/symmetry_checkpoint_mpi.sh` was deleted on 2026-11-18, after the
comparison with job 602671 and the spec's jobs 602743 and 605468.

The stress jobs' comparison the same day (`PLAN.md`, step 3) changed
two things. The HPC-X spec takes the profile's `mpiabi` recipe, HPC-X
behind mpi_abi_wrapper, instead of `hpcx`, HPC-X's `libmpi` loaded
directly: under the latter, HDF5_jll takes its Open MPI build, whose
OpenMPI_jll does not load beside HPC-X's PMIx, and `checkpoint_stress.jl`
loaded TreeIOHDF5 in every mode, so neither the spec nor the script could
run (the script since the package left TreeAMR, where HDF5 was an
extension that the modes below it never loaded). `checkpoint_stress.jl`
now loads TreeIOHDF5 with HDF5, only in the modes that save through it,
and removes its last save itself, since the `[after]` command that was to
do it runs when the job directory is already read-only.

Behind the wrapper, the ROMIO cases crashed with a smashed stack; without
it they ran, and showed that HPC-X's ROMIO loses data under data sieving
as MPICH's did (16 of 200 saves), and nothing with it off, which "The
hints" above left open for Open MPI; OMPIO lost nothing. The part files
that replaced the shared file need neither, since no file has two
writers. The crash was traced to
the wrapper: HPC-X's ROMIO plugin calls public `MPI_*` functions, and
behind the wrapper they bind to its ABI library, whose 32-byte status
overruns the wrapper's 24-byte Open MPI one (`PLAN.md`, step 3).
mpi_abi_wrapper 1.2.1, released and installed the same day, binds them to
Open MPI again; behind it the spec ran all seven cases, ROMIO included
(job 605722). The loss under data sieving did not recur there, nor in
600 saves each with and without the wrapper on the same nodes (job
605739): it comes and goes, as it did under MPICH. With that the two
stress scripts and `bench/simwatch.sh` were deleted the same day, the
last of the hand-written Symmetry scripts.

On 2026-11-19 SimLaunch (at db87490) named kinds of node in the site
profiles, spread an `mpiexec` run's ranks evenly over its nodes, and
stopped passing the caller's `JULIA_CPU_TARGET` to jobs. The specs
needed no change. They run on Symmetry's default kind, `amd`, in `amdq`
and without cn112, as before. Every run of the HPC-X job has eight
ranks on each of the four nodes, which the explicit `--host` list now
gives `mpiexec` but which it already got from Slurm. A job sets
`znver2`, the target its caches were compiled for, as before. Against
the scripts that jobs 605468, 605553 and 605722 ran, the generated
scripts differ only in those lines, in code for chains of jobs, which
these specs do not use, and in the `[after]` command that no longer
deletes the last saves.
