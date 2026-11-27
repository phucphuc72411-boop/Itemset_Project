using EclatProject

function usage()
	println(stderr, "Cú pháp: julia --project=. apps/protein_motifs.jl --k SIZE --minsup COUNT INPUT.fasta OUTPUT_DIR")
end

function write_protein_itemsets(path, patterns, item_names, group_size, group)
	open(path, "w") do output
		println(output, "group\tkmer_itemset\titemset_size\tsupport\tgroup_size\tsupport_ratio")
		for pattern in patterns
			kmers = join((item_names[item] for item in pattern.items), ";")
			println(output, group, '\t', kmers, '\t', length(pattern.items), '\t', pattern.support, '\t', group_size, '\t', round(pattern.support / group_size; digits=6))
		end
	end
	return path
end

function write_kmer_comparison(path, alpha_supports, beta_supports, alpha_size, beta_size)
	kmers = sort!(collect(union(keys(alpha_supports), keys(beta_supports))))
	sort!(kmers; by=kmer -> (-abs(get(alpha_supports, kmer, 0) / alpha_size - get(beta_supports, kmer, 0) / beta_size), kmer))
	open(path, "w") do output
		println(output, "kmer\talpha_support\talpha_size\talpha_ratio\tbeta_support\tbeta_size\tbeta_ratio\talpha_minus_beta")
		for kmer in kmers
			alpha_count = get(alpha_supports, kmer, 0)
			beta_count = get(beta_supports, kmer, 0)
			alpha_ratio = alpha_count / alpha_size
			beta_ratio = beta_count / beta_size
			println(output, kmer, '\t', alpha_count, '\t', alpha_size, '\t', round(alpha_ratio; digits=6), '\t', beta_count, '\t', beta_size, '\t', round(beta_ratio; digits=6), '\t', round(alpha_ratio - beta_ratio; digits=6))
		end
	end
	return path
end

function main(arguments::Vector{String})
	if length(arguments) != 6 || arguments[1] != "--k" || arguments[3] != "--minsup"
		usage()
		return 2
	end

	k = tryparse(Int, arguments[2])
	minsup = tryparse(Int, arguments[4])
	if isnothing(k) || k <= 0 || isnothing(minsup) || minsup <= 0
		println(stderr, "k và minsup phải là số nguyên dương")
		usage()
		return 2
	end

	input_path, output_dir = arguments[5], arguments[6]
	try
		records = read_protein_fasta(input_path)
		groups = ("alpha", "beta")
		group_indices = Dict(group => findall(record -> record.group == group, records) for group in groups)
		all(!isempty(group_indices[group]) for group in groups) || throw(ArgumentError("đầu vào phải có cả bản ghi alpha và beta"))
		encoded = encode_protein_kmers(records, k)
		group_patterns = Dict{String,Vector{ItemsetSupport}}()
		group_supports = Dict{String,Dict{String,Int}}()
		mkpath(output_dir)

		for group in groups
			indices = group_indices[group]
			patterns = mine_eclat(encoded.transactions[indices], minsup; max_len=2)
			group_patterns[group] = patterns
			singletons = mine_eclat(encoded.transactions[indices], 1; max_len=1)
			group_supports[group] = Dict(
				encoded.item_names[only(pattern.items)] => pattern.support
				for pattern in singletons
			)
			write_protein_itemsets(
				joinpath(output_dir, "$(group)_itemsets.tsv"),
				patterns,
				encoded.item_names,
				length(indices),
				group,
			)
		end

		comparison_path = joinpath(output_dir, "kmer_support_comparison.tsv")
		write_kmer_comparison(comparison_path, group_supports["alpha"], group_supports["beta"], length(group_indices["alpha"]), length(group_indices["beta"]))
		println("Số bản ghi protein: ", length(records))
		println("Số bản ghi alpha: ", length(group_indices["alpha"]))
		println("Số bản ghi beta: ", length(group_indices["beta"]))
		println("Số k-mer ", k, " phân biệt: ", length(encoded.item_names))
		println("Độ dài itemset tối đa: 2")
		println("Số itemset phổ biến alpha: ", length(group_patterns["alpha"]))
		println("Số itemset phổ biến beta: ", length(group_patterns["beta"]))
		println("Thư mục đầu ra: ", output_dir)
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