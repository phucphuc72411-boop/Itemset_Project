function read_pattern_map(path::AbstractString)
    patterns = Dict{Tuple{Vararg{Int}},Int}()
    for (line_number, line) in enumerate(eachline(path))
        match_result = match(r"^(.+?)\s+#SUP:\s+(\d+)$", strip(line))
        isnothing(match_result) && continue
        items = sort!(parse.(Int, split(match_result.captures[1])))
        key = Tuple(items)
        haskey(patterns, key) && throw(ArgumentError("itemset bị trùng trong $path ở dòng $line_number"))
        patterns[key] = parse(Int, match_result.captures[2])
    end
    return patterns
end

function main(arguments::Vector{String})
    length(arguments) == 2 || throw(ArgumentError("cú pháp: julia benchmarks/compare_outputs.jl OUR_OUTPUT.txt SPMF_OUTPUT.txt"))
    ours = read_pattern_map(arguments[1])
    reference = read_pattern_map(arguments[2])
    mismatches = Tuple{Vararg{Int}}[]

    for itemset in union(keys(ours), keys(reference))
        get(ours, itemset, nothing) == get(reference, itemset, nothing) || push!(mismatches, itemset)
    end

    matched = length(union(keys(ours), keys(reference))) - length(mismatches)
    println("Kết quả đối chiếu: ours=", length(ours), " SPMF=", length(reference), " matched=", matched, " mismatches=", length(mismatches))
    if !isempty(mismatches)
        for itemset in Iterators.take(sort!(mismatches), 20)
            println(join(itemset, ' '), " nhóm=", get(ours, itemset, "thiếu"), " SPMF=", get(reference, itemset, "thiếu"))
        end
        return 1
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