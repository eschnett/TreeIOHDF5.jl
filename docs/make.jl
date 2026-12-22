using Documenter
using TreeAMR
using TreeIOHDF5

makedocs(;
    sitename="TreeIOHDF5.jl",
    modules=[TreeIOHDF5],
    pages=["Home" => "index.md"],
)

deploydocs(; repo="github.com/eschnett/TreeIOHDF5.jl.git")
