# The tests of the last release: TreeIOHDF5 re-exports TreeAMR's checkpoint
# functions, the same bindings, so that an application that loads both
# packages sees one of each and runs unchanged. The checkpoints' own tests
# are TreeAMR's (its `test/checkpoint_*`), with the files this package wrote.

using Test
using TreeAMR
using TreeIOHDF5

const NAMES = (:save_checkpoint, :load_checkpoint, :write_plain, :read_plain,
               :checkpoint_environment)

@testset "TreeIOHDF5" begin
    @testset "Each name is TreeAMR's binding, and the extension is loaded" begin
        # The failure: a function of TreeIOHDF5's own beside TreeAMR's,
        # which `using TreeAMR, TreeIOHDF5` would report as a clash, or a
        # package that loads without HDF5, whose functions would refuse.
        for name in NAMES
            @test getglobal(TreeIOHDF5, name) === getglobal(TreeAMR, name)
            @test name in names(TreeIOHDF5)
        end
        @test Base.get_extension(TreeAMR, :TreeAMRHDF5Ext) !== nothing
    end

    @testset "Loading both packages warns of no clash" begin
        # The failure: two exports of one name, which Julia resolves to
        # neither, with a warning, the first time the name is used.
        code = """
        using TreeAMR, TreeIOHDF5
        print(save_checkpoint === TreeAMR.save_checkpoint)
        """
        out, err = IOBuffer(), IOBuffer()
        cmd = `$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) -e $code`
        run(pipeline(cmd; stdout=out, stderr=err))
        @test String(take!(out)) == "true"
        @test !occursin("WARNING", String(take!(err)))
    end

    @testset "A checkpoint round-trips through the re-exports" begin
        forest = Forest((2, 2); N=4, periodic=(true, false))
        refine!(forest, [forest.leaves[1]])
        balance!(forest)
        fs = FieldSet(forest, 1; G=1)
        fill_by_coordinates!((x, v) -> x[1] / 8 - x[2] / 4, fs)
        u = statevector(fs)
        gather!(u, fs)
        path = joinpath(mktempdir(), "shim.h5")
        @test TreeIOHDF5.save_checkpoint(path, forest; fieldsets=("u" => (fs, u),),
                                         application="Shim" => 1, data=(; t=0.5),
                                         sync=false) == path
        ck = TreeIOHDF5.load_checkpoint(path)
        @test ck.forest.leaves == forest.leaves
        @test ck.fieldsets["u"].state == u
        @test ck.data == (; t=0.5)
        @test ck.provenance.treeiohdf5_version === nothing
    end
end
