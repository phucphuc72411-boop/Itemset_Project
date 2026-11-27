module EclatProject

include("structures.jl")
include("utils.jl")
include("algorithm/eclat.jl")
include("rules.jl")
include("protein.jl")

export AssociationRule, ItemsetSupport, ProteinSequence, association_rules, encode_protein_kmers, mine_eclat, mine_eclat_bitvector, protein_kmers, read_item_names, read_protein_fasta, read_transactions, write_patterns, write_rules

end
