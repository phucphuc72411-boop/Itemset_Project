project_root = dirname(@__DIR__)
comparison_script = joinpath(@__DIR__, "compare_spmf.jl")
results_directory = joinpath(project_root, "results")
mkpath(results_directory)
output_path = joinpath(results_directory, "spmf_correctness.csv")

datasets = (
    ("retail", "retail.txt", 88162, (2000, 1750, 1500, 1250, 1000)),
    ("chess", "chess.txt", 3196, (2877, 2796, 2717, 2637, 2557)),
    ("accidents", "accidents.txt", 340183, (306165, 289156, 272146, 255137, 238128)),
    ("T10I4D100K", "T10I4D100K.txt", 100000, (5000, 4500, 4000, 3500, 3000)),
)

open(output_path, "w") do output
    println(output, "dataset,minsup,matched,mismatches,spmf_elapsed_ms,spmf_reported_memory_mb")
    flush(output)
    for (label, filename, transaction_count, minsups) in datasets
        dataset_path = joinpath(project_root, "data", "benchmark", filename)
        isfile(dataset_path) || error("Không tìm thấy tệp benchmark: $dataset_path")
        for minsup in minsups
            command = `$(Base.julia_cmd()) --startup-file=no --project=$project_root $comparison_script $dataset_path $minsup $transaction_count`
            log = read(command, String)
            summary_match = match(r"ours=(\d+) SPMF=(\d+) matched=(\d+) mismatches=(\d+)", log)
            isnothing(summary_match) && error("Không phân tích được kết quả đối chiếu $label tại minsup=$minsup:\n$log")
            metrics_match = match(r"SPMF_METRICS elapsed_ms=([0-9.]+) reported_memory_mb=([0-9.]+)", log)
            isnothing(metrics_match) && error("Không phân tích được chỉ số hiệu năng SPMF $label tại minsup=$minsup:\n$log")
            matched = parse(Int, summary_match.captures[3])
            mismatches = parse(Int, summary_match.captures[4])
            println(output, label, ',', minsup, ',', matched, ',', mismatches, ',', metrics_match.captures[1], ',', metrics_match.captures[2])
            flush(output)
            println(label, " minsup=", minsup, " itemset khớp=", matched, " sai khác=", mismatches)
            mismatches == 0 || error("Kết quả không khớp SPMF cho $label tại minsup=$minsup")
        end
    end
end
println("Đã ghi bảng tổng hợp độ đúng vào ", output_path)
