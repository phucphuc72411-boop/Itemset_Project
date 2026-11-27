toy_transactions = [
	[1, 2, 3],
	[1, 2],
	[1, 3],
	[2, 3],
	[1, 2, 3],
]

function normalized_patterns(patterns)
	return Dict(Tuple(pattern.items) => pattern.support for pattern in patterns)
end

function read_reference_patterns(path)
	reference = Dict{Tuple{Vararg{Int}}, Int}()
	for line in eachline(path)
		occursin("#SUP:", line) || continue
		item_text, support_text = split(line, " #SUP: "; limit=2)
		items = Tuple(sort!(parse.(Int, split(item_text))))
		reference[items] = parse(Int, support_text)
	end
	return reference
end

@testset "Eclat vector-TID baseline" begin
	expected_at_two = Dict(
		(1,) => 4,
		(2,) => 4,
		(3,) => 4,
		(1, 2) => 3,
		(1, 3) => 3,
		(2, 3) => 3,
		(1, 2, 3) => 2,
	)
	@test normalized_patterns(mine_eclat(toy_transactions, 2)) == expected_at_two
	@test normalized_patterns(mine_eclat(toy_transactions, 2; max_len=2)) == Dict(
		key => support for (key, support) in expected_at_two if length(key) <= 2
	)
	@test normalized_patterns(mine_eclat_bitvector(toy_transactions, 2; max_len=2)) == Dict(
		key => support for (key, support) in expected_at_two if length(key) <= 2
	)

	expected_at_three = copy(expected_at_two)
	delete!(expected_at_three, (1, 2, 3))
	@test normalized_patterns(mine_eclat(toy_transactions, 3)) == expected_at_three
	@test isempty(mine_eclat(toy_transactions, 6))
	@test_throws ArgumentError mine_eclat(toy_transactions, 0)
	@test_throws ArgumentError mine_eclat(toy_transactions, 2; max_len=0)

	reference_path = joinpath(@__DIR__, "..", "data", "toy", "spmf_eclat_minsup2.txt")
	@test normalized_patterns(mine_eclat(toy_transactions, 2)) == read_reference_patterns(reference_path)
end

@testset "Eclat input normalization" begin
	duplicated_items = [[3, 1, 1, 2], [2, 1], [1, 3]]
	expected = Dict((1,) => 3, (2,) => 2, (3,) => 2, (1, 2) => 2, (1, 3) => 2)
	@test normalized_patterns(mine_eclat(duplicated_items, 2)) == expected
end

function brute_force_patterns(transactions, minsup)
	normalized = [Set(transaction) for transaction in transactions]
	all_items = sort!(unique!(Int[item for transaction in transactions for item in transaction]))
	expected = Dict{Tuple{Vararg{Int}}, Int}()

	for mask in 1:(2^length(all_items) - 1)
		candidate = Int[all_items[index] for index in eachindex(all_items) if !iszero(mask & (1 << (index - 1)))]
		support = count(transaction -> all(item in transaction for item in candidate), normalized)
		support >= minsup && (expected[Tuple(candidate)] = support)
	end
	return expected
end

small_databases = [
	([[1]], 1),
	([[1, 2], [1], [2]], 2),
	([[1, 2, 3], [1, 2], [2, 3], [1, 3]], 2),
	([[4, 4, 2], [2, 4], [4], [2, 4]], 3),
	([Int[], [3, 1], [1, 3], [2, 3], Int[]], 2),
]

@testset "Five small databases against brute-force oracle" begin
	for (transactions, minsup) in small_databases
		@test normalized_patterns(mine_eclat(transactions, minsup)) == brute_force_patterns(transactions, minsup)
		@test normalized_patterns(mine_eclat_bitvector(transactions, minsup)) == brute_force_patterns(transactions, minsup)
	end
end

@testset "SPMF transaction I/O" begin
	toy_path = joinpath(@__DIR__, "..", "data", "toy", "toy_transactions.txt")
	@test read_transactions(toy_path) == toy_transactions

	mktempdir() do directory
		input_path = joinpath(directory, "transactions.txt")
		output_path = joinpath(directory, "patterns.txt")
		open(input_path, "w") do input
			write(input, "1 2 2\n\n3 1\n")
		end
		@test read_transactions(input_path) == [[1, 2, 2], [3, 1]]

		patterns = mine_eclat(read_transactions(input_path), 1)
		write_patterns(output_path, patterns)
		output_lines = readlines(output_path)
		@test "1 2 #SUP: 1" in output_lines

		invalid_path = joinpath(directory, "invalid.txt")
		open(invalid_path, "w") do input
			write(input, "1 nope 3\n")
		end
		@test_throws ArgumentError read_transactions(invalid_path)
	end
end

@testset "Association-rule measures and minconf" begin
	patterns = mine_eclat(toy_transactions, 2)
	rules = association_rules(patterns, length(toy_transactions); minconf=0.7)
	rule_map = Dict((Tuple(rule.antecedent), Tuple(rule.consequent)) => rule for rule in rules)

	forward_rule = rule_map[((1,), (2,))]
	@test forward_rule.support_count == 3
	@test forward_rule.support ≈ 3 / 5
	@test forward_rule.confidence ≈ 3 / 4
	@test forward_rule.lift ≈ 15 / 16
	@test all(rule.confidence >= 0.7 for rule in rules)
	@test issorted([rule.lift for rule in rules]; rev=true)
	@test isempty(association_rules(patterns, length(toy_transactions); minconf=0.9))
	@test_throws ArgumentError association_rules(patterns, 0)
	@test_throws ArgumentError association_rules(patterns, 5; minconf=1.1)

	mktempdir() do directory
		output_path = joinpath(directory, "rules.txt")
		item_names = Dict(1 => "tea", 2 => "coffee", 3 => "milk")
		write_rules(output_path, rules; limit=1, item_names)
		@test length(readlines(output_path)) == 1
		@test occursin("#CONF:", read(output_path, String))
		@test occursin("tea", read(output_path, String))
	end

	@test length(EclatProject._rule_subsets(collect(1:10))) == 2^10 - 2
end
