using Documenter
using Nocodb

makedocs(;
    modules=[Nocodb],
    sitename="Nocodb.jl",
    pages=[
        "Home"          => "index.md",
        "Tutorial"      => "tutorial.md",
        "API Reference" => "api.md",
    ],
    remotes=nothing,
)

deploydocs(;
    repo="github.com/USER/Nocodb.jl",
    devbranch="main",
)
