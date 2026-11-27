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

Sinh các luật `A => B` từ itemset phổ biến, trong đó A và B không rỗng, không giao
nhau và hợp của chúng phổ biến. `minconf` được tính gồm cả biên và phải thuộc [0, 1].
Kết quả sắp theo lift giảm dần, với quy tắc phá hòa xác định.
"""
function association_rules(
    patterns::AbstractVector{ItemsetSupport},
    transaction_count::Integer;
    minconf::Real=0.5,
)
    transaction_count > 0 || throw(ArgumentError("transaction_count phải là số giao dịch dương"))
    0 <= minconf <= 1 || throw(ArgumentError("minconf phải nằm trong khoảng 0 đến 1"))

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
            antecedent_support > 0 || throw(ArgumentError("thiếu support của vế tiền đề"))
            consequent_support > 0 || throw(ArgumentError("thiếu support của vế hệ quả"))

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
    limit >= 0 || throw(ArgumentError("limit phải không âm"))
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