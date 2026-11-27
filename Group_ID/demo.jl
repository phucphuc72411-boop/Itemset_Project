include("src/EclatProject.jl")
using .EclatProject

function usage()
    println(stderr, "Cú pháp: julia --project=. demo.jl --minsup COUNT INPUT.txt [OUTPUT.txt]")
end

function main(arguments::Vector{String})
    if length(arguments) < 3 || arguments[1] != "--minsup"
        usage()
        return 2
    end

    minsup = tryparse(Int, arguments[2])
    if isnothing(minsup) || minsup <= 0
        println(stderr, "--minsup phải là số giao dịch nguyên dương")
        usage()
        return 2
    end
    if length(arguments) < 3 || length(arguments) > 4
        usage()
        return 2
    end

    input_path = arguments[3]
    output_path = length(arguments) == 4 ? arguments[4] : "output.txt"
    try
        transactions = read_transactions(input_path)
        patterns = mine_eclat(transactions, minsup)
        write_patterns(output_path, patterns)
        println("Số giao dịch: ", length(transactions))
        println("Số itemset phổ biến: ", length(patterns))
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