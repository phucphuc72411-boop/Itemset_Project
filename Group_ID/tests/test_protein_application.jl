include(joinpath(@__DIR__, "..", "apps", "protein_motifs.jl"))

@testset "Protein motif application CLI" begin
	@test main(String[]) == 2
	@test main(["--k", "0", "--minsup", "2", "input.fasta", "output"]) == 2

	fasta_path = joinpath(@__DIR__, "..", "data", "application", "hemoglobin", "hemoglobin_mammals.fasta")
	records = read_protein_fasta(fasta_path)
	@test length(records) == 8
	@test count(record -> record.group == "alpha", records) == 3
	@test count(record -> record.group == "beta", records) == 5
	encoded = encode_protein_kmers(records, 3)
	for group in ("alpha", "beta")
		indices = findall(record -> record.group == group, records)
		vector_patterns = mine_eclat(encoded.transactions[indices], 2; max_len=2)
		bitvector_patterns = mine_eclat_bitvector(encoded.transactions[indices], 2; max_len=2)
		pattern_map(patterns) = Dict(Tuple(pattern.items) => pattern.support for pattern in patterns)
		@test pattern_map(vector_patterns) == pattern_map(bitvector_patterns)
	end

	mktempdir() do output_dir
		@test main(["--k", "3", "--minsup", "2", fasta_path, output_dir]) == 0
		alpha_path = joinpath(output_dir, "alpha_itemsets.tsv")
		beta_path = joinpath(output_dir, "beta_itemsets.tsv")
		comparison_path = joinpath(output_dir, "kmer_support_comparison.tsv")
		@test isfile(alpha_path) && isfile(beta_path) && isfile(comparison_path)
		@test all(occursin("support_ratio", line) for line in (first(readlines(alpha_path)), first(readlines(beta_path))))
		@test occursin("alpha_minus_beta", first(readlines(comparison_path)))
		comparison_lines = readlines(comparison_path)
		@test length(comparison_lines) == length(encoded.item_names) + 1
		actual_supports = Dict{String,Tuple{Int,Int}}()
		for line in comparison_lines[2:end]
			fields = split(line, '\t')
			actual_supports[fields[1]] = (parse(Int, fields[2]), parse(Int, fields[5]))
		end
		alpha_indices = findall(record -> record.group == "alpha", records)
		beta_indices = findall(record -> record.group == "beta", records)
		expected_supports = Dict(
			kmer => (
				count(transaction -> item in transaction, encoded.transactions[alpha_indices]),
				count(transaction -> item in transaction, encoded.transactions[beta_indices]),
			)
			for (item, kmer) in encoded.item_names
		)
		@test actual_supports == expected_supports
	end
end