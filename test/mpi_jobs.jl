# The `mpiexec` jobs of the MPI test (M7), as a helper rather than a test:
# `mpi_tests.jl` includes it.
#
# Each job runs `mpi_workload.jl` under `mpiexec` — three ranks, then two —
# and is compilation-bound: some 55 s of wall clock a job, against a few
# seconds of arithmetic (measured in M7 step 9, "Suite cost" in HISTORY.md).
# Each waits at its checkpoint loads for the files of the runs it loads
# (`TREEAMR_CHECKPOINT_FROM` in the workload), sleeping, not spinning in
# MPI. How many run at once follows from the core budget (`core_budget`,
# TreeAMR's TESTING.md), not from the machine: on a budget with room for
# both jobs beside the serial reference (`concurrent_launches`) they start
# together with it in `mpi_tests.jl`; on less, a laptop's or a CI runner's
# three cores, `mpi_tests.jl` runs the reference, the three-rank job and
# the two-rank job one after the other.

using MPI: MPI

const MPI_WORKLOAD = joinpath(@__DIR__, "mpi_workload.jl")

# Whether the two jobs may run at once and beside the serial reference:
# five single-threaded ranks and the test process, each compiling the
# workload, which measured about 2 GB resident a rank (2026-10-02).
# `TREEAMR_TEST_MPI_CONCURRENT=0` or `1` decides it by hand.
function concurrent_launches()
    choice = get(ENV, "TREEAMR_TEST_MPI_CONCURRENT", "")
    choice == "1" && return true
    choice == "0" && return false
    return core_budget() >= 6
end

# The workload under `mpiexec -n $n`, started and not waited for, loading
# the files of the runs at the rank counts `from` once they are there,
# and failing if `timeout` seconds pass first.
function launch_workload(n, dir; from, threads=1, timeout=900)
    mpi = MPI.mpiexec()
    project = Base.active_project()
    cmd = `$mpi -n $n $(Base.julia_cmd()) --threads=$threads --project=$project
           $MPI_WORKLOAD mpi`
    cmd = addenv(setenv(cmd, mpi.env), "TREEAMR_CHECKPOINT_DIR" => dir,
                 "TREEAMR_CHECKPOINT_FROM" => join(from, " "),
                 "TREEAMR_CHECKPOINT_WAIT" => string(timeout))
    out, err = IOBuffer(), IOBuffer()
    proc = run(pipeline(cmd; stdout=out, stderr=err); wait=false)
    return (; n, proc, out, err, start=time(), timeout)
end

# Its output, with the deadline from its start: a rank that waited for a
# message never sent would otherwise hang the suite. A failed job takes
# the jobs in `others` down with it, since they may be waiting for its
# files.
function finish_workload(job; others=())
    (; n, proc, out, err, start, timeout) = job
    left = max(1.0, timeout - (time() - start))
    if timedwait(() -> process_exited(proc), left) !== :ok
        kill(proc)
        foreach(j -> kill(j.proc), others)
        error("the MPI workload at -n $n did not finish in $timeout s; its stderr:\n" *
              String(take!(err)))
    end
    if !success(proc)
        foreach(j -> kill(j.proc), others)
        error("the MPI workload at -n $n failed; its stderr:\n" * String(take!(err)))
    end
    return String(take!(out))
end
