# TreeIOHDF5.jl — Plan

**The design document cited below.** The releases before 0.2.15 cite
this package's `CODE.md` as it was; its sections are TreeAMR's `CODE.md`
now, under "Checkpoint and restart" and "Checkpoints over MPI".

**Contents**

- [Release 0.1.0](#release-010)
- [Release 0.1.1](#release-011)
- [Release 0.1.2](#release-012)
- [Release 0.1.3](#release-013)
- [Release 0.1.4](#release-014)
- [Release 0.1.5](#release-015)
- [Release 0.1.6](#release-016)
- [Release 0.1.7](#release-017)
- [Release 0.1.8](#release-018)
- [Cluster jobs through SimLaunch](#cluster-jobs-through-simlaunch)
- [Release 0.1.10](#release-0110)
- [Release 0.1.11](#release-0111)
- [Release for TreeAMR 0.3](#release-for-treeamr-03)
- [Release for TreeAMR 0.3.1](#release-for-treeamr-031)
- [Release for TreeAMR 0.3.3](#release-for-treeamr-033)
- [Release for TreeAMR 0.3.4](#release-for-treeamr-034)
- [Release for TreeAMR 0.3.5](#release-for-treeamr-035)
- [Release for TreeAMR 0.3.6](#release-for-treeamr-036)
- [Release 0.2.6](#release-026)
- [Release for TreeAMR 0.3.7](#release-for-treeamr-037)
- [Release for TreeAMR 0.3.8](#release-for-treeamr-038)
- [Release for TreeAMR 0.3.9](#release-for-treeamr-039)
- [Release for TreeAMR 0.3.10](#release-for-treeamr-0310)
- [Release for TreeAMR 0.3.11](#release-for-treeamr-0311)
- [Release for TreeAMR 0.3.12](#release-for-treeamr-0312)
- [Release for TreeAMR 0.4.0](#release-for-treeamr-040)
- [Release for TreeAMR 0.4.1](#release-for-treeamr-041)
- [Release 0.2.15, the last](#release-0215-the-last)

## Release 0.1.0

1. **Register.** TreeAMR 0.2.1 is registered, and the repository
   exists with its Codecov token; what is left is its `DOCUMENTER_KEY`,
   then tag and register 0.1.0 with `[compat] TreeAMR = "=0.2.1"` (alone:
   the outflow faces use names 0.2.1 added). *Done when* CI is
   green on GitHub and the package resolves from General.
2. **The downstreams.** Neither is changed yet; each needs, on a branch
   of its own, and then a release:
   - **TreeHydro**: its `src/` calls the functions, so TreeIOHDF5 goes
     in `[deps]` and `using TreeIOHDF5` beside `using TreeAMR` in
     `src/TreeHydro.jl`; then `checkpointing_available()`
     (`src/checkpoint.jl:55`) is always true and the "run `using HDF5`"
     refusal (`src/checkpoint.jl:536–544`) and its test
     (`test/checkpoint_tests.jl:42–60`) go; TreeIOHDF5 in
     `test/Project.toml` and `using TreeIOHDF5` in
     `test/checkpoint_tests.jl` and `test/restart_workload.jl`, which call
     the functions from `Main`; `showcase/` the same; `[compat] TreeAMR =
     "0.2"`. Checked on 2026-10-08 in a scratch copy with exactly these
     edits, developing both checkouts: 12444 tests pass in 6m29 (12447
     before, less the refusal's three).
   - **TreeGeneralizedHarmonic**: TreeIOHDF5 in `[deps]` beside or in
     place of its hard HDF5 dependency (`src/TreeGeneralizedHarmonic.jl:52–55`),
     `using TreeIOHDF5` where `src/checkpoint.jl` calls the functions;
     `test/prerequisite_tests.jl:224` takes `save_checkpoint` and
     `load_checkpoint` from TreeIOHDF5, and `:287` checks that TreeIOHDF5
     is loaded instead of `TreeAMRHDF5Ext`; its tests that call the
     functions from `Main` need `using TreeIOHDF5`, as TreeHydro's do;
     `[compat] TreeAMR = "0.2"`. Not checked: its suite takes about 19
     minutes, and its prerequisite test fails by design until edited.
   - **TreeWave**: only `[compat] TreeAMR = "0.1.0, 0.2"`. Checked on
     2026-10-08 in a scratch copy developing TreeAMR's checkout: 310
     tests pass.

   *Done when* each downstream's suite passes against the registered
   releases.

## Release 0.1.1

Done: symmetric walls, for TreeAMR 0.2.2 (`CODE.md`, "Checkpoint and
restart"); 850 tests pass against the registered TreeAMR 0.2.2.

## Release 0.1.2

Done: the Julia floor of 1.13, for TreeAMR 0.2.2 and 0.2.3 (`HISTORY.md`,
"The Julia floor"); 850 tests pass against the registered TreeAMR 0.2.3.

## Release 0.1.3

Done: compat only, for TreeAMR 0.2.4, the cheaper ghost fill on nested
meshes, which leaves the companion interface unchanged; 850 tests pass
against the registered TreeAMR 0.2.4.

## Release 0.1.4

Done: the half-turn seam, for TreeAMR 0.2.5 (TreeAMR's M14; `CODE.md`,
"Rotating forests"): the forest's `halfturn` pair under a feature of its
own and each field set's `halfturn` map; tagged and registered with
`=0.2.5` in its `[compat]`.

## Release 0.1.5

Done: compat only, for TreeAMR 0.2.6, the folds over points
(`mesh_fold`, `block_fold`), which leave the companion interface
unchanged; 889 tests pass against the registered TreeAMR 0.2.6.

## Release 0.1.6

Done: element sets, for TreeAMR 0.2.7 (TreeAMR's M16; `CODE.md`,
"Element sets" under "Checkpoint and restart"), under the feature
`elements`; 974 tests pass against the registered TreeAMR 0.2.7.

## Release 0.1.7

Done: forests of patches, for TreeAMR 0.2.8 (TreeAMR's M17; `CODE.md`,
"Forests of patches" under "Checkpoint and restart"), under the feature
`patches`; 1088 tests pass against the registered TreeAMR 0.2.8.

## Release 0.1.8

Compat only, for TreeAMR 0.2.9, the interpolation on element sets and
patches (TreeAMR's M19, steps 1–7), which leaves the companion interface
unchanged: `[compat] TreeAMR = "=0.2.8, =0.2.9"`. 1088 tests pass against
the registered TreeAMR 0.2.9.

1. Tag and register 0.1.8. *Done when* CI is green on GitHub and the
   package resolves from General.

## Cluster jobs through SimLaunch

The Symmetry scripts became SimLaunch specs in `jobs/` on 2026-11-17
(`HISTORY.md`, "Cluster jobs"); the scripts stay until a run of each
spec has been compared with theirs, as SimLaunch's `CONVERTING.md` asks.

1. **Run the smoke spec on Symmetry.** Done 2026-11-17: job 602669 in
   `amddebugq`, on cn102 (EPYC 7543), after the precompile job 602668;
   both runs finished, the serial one and two ranks of MPICH_jll under
   `srun` with HDF5_jll's MPICH artifact, with the same file sizes and
   ratios as on the laptop.
2. **Compare the throughput.** `jobs/checkpoint-mpi.jl` beside a run of
   `bench/symmetry_checkpoint_mpi.sh` with
   `TREEAMR_BENCH_FILTERS=none,shuffle+deflate(1)`, the settings the
   spec has. *Done when* the rates agree within the scatter of the runs
   (the ranks of fewer than eight a node are no longer bound to cores,
   so those may differ; say so if they do); then delete the script.

   Run 2026-11-17 in `amdq` on cn091–092: the spec as job 602670, the
   script as 602671 right after it, on the same nodes. Both ran out of
   their hour at the same point, the 12³ mesh at one node and two ranks
   (`io = node`), since a run on one rank of that mesh takes 13 minutes;
   the spec now asks for 2½ hours. Of the 12 runs both finished (all ten
   of the 6³ mesh, the two on one rank of the 12³), the file sizes and
   ratios are the same, the compressed rates agree within 0.03 GB/s (5 %
   at 16 ranks), and the uncompressed rates differ by up to ±20 % in
   both directions, the scatter of BeeGFS without a trend: a blast-wave
   save with `io = all` at 5.87 against 7.09 GB/s on eight ranks, 6.42
   against 5.25 on sixteen. The unbound runs
   on 2 and 4 ranks a node fall on both sides too.

   The spec with 2½ hours, job 602743 on cn088 (EPYC 7532) and cn098
   (EPYC 7543), finished all 21 runs in 1:54. Its 6³ mesh repeats job
   602670 within the same scatter, and its 12³ runs that the script also
   reached (one rank, and the start of two) agree with the script's. The
   rest of the 12³ mesh has no counterpart, since the script never got
   that far in its hour: with `io = all` the uncompressed saves reach
   8–10 GB/s on 8 and 16 ranks, with `io = node` they stay near 1–1.5
   GB/s, one writer a node. The script was deleted on 2026-11-18.
3. **Compare the stress jobs.** `jobs/checkpoint-stress.jl` and
   `jobs/checkpoint-stress-hpcx.jl` against a run of their scripts with
   the same cases. *Done when* the summaries agree (no damage in the
   `treeamr` modes, the same pattern of damage below HDF5); then delete
   both scripts and `bench/simwatch.sh`, and the mentions of them in
   `CLAUDE.md` and `CODE.md`.

   Run 2026-11-18, four nodes each, the specs side by side and the
   scripts after them, from the copy of job 602671 (TreeAMR 0.2.10):
   - **MPICH_jll**: `checkpoint-stress.jl` as job 605553 (cn083–086),
     the script as 605556 (cn101–104), step 6b's three cases at 500
     iterations each. Both: 0 bad rows in every case, filtered with
     `io = node` (357 s against 307 s), filtered with `sync` and `io =
     all` (401 against 365), unfiltered (208 against 202).
   - **HPC-X**: `checkpoint-stress-hpcx.jl` as 605555, the script as
     605557, both on cn106–109, the spec's seven cases at 200 iterations.
     Neither could run as written: with HPC-X's `libmpi` loaded directly
     (abi "OpenMPI"), `using TreeIOHDF5` loads HDF5_jll's Open MPI build,
     whose OpenMPI_jll fails beside HPC-X's PMIx (undefined symbol
     `pmix_framework_names`; precompile job 605545, and on the login
     node). Both ran through the profile's `mpiabi` recipe instead,
     HPC-X behind mpi_abi_wrapper 1.2.0, under which HDF5_jll takes
     MPIABI_jll; the script's environment got the same preferences. Both
     agree: the four OMPIO cases (`sieve-ind`, `sieve-coll`,
     `mpiio-coll`, `posix`) 0 bad rows, and the three ROMIO cases
     (`OMPI_MCA_io = romio321`: `sieve-ind` with and without data
     sieving, `sieve-coll` with collective buffering off) abort on all 32
     ranks within seconds, "stack smashing detected" in
     `MPI_File_write_at_all`, in the wrapper's `w_MPI_File_write_at_all`.
     The script's summary counts those as 0 damaged, since it counts only
     `BAD` lines.

   The crash is the wrapper's, not HPC-X's. Without it (job 605602, the
   script with HPC-X's `libmpi` loaded directly, now that
   `checkpoint_stress.jl` loads TreeIOHDF5 only in the modes that save
   through it) the three ROMIO cases ran: `sieve-ind` with data sieving
   damaged 16 of 200 saves (ranks 9–30, none on rank 0's node, as under
   MPICH in step 6), with data sieving off 0, `sieve-coll` with
   collective buffering off 0, and OMPIO 0. A probe of the crashing call
   (`MPI_File_write_at_all` of the coords column, 32 ranks, job 605604)
   with a guard buffer as its status: HPC-X directly writes exactly the
   24 bytes of Open MPI's `MPI_Status` under ROMIO and OMPIO; through the
   wrapper, ROMIO smashes the stack on every rank and OMPIO is fine. The
   cause (job 605605, the linker's binding log): HPC-X's ROMIO plugin,
   `mca_io_romio321.so`, calls the public `MPI_*` functions (72 of them;
   the OMPIO plugin none), and through the wrapper its
   `MPI_Status_set_elements_x` and `MPI_Type_size_x` bind to
   `libmpi_abi.so`'s ABI functions instead of Open MPI's `libmpi.so`. The
   ABI's status is 32 bytes, so it overruns the 24-byte Open MPI status
   the wrapper's `w_MPI_File_write_at_all` keeps on its stack. A bug of
   mpi_abi_wrapper 1.2.0 (or of how its library is loaded), for its own
   repository.

   mpi_abi_wrapper 1.2.1 fixes it
   ([eschnett/mpi_abi_wrapper#19](https://github.com/eschnett/mpi_abi_wrapper/pull/19):
   the components the implementation loads later are bound to the
   implementation). Installed at the profile's path the same evening,
   all of it ran again on cn083–086: the spec as job 605722, the script as 605723
   right after it, the probe as 605724. No stack is smashed anywhere; the
   probe finds ROMIO writing the wrapper's 32-byte ABI status exactly, and
   HPC-X directly its 24 bytes, as before. The spec's seven cases: 0 bad
   rows each, the three ROMIO cases included. The script's: the same,
   except `mpiio-coll` under OMPIO, which aborted on all ranks with a UCX
   assertion (`proto_select.c:246`, `rkey->ep_cfg_index=3
   ep_cfg_index=2`) in UCC's allreduce under OMPIO's `vulcan` collective
   write, a failure of HPC-X's own and not of the status; the same case
   passed in 605555, 605557 and 605722. So the summaries agree, and the
   spec now measures ROMIO under HPC-X.

   `sieve-ind` with data sieving lost nothing in 200 saves in either run
   through the wrapper, where HPC-X directly had lost 16 in 200 (605602,
   on cn101–104). The wrapper is not why: job 605739 alternated the two on
   cn083–086, three rounds of 200 saves each, and neither lost a save,
   HPC-X directly included. The loss comes and goes with the nodes or the
   state of BeeGFS, as under MPICH in step 6, so a clean run does not show
   it gone.

   The `[after]` commands could not delete the last saves (37 MB left in
   the job directories), since a job directory is read-only once its job
   ends; `checkpoint_stress.jl` now removes them itself at its end,
   checked on the laptop. Job 605722 ran the study's older snapshot, so
   its saves are left too. (The `hpcx` recipe, HPC-X without the wrapper,
   still cannot be prepared for the spec, since `bench/Project.toml` holds
   HDF5, whose Open MPI build does not load there.) Done 2026-11-18: both
   scripts and `bench/simwatch.sh` deleted, their mentions updated.
4. **Run the spec with every filter on Symmetry.** Since the comparison
   `checkpoint-mpi.jl` runs in `bench/Project.toml` and measures all
   seven filter settings, and binds the runs of 1, 2 and 4 ranks a node
   to their share of the NUMA domains (`HISTORY.md`, "Cluster jobs").
   Only the smoke spec has run in that environment, on the laptop. *Done
   when* a job in `amdq` (about 4 hours, 6 asked) finishes every run with
   the filter packages loaded, and the `none` and `shuffle+deflate(1)`
   rows agree with job 602743's; then the numbers can replace CODE.md's
   multi-node ones where they differ.

   Run 2026-11-18 as job 605468 on cn106–107 (EPYC 7543; the profile
   now Erik's own, `HISTORY.md`, "Cluster jobs"): all 21 runs finished in
   3:50, each of the 20 benchmark runs with "filter packages: H5Zzstd,
   H5Zlz4, H5Zbitshuffle" and all fourteen rows, under the same Julia
   1.13.4, HDF5 2.2.0 and MPICH 5.0.2 as job 602743. The file sizes and
   ratios are the same. The uncompressed saves agree within the scatter
   of BeeGFS, without a trend (on the 12³ mesh with `io = all`: 9.90
   against 9.71 GB/s for the blast wave on 8 ranks, 8.44 against 8.93 on
   16; with `io = node` 1–1.9 GB/s in both). `shuffle+deflate(1)` is
   faster everywhere, by 25–35 % on one node (a blast-wave save on one
   rank 0.17 against 0.13 GB/s, on 8 ranks 1.03 against 0.80) and by
   7–13 % on two: compression is bound by the CPU, and 602743's first
   node was an EPYC 7532 (Zen 2) and its second a 7543, where 605468 had
   7543s (Zen 3) only. That the runs of 8 ranks a node, bound alike in
   both jobs, gain as much as those of 1, 2 and 4 says the gain is the
   CPU's, not the new binding. Uncompressed loads of 2 and 4 ranks a
   node are 15–40 % faster (5.69 against 4.30 GB/s, 4 ranks, blast wave),
   which may be the binding; they read the page cache. CODE.md's one
   multi-node number, under "Compression where the data are", is TreeAMR's
   step 6b on four nodes (blast wave, zstd(1): 1.45 GB/s with `io =
   :node`, 4.50 with `io = :all`), which a two-node job does not repeat;
   per node it agrees with this job's 12³ mesh (0.84 and 4.64 GB/s on two
   nodes, 0.42 against 0.36 a node with `io = :node`), so nothing is
   replaced. Done.

## Release 0.1.10

Compat only, for TreeAMR 0.2.11, which makes the communicator verbs
`commrank`, `commsize`, `allgather` and `allgatherv` public (TreeGRRMHD's
AMR-13): `[compat] TreeAMR = "=0.2.8, =0.2.9, =0.2.10, =0.2.11"`. The
names this package imports keep their meaning, and its `allgatherv`
calls pass `UInt8` and `UInt64` vectors, which the new `isbits` check
accepts. 1088 tests pass against the TreeAMR checkout.

1. Tag and register 0.1.10 once TreeAMR 0.2.11 is registered. *Done
   when* CI is green on GitHub and the package resolves from General.

## Release 0.1.11

The appendix of a set interpolated across a glue (TreeAMR's M20), for
TreeAMR 0.2.12: `[compat] TreeAMR = "=0.2.12"` alone, since this package
now imports `hasappendix`, `corelength` and `appendix_entries`, which
0.2.12 added. A checkpoint of such a set stores the appendix in a dataset
of its own beside the cores ("M20: the appendix" in `HISTORY.md`).

1. Tag and register 0.1.11. *Done when* CI is green on GitHub and the
   package resolves from General.

## Release for TreeAMR 0.3

Closed blocks (TreeAMR's M22): a set with a vertex-like dimension stores
its closed blocks under the feature `closed_blocks`, the appendix and the
`walls` attribute are gone, and a file of the half-open layout with a
vertex-like set, M20's `interpolated_glue` files included, is refused
with the reason ("Closed blocks" in `CODE.md`). Erik's decisions,
2026-11-26: the feature `closed_blocks`, yes; half-open files with a
vertex-like set refused, no converter; `interpolated_glue` files of the
half-open layout refused; and TreeIOHDF5 0.2.0 released right after
TreeAMR 0.3.0, with `[compat] TreeAMR = "=0.3.0"`.

1. Tag and register 0.2.0 (Erik's). The downstreams that bound
   TreeIOHDF5 at `"0.1.0"` (TreeHydro, TreeWaveGR) need `"0.2"` to take
   it. *Done when* CI is green on GitHub and the package resolves from
   General.

## Release for TreeAMR 0.3.1

TreeAMR's M21, symmetries on patches: a forest of patches with faces of
its own and turned glue entries is saved under the feature
`patch_symmetry` ("A symmetry of the patches' own" in `CODE.md`), and
`[compat] TreeAMR` appends `=0.3.1`.

1. Tag and register 0.2.1 (Erik's). *Done when* CI is green on GitHub
   and the package resolves from General with TreeAMR 0.3.1.

## Release for TreeAMR 0.3.3

TreeAMR 0.3.2 (Lagrange on a forest of patches for a set interpolated
across its glues) and 0.3.3 (every stored state unified, and
`isunified`) change nothing a checkpoint stores. 0.2.2 brings the tests
under the rule — `wave.jl` and `burgers.jl` copied again, the quadrant's
and the MPI workload's right-hand sides ending with `unify!(du, …)`, a
fill after every regrid whose state is saved, and `isunified` checked
after a load — and the `name => fs` form's documentation ("Copies in a
stored state" in `CODE.md`). `[compat] TreeAMR = "=0.3.3"` alone (Erik,
2026-12-01), since the suite calls `isunified`.

1. Tag and register 0.2.2 (Erik's), after TreeAMR 0.3.3 resolves from
   General. *Done when* CI is green on GitHub and the package resolves
   from General with TreeAMR 0.3.3.

## Release for TreeAMR 0.3.4

TreeAMR 0.3.4 changes nothing under its `src/`: it is the first release
that holds the shared test code of the Tree* packages. 0.2.3 is a
compat-only release, `[compat] TreeAMR = "=0.3.3, =0.3.4"`; the suite
passes against TreeAMR 0.3.4's commit (`HISTORY.md`, "Every stored state
unified").

1. Tag and register 0.2.3 (Erik's), after TreeAMR 0.3.4 resolves from
   General. *Done when* CI is green on GitHub and the package resolves
   from General with TreeAMR 0.3.4.

## Release for TreeAMR 0.3.5

TreeAMR 0.3.5 refuses two layouts its glues cannot unify, and changes
nothing in the companion interface. 0.2.4 is a compat-only release,
`[compat] TreeAMR = "=0.3.3, =0.3.4, =0.3.5"`; the suite passes against
TreeAMR 0.3.5's commit (`HISTORY.md`, "Every stored state unified").

1. Tag and register 0.2.4 (Erik's), after TreeAMR 0.3.5 resolves from
   General. *Done when* CI is green on GitHub and the package resolves
   from General with TreeAMR 0.3.5.

## Release for TreeAMR 0.3.6

TreeAMR 0.3.6 lets a field set declare its variables as tensor
components (its M24), and `FieldSet` gains the field `components`, a
change of the companion interface that changes nothing here: a set
declared by components holds in `parity`, `rotation` and `halfturn`
what the keywords would, and that is what a checkpoint stores. 0.2.5 is
a compat-only release, `[compat] TreeAMR = "=0.3.3, =0.3.4, =0.3.5,
=0.3.6"`; the suite passes against TreeAMR 0.3.6's code (`HISTORY.md`,
"Every stored state unified").

1. Tag and register 0.2.5 (Erik's), after TreeAMR 0.3.6 resolves from
   General. *Done when* CI is green on GitHub and the package resolves
   from General with TreeAMR 0.3.6.

## Release 0.2.6

A limb type is named in a file, and matched on load, by its structure
rather than by how the running Julia prints it, so a checkpoint written
under Julia 1.13 loads under 1.14, which prints `MultiFloat{Float32, 2}`
as `Float32x2` (`HISTORY.md`, "A limb type's name on Julia 1.14"). Files
are written as before, and the spellings earlier versions wrote still
load; `[compat]` is unchanged. The quick tier passes under Julia 1.13.4
and 1.14.0-beta2.

1. Tag and register 0.2.6 (Erik's), after 0.2.5. *Done when* CI is green
   on GitHub and the package resolves from General.

## Release for TreeAMR 0.3.7

TreeAMR 0.3.7 changes nothing under its `src/`: the shared test runner's
processes print their outcome line under their group's label, so that
a gate run killed at its time limit is reported as unfinished rather
than as passed (eschnett/TreeAMR.jl#68). This suite reads the runner
from the TreeAMR its test environment has, so it takes the fix with
nothing changed here. 0.2.7 is a compat-only release, `[compat] TreeAMR
= "=0.3.3, =0.3.4, =0.3.5, =0.3.6, =0.3.7"`; the gate tier passes
against TreeAMR 0.3.7's commit (`HISTORY.md`, "CI").

1. Tag and register 0.2.7 (Erik's), after TreeAMR 0.3.7 resolves from
   General. *Done when* CI is green on GitHub and the package resolves
   from General with TreeAMR 0.3.7.

## Release for TreeAMR 0.3.8

TreeAMR 0.3.8 makes a schedule's build on a forest of patches several
times faster and builds the same schedule (eschnett/TreeAMR.jl#76); the
companion interface is unchanged, so nothing changes here. 0.2.8 is a
compat-only release, `[compat] TreeAMR = "=0.3.3, =0.3.4, =0.3.5,
=0.3.6, =0.3.7, =0.3.8"`; the gate tier passes against TreeAMR 0.3.8
(`HISTORY.md`, "CI").

1. Tag and register 0.2.8 (Erik's), after TreeAMR 0.3.8 resolves from
   General. *Done when* CI is green on GitHub and the package resolves
   from General with TreeAMR 0.3.8.

## Release for TreeAMR 0.3.9

TreeAMR 0.3.9 carries its M25 (eschnett/TreeAMR.jl#67), TreeGRRMHD's
AMR-16: components in a patch's chart basis, the `SetGroup` of the sets
holding a field's components, and one table layout for every set, a
change of the companion interface. 0.2.9 saves the components of a set
declared by them and lists the feature `chart_basis` for a file with a
chart set ([HISTORY.md](HISTORY.md#m25-sets-declared-by-components)),
and appends `=0.3.9`; the gate tier passes against TreeAMR 0.3.9.

1. Tag and register 0.2.9 (Erik's), after TreeAMR 0.3.9 resolves from
   General. *Done when* CI is green on GitHub and the package resolves
   from General with TreeAMR 0.3.9.

## Release for TreeAMR 0.3.10

TreeAMR 0.3.10 gives a group's and a pair's members their own boundary
hooks in `regrid!` (eschnett/TreeAMR.jl#81, TreeGRRMHD's AMR-22); the
companion interface is unchanged, so nothing changes here. 0.2.10 is a
compat-only release, `[compat] TreeAMR = "=0.3.3, =0.3.4, =0.3.5,
=0.3.6, =0.3.7, =0.3.8, =0.3.9, =0.3.10"`; the gate tier passes against
TreeAMR 0.3.10 (`HISTORY.md`, "CI").

1. Tag and register 0.2.10 (Erik's), after TreeAMR 0.3.10 resolves from
   General. *Done when* CI is green on GitHub and the package resolves
   from General with TreeAMR 0.3.10.

## Release for TreeAMR 0.3.11

TreeAMR 0.3.11 compiles point location and the chain rule through an
atlas on a device for a forest of patches without folds
(eschnett/TreeAMR.jl#83); the companion interface is unchanged, so
nothing changes here. 0.2.11 is a compat-only release, `[compat] TreeAMR
= "=0.3.3, =0.3.4, =0.3.5, =0.3.6, =0.3.7, =0.3.8, =0.3.9, =0.3.10,
=0.3.11"`; the gate tier passes against TreeAMR 0.3.11 (`HISTORY.md`,
"CI").

1. Tag and register 0.2.11 (Erik's), after TreeAMR 0.3.11 resolves from
   General. *Done when* CI is green on GitHub and the package resolves
   from General with TreeAMR 0.3.11.

## Release for TreeAMR 0.3.12

TreeAMR 0.3.12 takes a group or a pair as an element of
`adapt_to_initial_data!`'s several-set form (eschnett/TreeAMR.jl#89,
TreeGRRMHD's AMR-23), and adds `kept_blocks` (eschnett/TreeAMR.jl#90);
the companion interface is unchanged, so nothing changes here. 0.2.12 is a compat-only release, `[compat] TreeAMR =
"=0.3.3, =0.3.4, =0.3.5, =0.3.6, =0.3.7, =0.3.8, =0.3.9, =0.3.10,
=0.3.11, =0.3.12"`; the gate tier passes against TreeAMR 0.3.12
(`HISTORY.md`, "CI").

1. Tag and register 0.2.12 (Erik's), after TreeAMR 0.3.12 resolves from
   General. *Done when* CI is green on GitHub and the package resolves
   from General with TreeAMR 0.3.12.

## Release for TreeAMR 0.4.0

TreeAMR 0.4.0 moves to KernelAbstractions 0.10, whose CPU backend is
PoCL, so every function a kernel calls compiles as device code on the
CPU too (eschnett/TreeAMR.jl#92, TreeAMR's M18); no name, argument or
keyword changed, so the companion interface and `src/` are unchanged.
The tests' kernel functions are device code now: `ghost_oracles.jl` and
`ball.jl` are TreeAMR's 0.4.0 copies, `outofplane_factor` forms `π`
through `Float64` (a `Float32x2` forms it through `BigFloat`), and the
rotating checkpoint's own out-of-plane factor captures `Val(other)`, not
the `Symbol`. 0.2.13 has `[compat] TreeAMR = "=0.3.3, …, =0.3.12,
=0.4.0"` and `KernelAbstractions = "0.10"` (TreeAMR 0.3 requires
KernelAbstractions 0.9, so 0.2.13 resolves with 0.4.0 only, and 0.2.12
stays the release for 0.3); the gate tier passes against TreeAMR 0.4.0
resolved from General (`HISTORY.md`, "CI").

1. Tag and register 0.2.13 (Erik's), after TreeAMR 0.4.0 resolves from
   General. *Done when* CI is green on GitHub and the package resolves
   from General with TreeAMR 0.4.0.

## Release for TreeAMR 0.4.1

TreeAMR 0.4.1 caps a CPU launch by owner at 64 work-items a workgroup
(eschnett/TreeAMR.jl#95), which stops a PoCL crash TreeGRRMHD met with a
heavy kernel; the companion interface is unchanged, so nothing changes
here. 0.2.14 is a compat-only release, `[compat] TreeAMR = "=0.3.3, …,
=0.3.12, =0.4.0, =0.4.1"`; the gate tier passes against TreeAMR 0.4.1
(`HISTORY.md`, "CI").

1. Tag and register 0.2.14 (Erik's), after TreeAMR 0.4.1 resolves from
   General. *Done when* CI is green on GitHub and the package resolves
   from General with TreeAMR 0.4.1.

## Release 0.2.15, the last

The checkpoints go back to TreeAMR in its 0.4.2 (TreeAMR's M26,
eschnett/TreeAMR.jl#98, whose `PLAN.md` has the whole plan, step 8 being
this release). This release re-exports TreeAMR's functions
([CODE.md](CODE.md#what-the-last-release-is)).

1. **The branch.** `src/` keeps the re-exports, the tests check them,
   and the implementation, its tests, `bench/`, `jobs/`, `ci/` and the
   tiered CI went to TreeAMR or away. *Done when* the tests and the
   documentation build pass, and the four downstreams that checkpoint
   pass their suites against this branch and TreeAMR's with their
   `[compat]` unchanged (TreeHydro and TreeGRRMHD passed on 2026-12-19;
   TreeGeneralizedHarmonic needs its own guard test changed first;
   TreeWaveGR fails a test that fails without M26 too; TreeAMR's
   `HISTORY.md`, "Downstream checks").
2. **The release.** After TreeAMR 0.4.2 is registered: the `[sources]`
   entries for TreeAMR come out of the three `Project.toml`, the suite
   runs against the registered TreeAMR, and 0.2.15 is tagged and
   registered. *Done when* it resolves from General beside TreeAMR
   0.4.2.
3. **The archive.** Erik archives the repository once the downstreams
   no longer depend on it, or at TreeAMR 0.5 at the latest.

