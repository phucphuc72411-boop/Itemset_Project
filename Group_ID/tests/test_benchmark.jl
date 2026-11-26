@testset "Vector and BitVector benchmark smoke check" begin
	transactions = [
		[1, 2, 4],
		[1, 2, 3],
		[1, 3, 4],
		[2, 3, 4],
		[1, 2, 3, 4],
	]
	vector_result = mine_eclat(transactions, 2)
	bitvector_result = mine_eclat_bitvector(transactions, 2)
	@test normalized_patterns(vector_result) == normalized_patterns(bitvector_result)

	vector_measurement = @timed mine_eclat(transactions, 2)
	bitvector_measurement = @timed mine_eclat_bitvector(transactions, 2)
	@test vector_measurement.time >= 0
	@test bitvector_measurement.time >= 0
	@test vector_measurement.bytes >= 0
	@test bitvector_measurement.bytes >= 0
end
