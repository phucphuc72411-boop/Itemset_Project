@testset "Protein FASTA parsing and k-mer encoding" begin
	@test protein_kmers("AAAAA", 3) == ["AAA"]
	@test protein_kmers("ACXDE", 2) == ["AC", "DE"]
	@test isempty(protein_kmers("ACD", 4))
	@test_throws ArgumentError protein_kmers("ACD", 0)
	@test_throws ArgumentError protein_kmers("AC*D", 2)

	mktempdir() do directory
		fasta_path = joinpath(directory, "hemoglobin_test.fasta")
		open(fasta_path, "w") do output
			for group in ("alpha", "beta"), index in 1:10
				motif = group == "alpha" ? "AAA" : "CCC"
				sequence = motif * "ACDEFGHIKLMNPQRSTVWY"
				gene = group == "alpha" ? "HBA1" : "HBB"
				println(output, ">sp|TEST$(group)$(index)|TEST Hemoglobin subunit $group OS=Test species GN=$gene PE=1")
				println(output, sequence[1:12])
				println(output, sequence[13:end])
			end
		end

		records = read_protein_fasta(fasta_path)
		@test length(records) == 20
		@test records[1].accession == "TESTalpha1"
		@test records[1].group == "alpha"
		@test records[1].organism == "Test species"
		@test records[end].group == "beta"

		encoded = encode_protein_kmers(records, 3)
		@test length(encoded.transactions) == 20
		@test all(issorted(transaction) for transaction in encoded.transactions)
		alpha_ids = [index for index in eachindex(records) if records[index].group == "alpha"]
		beta_ids = [index for index in eachindex(records) if records[index].group == "beta"]
		alpha_patterns = mine_eclat(encoded.transactions[alpha_ids], 2; max_len=2)
		beta_patterns = mine_eclat_bitvector(encoded.transactions[beta_ids], 2; max_len=2)
		alpha_supports = Dict(encoded.item_names[only(pattern.items)] => pattern.support for pattern in alpha_patterns if length(pattern.items) == 1)
		beta_supports = Dict(encoded.item_names[only(pattern.items)] => pattern.support for pattern in beta_patterns if length(pattern.items) == 1)
		@test alpha_supports["AAA"] == 10
		@test !haskey(beta_supports, "AAA")
		@test beta_supports["CCC"] == 10
		@test !haskey(alpha_supports, "CCC")
		@test !isempty(intersect(Set(keys(alpha_supports)), Set(keys(beta_supports))))

		invalid_path = joinpath(directory, "invalid.fasta")
		write(invalid_path, ">sp|BAD|bad Hemoglobin subunit alpha OS=Test GN=HBA1\nAC*D\n")
		@test_throws ArgumentError read_protein_fasta(invalid_path)
	end
end