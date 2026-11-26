struct AssociationRule
    antecedent::Vector{Int}
    consequent::Vector{Int}
    support_count::Int
    support::Float64
    confidence::Float64
    lift::Float64
end

function _collect_rule_subsets!(
    subsets::Vector{Vector{Int}},
    current::Vector{Int},
    items::Vector{Int},
    index::Int,
)
    if index > length(items)
        if !isempty(current) && length(current) < length(items)
            push!(subsets, copy(current))
        end
        return nothing
    end

    _collect_rule_subsets!(subsets, current, items, index + 1)
    push!(current, items[index])
    _collect_rule_subsets!(subsets, current, items, index + 1)
    pop!(current)
    return nothing
end

function _rule_subsets(items::Vector{Int})
    subsets = Vector{Vector{Int}}()
    _collect_rule_subsets!(subsets, Int[], items, 1)
    return subsets
end

function _rule_less(left::AssociationRule, right::AssociationRule)
    left.lift == right.lift || return left.lift > right.lift
    left.confidence == right.confidence || return left.confidence > right.confidence
    left.support_count == right.support_count || return left.support_count > right.support_count
    left.antecedent == right.antecedent || return isless(Tuple(left.antecedent), Tuple(right.antecedent))
    return isless(Tuple(left.consequent), Tuple(right.consequent))
end

"""
    association_rules(patterns, transaction_count; minconf=0.5)

Generate all rules `A => B` from frequent itemsets where A and B are nonempty,
disjoint, and A union B is frequent. `minconf` is inclusive and must be in [0, 1].
The result is sorted by descending lift with deterministic tie-breaks.
"""
function association_rules(
    patterns::AbstractVector{ItemsetSupport},
    transaction_count::Integer;
    minconf::Real=0.5,
)
    transaction_count > 0 || throw(ArgumentError("transaction_count must be positive"))
    0 <= minconf <= 1 || throw(ArgumentError("minconf must be between 0 and 1"))

    supports = Dict(Tuple(pattern.items) => pattern.support for pattern in patterns)
    rules = AssociationRule[]
    total = Int(transaction_count)

    for pattern in patterns
        length(pattern.items) >= 2 || continue
        full_itemset = Tuple(pattern.items)
        full_support = pattern.support
        for antecedent in _rule_subsets(pattern.items)
            consequent = Int[item for item in pattern.items if !(item in antecedent)]
            antecedent_support = get(supports, Tuple(antecedent), 0)
            consequent_support = get(supports, Tuple(consequent), 0)
            antecedent_support > 0 || throw(ArgumentError("missing support for rule antecedent"))
            consequent_support > 0 || throw(ArgumentError("missing support for rule consequent"))

            confidence = full_support / antecedent_support
            confidence >= minconf || continue
            support = full_support / total
            lift = confidence / (consequent_support / total)
            push!(rules, AssociationRule(antecedent, consequent, full_support, support, confidence, lift))
        end
    end

    sort!(rules; lt=_rule_less)
    return rules
end

function _format_rule_items(items::Vector{Int}, item_names::AbstractDict{Int,<:AbstractString})
	return join((haskey(item_names, item) ? "$(item)=$(item_names[item])" : string(item) for item in items), " + ")
end

function write_rules(
	path::AbstractString,
	rules::AbstractVector{AssociationRule};
	limit::Integer=10,
	item_names::AbstractDict{Int,<:AbstractString}=Dict{Int,String}(),
)
    limit >= 0 || throw(ArgumentError("limit must be nonnegative"))
    open(path, "w") do output
        for rule in Iterators.take(rules, limit)
            antecedent = _format_rule_items(rule.antecedent, item_names)
            consequent = _format_rule_items(rule.consequent, item_names)
            println(output, antecedent, " => ", consequent,
                " #SUP: ", rule.support_count,
                " #CONF: ", round(rule.confidence; digits=6),
                " #LIFT: ", round(rule.lift; digits=6))
        end
    end
    return path
end