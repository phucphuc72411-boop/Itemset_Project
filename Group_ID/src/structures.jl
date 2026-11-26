const TidList = Vector{Int}
const Extension = Pair{Int, TidList}
const PrefixClass = Vector{Extension}

struct ItemsetSupport
	items::Vector{Int}
	support::Int
end
