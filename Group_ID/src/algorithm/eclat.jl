function _intersect_sorted(left::TidList, right::TidList)::TidList
	intersection = Int[]
	sizehint!(intersection, min(length(left), length(right)))
	left_index = 1
	right_index = 1

	@inbounds while left_index <= length(left) && right_index <= length(right)
		left_tid = left[left_index]
		right_tid = right[right_index]

		if left_tid == right_tid
			push!(intersection, left_tid)
			left_index += 1
			right_index += 1
		elseif left_tid < right_tid
			left_index += 1
		else
			right_index += 1
		end
	end

	return intersection
end

_intersect_tidsets(left::TidList, right::TidList) = _intersect_sorted(left, right)
_intersect_tidsets(left::BitVector, right::BitVector) = left .& right
_tid_support(tids::TidList) = length(tids)
_tid_support(tids::BitVector) = count(identity, tids)

function _mine_prefix_class!(
	output::Vector{ItemsetSupport},
	prefix::Vector{Int},
	prefix_class::AbstractVector{<:Pair{Int,T}},
	minsup::Int,
	max_len::Int,
) where {T<:AbstractVector}
	for extension_index in eachindex(prefix_class)
		item, tids = prefix_class[extension_index]
		itemset = copy(prefix)
		push!(itemset, item)
		push!(output, ItemsetSupport(itemset, _tid_support(tids)))
		length(itemset) >= max_len && continue

		child_class = Pair{Int,T}[]
		for later_index in (extension_index + 1):length(prefix_class)
			later_item, later_tids = prefix_class[later_index]
			child_tids = _intersect_tidsets(tids, later_tids)
			if _tid_support(child_tids) >= minsup
				push!(child_class, later_item => child_tids)
			end
		end

		if !isempty(child_class)
			_mine_prefix_class!(output, itemset, child_class, minsup, max_len)
		end
	end
	return nothing
end

function _lexicographically_less(left::Vector{Int}, right::Vector{Int})::Bool
	common_length = min(length(left), length(right))
	for index in 1:common_length
		left[index] == right[index] || return left[index] < right[index]
	end
	return length(left) < length(right)
end

function _mine_vertical(vertical::Dict{Int,T}, minsup::Int, max_len::Int) where {T<:AbstractVector}
	initial_class = Pair{Int,T}[]
	for item in sort!(collect(keys(vertical)))
		tids = vertical[item]
		if _tid_support(tids) >= minsup
			push!(initial_class, item => tids)
		end
	end

	output = ItemsetSupport[]
	_mine_prefix_class!(output, Int[], initial_class, minsup, max_len)
	sort!(output; lt=(left, right) -> _lexicographically_less(left.items, right.items))
	return output
end

"""
	mine_eclat(transactions, minsup)

Mine frequent itemsets using sorted vector TID-lists, prefix classes, and
bottom-up extension. `minsup` is an absolute positive transaction count, and
itemsets with support equal to the threshold are included. `max_len` optionally
limits the number of items in each returned itemset.
"""
function mine_eclat(
	transactions::AbstractVector{<:AbstractVector{<:Integer}},
	minsup::Integer,
	; max_len::Integer=typemax(Int),
)
	minsup > 0 || throw(ArgumentError("minsup must be a positive transaction count"))
	max_len > 0 || throw(ArgumentError("max_len must be a positive itemset length"))
	minsup > length(transactions) && return ItemsetSupport[]
	threshold = Int(minsup)
	maximum_length = Int(max_len)

	vertical = Dict{Int, TidList}()
	for (transaction_id, transaction) in enumerate(transactions)
		normalized_items = sort!(unique!(Int[item for item in transaction]))
		for item in normalized_items
			push!(get!(vertical, item, Int[]), transaction_id)
		end
	end

	return _mine_vertical(vertical, threshold, maximum_length)
end

"""
	mine_eclat_bitvector(transactions, minsup)

Mine the same frequent itemsets as `mine_eclat`, storing each TID set as a
BitVector. This variant exists for measured comparison with the vector baseline.
"""
function mine_eclat_bitvector(
	transactions::AbstractVector{<:AbstractVector{<:Integer}},
	minsup::Integer,
	; max_len::Integer=typemax(Int),
)
	minsup > 0 || throw(ArgumentError("minsup must be a positive transaction count"))
	max_len > 0 || throw(ArgumentError("max_len must be a positive itemset length"))
	minsup > length(transactions) && return ItemsetSupport[]
	threshold = Int(minsup)
	maximum_length = Int(max_len)
	vertical = Dict{Int,BitVector}()

	for (transaction_id, transaction) in enumerate(transactions)
		for item in unique(transaction)
			mask = get!(vertical, Int(item)) do
				falses(length(transactions))
			end
			mask[transaction_id] = true
		end
	end

	return _mine_vertical(vertical, threshold, maximum_length)
end
