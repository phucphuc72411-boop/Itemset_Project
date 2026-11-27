include(joinpath(@__DIR__, "..", "src", "EclatProject.jl"))
using .EclatProject

function parse_options(arguments)
    options = Dict{String,String}()
    index = 1
    while index <= length(arguments)
        key = arguments[index]
        startswith(key, "--") || throw(ArgumentError("đối số không được nhận diện: $key"))
        index < length(arguments) || throw(ArgumentError("thiếu giá trị cho $key"))
        options[key] = arguments[index + 1]
        index += 2
    end
    return options
end

function run_worker(variant::String, minsup_text::String, input_path::String)
    minsup = parse(Int, minsup_text)
    transactions = read_transactions(input_path)
    miner = variant == "vector" ? mine_eclat : variant == "bitvector" ? mine_eclat_bitvector :
        throw(ArgumentError("variant phải là vector hoặc bitvector"))

    miner(transactions, minsup)
    GC.gc()
    measurement = @timed miner(transactions, minsup)
    println(join((measurement.time, measurement.bytes, Sys.maxrss(), length(measurement.value)), '\t'))
    return 0
end

function run_parent(options::Dict{String,String})
    required = ("--input", "--minsup")
    all(key -> haskey(options, key), required) ||
        throw(ArgumentError("cú pháp: julia --project=. benchmarks/run_benchmarks.jl --input FILE --minsup N[,N...] [--repeats N] [--output FILE]"))

    input_path = abspath(options["--input"])
    isfile(input_path) || throw(ArgumentError("không tìm thấy tệp đầu vào: $input_path"))
    minsups = parse.(Int, split(options["--minsup"], ','))
    all(>(0), minsups) || throw(ArgumentError("mọi giá trị minsup phải dương"))
    repeats = parse(Int, get(options, "--repeats", "3"))
    repeats > 0 || throw(ArgumentError("repeats phải là số dương"))
    output_path = abspath(get(options, "--output", "benchmark_results.csv"))
    project_root = dirname(@__DIR__)
    script_path = abspath(@__FILE__)

    open(output_path, "w") do output
        println(output, "dataset,minsup,variant,repeat,elapsed_seconds,allocated_bytes,process_peak_rss_bytes,frequent_itemsets")
        flush(output)
        for minsup in minsups, variant in ("vector", "bitvector"), repetition in 1:repeats
            worker_command = `$(Base.julia_cmd()) --startup-file=no --project=$project_root $script_path --worker $variant $minsup $input_path`
            fields = strip(read(worker_command, String))
            println(output, basename(input_path), ',', minsup, ',', variant, ',', repetition, ',', replace(fields, '\t' => ','))
            flush(output)
        end
    end

    println("Đã ghi các dòng benchmark vào ", output_path)
    return 0
end

function main(arguments::Vector{String})
    try
        if !isempty(arguments) && arguments[1] == "--worker"
            length(arguments) == 4 || throw(ArgumentError("worker cần variant, minsup và tệp đầu vào"))
            return run_worker(arguments[2], arguments[3], arguments[4])
        end
        return run_parent(parse_options(arguments))
    catch error
        showerror(stderr, error)
        println(stderr)
        return 2
    end
end

if abspath(PROGRAM_FILE) == @__FILE__
    exit(main(ARGS))
end