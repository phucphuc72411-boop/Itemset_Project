module EclatProject

include("structures.jl")
include("utils.jl")
include("algorithm/eclat.jl")
include("rules.jl")

export AssociationRule, ItemsetSupport, association_rules, mine_eclat, mine_eclat_bitvector, read_item_names, read_transactions, write_patterns, write_rules

end
