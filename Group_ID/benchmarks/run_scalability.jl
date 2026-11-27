using Random
include(joinpath(@__DIR__, "..", "src", "EclatProject.jl"))
using .EclatProject

const FRACTIONS = (10, 25, 50, 75, 100)

function normalized_supports(patterns)
    return Dict(Tuple(pattern.items) => pattern.support for pattern in patterns)
end

function write_subset(path::AbstractString, transactions, transaction_ids)
    open(path, "w") do output
        for transaction_id in transaction_ids
            println(output, join(transactions[transaction_id], ' '))
        end
    end
    return path
end

function append_benchmark_rows!(output, csv_path, fraction, transaction_count, minsup, seed)
    lines = readlines(csv_path)
    for line in Iterators.drop(lines, 1)
        println(output, fraction, ',', transaction_count, ',', minsup, ',', seed, ',', line)
    end
    flush(output)
end

function main(arguments::Vector{String})
    length(arguments) in (1, 2, 3) || throw(ArgumentError("cú pháp: julia --project=. benchmarks/run_scalability.jl DATASET.txt [SEED] [OUTPUT.csv]"))
    project_root = dirname(@__DIR__)
    dataset_path = abspath(arguments[1])
    isfile(dataset_path) || throw(ArgumentError("không tìm thấy tệp dữ liệu: $dataset_path"))
    seed = length(arguments) >= 2 ? parse(Int, arguments[2]) : 2026
    output_path = length(arguments) >= 3 ? abspath(arguments[3]) : joinpath(project_root, "results", "scalability.csv")
    mkpath(dirname(output_path))

    transactions = read_transactions(dataset_path)
    isempty(transactions) && throw(ArgumentError("tệp dữ liệu phải có ít nhất một giao dịch"))
    sample_order = randperm(MersenneTwister(seed), length(transactions))
    runner_path = joinpath(@__DIR__, "run_benchmarks.jl")

    open(output_path, "w") do output
        println(output, "subset_percent,transactions,minsup,seed,dataset,minsup_from_runner,variant,repeat,elapsed_seconds,allocated_bytes,process_peak_rss_bytes,frequent_itemsets")
        flush(output)

        mktempdir() do directory
            for fraction in FRACTIONS
                subset_count = max(1, ceil(Int, length(transactions) * fraction / 100))
                transaction_ids = sort!(sample_order[1:subset_count])
                subset_path = joinpath(directory, "$(basename(splitext(dataset_path)[1]))_$(fraction)pct.txt")
                write_subset(subset_path, transactions, transaction_ids)
                minsup = max(1, ceil(Int, 0.10 * subset_count))

                subset_transactions = transactions[transaction_ids]
                vector_result = mine_eclat(subset_transactions, minsup)
                bitvector_result = mine_eclat_bitvector(subset_transactions, minsup)
                normalized_supports(vector_result) == normalized_supports(bitvector_result) ||
                    throw(ErrorException("vector và BitVector không khớp tại tập con=$fraction%"))

                csv_path = joinpath(directory, "$(fraction)pct.csv")
                command = `$(Base.julia_cmd()) --startup-file=no --project=$project_root $runner_path --input $subset_path --minsup $minsup --repeats 3 --output $csv_path`
                run(command)
                append_benchmark_rows!(output, csv_path, fraction, subset_count, minsup, seed)
                println("Tập con=", fraction, "% số giao dịch=", subset_count, " minsup=", minsup, " seed=", seed)
            end
        end
    end

    println("Đã ghi kết quả khả năng mở rộng vào ", output_path)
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