# The test files and the tier of each ("Tests" in CODE.md, TreeAMR's
# TESTING.md for the rules). Every test file runs on its own after the
# helper files, so any split of them over processes is a correct one: the
# weights below only balance it. The split itself is the shared module's
# (`suite_plan` in TreeAMR's `test/shared/TreeTests.jl`).

# The helper files every test process includes, in this order: TreeAMR's
# oracles and its two test applications, copied verbatim, then what the
# checkpoint test files share (`helpers/`), which calls nothing at
# include time.
const TEST_HELPERS = ["oracles.jl", "tables.jl", "ball.jl", "ghost_oracles.jl", "wave.jl",
                      "burgers.jl", "helpers/checkpoint.jl"]

# Every test file in the order a single process runs them, each a
# `testfile`: its seconds at one thread, the first tier that runs it, and
# whether it starts subprocesses of its own. A file in the quick tier may
# still leave testsets to a later tier (`@tier`, `@tier_each`). The
# seconds are the laptop's local run (no forced bounds checks, three
# processes, 2026-12-04); they need refreshing only when the groups come
# out badly unbalanced.
const TEST_FILES = [testfile("checkpoint_tests", 93),
                    testfile("restart_tests", 59),
                    testfile("geometry_tests", 96),
                    testfile("components_tests", 20),
                    testfile("device_tests", 7),
                    testfile("partition_tests", 1),
                    testfile("mpi_tests", 185; spawns=true)]

# The cores set aside for the process that runs the MPI test, where it
# runs beside the groups: the serial reference in that process, and the
# three-rank and two-rank jobs (`mpi_jobs.jl`).
const SPAWNING_CORES = 6
