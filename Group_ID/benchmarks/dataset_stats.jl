include(joinpath(@__DIR__, "..", "src", "EclatProject.jl"))
using .EclatProject

function main(arguments::Vector{String})
    isempty(arguments) && throw(ArgumentError("cần cung cấp đường dẫn tệp giao dịch và tùy chọn các giá trị minsup tuyệt đối, phân tách bằng dấu phẩy"))
    path = arguments[1]
    thresholds = length(arguments) > 1 ? parse.(Int, split(arguments[2], ',')) : Int[]
    all(>(0), thresholds) || isempty(thresholds) || throw(ArgumentError("các giá trị minsup phải dương"))

    for path in (path,)
        transactions = read_transactions(path)
        singleton_support = Dict{Int,Int}()
        for transaction in transactions
            for item in unique(transaction)
                singleton_support[item] = get(singleton_support, item, 0) + 1
            end
        end

        transaction_count = length(transactions)
        average_width = transaction_count == 0 ? 0.0 : sum(length, transactions) / transaction_count
        println("dataset=", basename(path), " transactions=", transaction_count,
            " items=", length(singleton_support), " average_width=", round(average_width; digits=3))
        for minsup in thresholds
            frequent_singletons = count(>=(minsup), values(singleton_support))
            println("  minsup=", minsup, " frequent_1_itemsets=", frequent_singletons)
        end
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
