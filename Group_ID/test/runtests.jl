using Test
using EclatProject

@testset "Project scaffold smoke test" begin
    @test isdefined(EclatProject, :mine_eclat)
end

# Add algorithm correctness and benchmark checks in tests/ as the implementation lands.
include("../tests/test_correctness.jl")
include("../tests/test_protein.jl")
include("../tests/test_protein_application.jl")
include("../tests/test_benchmark.jl")
