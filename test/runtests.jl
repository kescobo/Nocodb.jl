using Nocodb, Test, HTTP, JSON

@testset "Nocodb.jl" begin
    include("test_config.jl")
    include("test_query.jl")
    include("test_records.jl")
    include("test_meta.jl")
end
