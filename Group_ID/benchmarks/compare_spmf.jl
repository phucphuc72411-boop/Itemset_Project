include(joinpath(@__DIR__, "..", "src", "EclatProject.jl"))
using .EclatProject

function java_executable()
    haskey(ENV, "JAVA_EXE") && return ENV["JAVA_EXE"]
    path_java = Sys.which("java")
    !isnothing(path_java) && return path_java
    return joinpath(ENV["ProgramFiles"], "Eclipse Adoptium", "jre-25.0.5.10002-hotspot", "bin", "java.exe")
end

function main(arguments::Vector{String})
    length(arguments) == 3 || throw(ArgumentError("usage: julia --project=. benchmarks/compare_spmf.jl DATASET MIN_SUPPORT TRANSACTION_COUNT"))
    dataset_path = abspath(arguments[1])
    minsup = parse(Int, arguments[2])
    transaction_count = parse(Int, arguments[3])
    minsup > 0 || throw(ArgumentError("minsup must be positive"))
    minsup <= transaction_count || throw(ArgumentError("minsup cannot exceed transaction count for an SPMF percentage comparison"))
    isfile(dataset_path) || throw(ArgumentError("dataset does not exist: $dataset_path"))

    project_root = dirname(@__DIR__)
    java = java_executable()
    spmf_jar = get(ENV, "SPMF_JAR", joinpath(get(ENV, "LOCALAPPDATA", ""), "SPMF", "spmf.jar"))
    isfile(java) || throw(ArgumentError("Java not found; set JAVA_EXE to the Java 25 executable"))
    isfile(spmf_jar) || throw(ArgumentError("SPMF JAR not found; set SPMF_JAR to its path"))

    transactions = read_transactions(dataset_path)
    vector_patterns = mine_eclat(transactions, minsup)
    bitvector_patterns = mine_eclat_bitvector(transactions, minsup)
    vector_map = Dict(Tuple(pattern.items) => pattern.support for pattern in vector_patterns)
    bitvector_map = Dict(Tuple(pattern.items) => pattern.support for pattern in bitvector_patterns)
    vector_map == bitvector_map || throw(ErrorException("vector and BitVector results differ"))

    percentage = string(round(100 * (minsup - 0.5) / transaction_count; digits=8), "%")
    dataset_argument = relpath(dataset_path, project_root)
    mktempdir() do directory
        ours_output = joinpath(directory, "ours.txt")
        spmf_output = joinpath(directory, "spmf.txt")
        cli_path = joinpath(project_root, "demo.jl")
        comparator_path = joinpath(@__DIR__, "compare_outputs.jl")

        run(`$(Base.julia_cmd()) --startup-file=no --project=$project_root $cli_path --minsup $minsup $dataset_path $ours_output`)
        spmf_log = cd(project_root) do
            read(`$java -jar $spmf_jar run Eclat $dataset_argument $spmf_output $percentage`, String)
        end
        print(spmf_log)
        time_match = match(r"Total time ~ ([0-9.]+) ms", spmf_log)
        memory_match = match(r"Maximum memory usage : ([0-9.]+) mb", spmf_log)
        isnothing(time_match) && throw(ErrorException("could not read SPMF elapsed time"))
        isnothing(memory_match) && throw(ErrorException("could not read SPMF-reported memory"))
        println("SPMF_METRICS elapsed_ms=", time_match.captures[1], " reported_memory_mb=", memory_match.captures[1])
        run(`$(Base.julia_cmd()) --startup-file=no --project=$project_root $comparator_path $ours_output $spmf_output`)
    end
    return 0
end

if abspath(PROGRAM_FILE) == @__FILE__
    try
        exit(main(ARGS))
    catch error
        showerror(stderr, error)
        println(stderr)
        exit(2)
    end
end