using Random
include(joinpath(@__DIR__, "..", "src", "EclatProject.jl"))
using .EclatProject

function generated_transactions(rng::AbstractRNG, transaction_count::Int, item_count::Int, width::Int)
    width <= item_count || throw(ArgumentError("độ rộng giao dịch không thể lớn hơn số item tiềm năng"))
    transactions = Vector{Vector{Int}}(undef, transaction_count)
    for transaction_id in eachindex(transactions)
        transactions[transaction_id] = sort!(randperm(rng, item_count)[1:width])
    end
    return transactions
end

function main(arguments::Vector{String})
    length(arguments) in (0, 1) || throw(ArgumentError("cú pháp: julia --project=. benchmarks/run_width_experiment.jl [OUTPUT.csv]"))
    project_root = dirname(@__DIR__)
    output_path = length(arguments) == 1 ? abspath(arguments[1]) : joinpath(project_root, "results", "transaction_width.csv")
    mkpath(dirname(output_path))

    transaction_count = 20000
    item_count = 1000
    minsup = 200
    seed = 2026
    widths = (10, 20, 40, 80)
    runner_path = joinpath(@__DIR__, "run_benchmarks.jl")

    open(output_path, "w") do output
        println(output, "average_transaction_width,seed,", "dataset,minsup,variant,repeat,elapsed_seconds,allocated_bytes,process_peak_rss_bytes,frequent_itemsets")
        flush(output)
        mktempdir() do directory
            for width in widths
                transactions = generated_transactions(MersenneTwister(seed + width), transaction_count, item_count, width)
                all(length(transaction) == width for transaction in transactions) || error("độ rộng giao dịch được tạo không khớp")
                input_path = joinpath(directory, "width_$(width).txt")
                open(input_path, "w") do input
                    for transaction in transactions
                        println(input, join(transaction, ' '))
                    end
                end

                csv_path = joinpath(directory, "width_$(width).csv")
                command = `$(Base.julia_cmd()) --startup-file=no --project=$project_root $runner_path --input $input_path --minsup $minsup --repeats 3 --output $csv_path`
                run(command)
                for line in Iterators.drop(readlines(csv_path), 1)
                    println(output, width, ',', seed, ',', line)
                end
                flush(output)
                println("Độ rộng trung bình=", width, " số giao dịch=", transaction_count, " minsup=", minsup, " seed=", seed)
            end
        end
    end

    println("Đã ghi kết quả độ rộng giao dịch vào ", output_path)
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
