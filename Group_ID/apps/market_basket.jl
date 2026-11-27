include(joinpath(@__DIR__, "..", "src", "EclatProject.jl"))
using .EclatProject

function usage()
    println(stderr, "Cú pháp: julia --project=. apps/market_basket.jl --minsup COUNT --minconf FRACTION INPUT.txt [OUTPUT.txt]")
end

function main(arguments::Vector{String})
    if length(arguments) < 5 || arguments[1] != "--minsup" || arguments[3] != "--minconf"
        usage()
        return 2
    end

    minsup = tryparse(Int, arguments[2])
    minconf = tryparse(Float64, arguments[4])
    if isnothing(minsup) || minsup <= 0 || isnothing(minconf) || !(0 <= minconf <= 1)
        println(stderr, "minsup phải là số giao dịch dương và minconf phải nằm trong khoảng 0 đến 1")
        usage()
        return 2
    end

    cursor = 5
    item_names_path = nothing
    if cursor <= length(arguments) && arguments[cursor] == "--labels"
        cursor < length(arguments) || (usage(); return 2)
        item_names_path = arguments[cursor + 1]
        cursor += 2
    end
    remaining = length(arguments) - cursor + 1
    if !(1 <= remaining <= 2)
        usage()
        return 2
    end

    input_path = arguments[cursor]
    output_path = remaining == 2 ? arguments[cursor + 1] : "association_rules.txt"
    try
        transactions = read_transactions(input_path)
        patterns = mine_eclat(transactions, minsup)
        rules = association_rules(patterns, length(transactions); minconf)
        item_names = isnothing(item_names_path) ? Dict{Int,String}() : read_item_names(item_names_path)
        write_rules(output_path, rules; limit=10, item_names)
        println("Số giao dịch: ", length(transactions))
        println("Số itemset phổ biến: ", length(patterns))
        println("Số luật đạt minconf: ", length(rules))
        println("Số luật được ghi (tối đa 10): ", min(length(rules), 10))
        println("Tệp đầu ra: ", output_path)
        return 0
    catch error
        showerror(stderr, error)
        println(stderr)
        return 1
    end
end

if abspath(PROGRAM_FILE) == @__FILE__
    exit(main(ARGS))
end