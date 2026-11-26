project_root = dirname(@__DIR__)
runner_path = joinpath(@__DIR__, "run_benchmarks.jl")
results_directory = joinpath(project_root, "results")
mkpath(results_directory)

datasets = (
    ("retail", "retail.txt", "2000,1750,1500,1250,1000"),
    ("chess", "chess.txt", "2877,2796,2717,2637,2557"),
    ("accidents", "accidents.txt", "306165,289156,272146,255137,238128"),
    ("T10I4D100K", "T10I4D100K.txt", "5000,4500,4000,3500,3000"),
)

for (label, filename, minsup_values) in datasets
    input_path = joinpath(project_root, "data", "benchmark", filename)
    isfile(input_path) || error("Missing benchmark dataset: $input_path")
    output_path = joinpath(results_directory, "$(label)_variants.csv")
    println("Starting ", label, " benchmark ladder")
    flush(stdout)
    command = `$(Base.julia_cmd()) --startup-file=no --project=$project_root $runner_path --input $input_path --minsup $minsup_values --repeats 3 --output $output_path`
    run(command)
end