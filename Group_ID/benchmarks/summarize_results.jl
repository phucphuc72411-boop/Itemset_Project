function median_value(values::Vector{Float64})
    ordered = sort(values)
    middle = length(ordered) ÷ 2
    return isodd(length(ordered)) ? ordered[middle + 1] : (ordered[middle] + ordered[middle + 1]) / 2
end

function summarize(input_path::String, output_path::String)
    groups = Dict{Tuple{String,Int,String},Vector{NTuple{4,Float64}}}()
    lines = readlines(input_path)
    isempty(lines) && throw(ArgumentError("tệp dữ liệu benchmark rỗng"))

    for line in Iterators.drop(lines, 1)
        fields = split(line, ',')
        length(fields) == 8 || throw(ArgumentError("dòng CSV benchmark không hợp lệ: $line"))
        key = (fields[1], parse(Int, fields[2]), fields[3])
        values = (parse(Float64, fields[5]), parse(Float64, fields[6]), parse(Float64, fields[7]), parse(Float64, fields[8]))
        push!(get!(groups, key, NTuple{4,Float64}[]), values)
    end

    open(output_path, "w") do output
        println(output, "dataset,minsup,variant,median_elapsed_seconds,median_allocated_bytes,median_process_peak_rss_bytes,frequent_itemsets")
        for key in sort!(collect(keys(groups)); by=identity)
            rows = groups[key]
            medians = ntuple(index -> median_value(Float64[row[index] for row in rows]), 4)
            println(output, key[1], ',', key[2], ',', key[3], ',', medians[1], ',', medians[2], ',', medians[3], ',', Int(round(medians[4])))
        end
    end
    println("Đã ghi bảng trung vị vào ", output_path)
    return 0
end

function main(arguments::Vector{String})
    length(arguments) in (1, 2) || throw(ArgumentError("cú pháp: julia benchmarks/summarize_results.jl INPUT.csv [OUTPUT.csv]"))
    input_path = abspath(arguments[1])
    output_path = length(arguments) == 2 ? abspath(arguments[2]) : joinpath(dirname(input_path), "summary.csv")
    return summarize(input_path, output_path)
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
