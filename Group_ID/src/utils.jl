function read_transactions(path::AbstractString)::Vector{Vector{Int}}
	transactions = Vector{Vector{Int}}()
	open(path, "r") do input
		for (line_number, line) in enumerate(eachline(input))
			tokens = split(strip(line))
			isempty(tokens) && continue

			transaction = Int[]
			for token in tokens
				item = tryparse(Int, token)
				isnothing(item) && throw(ArgumentError("item không phải số nguyên ở dòng $line_number: $token"))
				push!(transaction, item)
			end
			push!(transactions, transaction)
		end
	end
	return transactions
end

function write_patterns(path::AbstractString, patterns::AbstractVector{ItemsetSupport})
	open(path, "w") do output
		for pattern in patterns
			println(output, join(pattern.items, " "), " #SUP: ", pattern.support)
		end
	end
	return path
end

function read_item_names(path::AbstractString)::Dict{Int,String}
	item_names = Dict{Int,String}()
	open(path, "r") do input
		for (line_number, line) in enumerate(eachline(input))
			fields = split(line, '\t'; limit=2)
			length(fields) == 2 || throw(ArgumentError("dòng ánh xạ tên item không hợp lệ ở dòng $line_number"))
			item = tryparse(Int, fields[1])
			isnothing(item) && throw(ArgumentError("mã item không hợp lệ ở dòng $line_number"))
			haskey(item_names, item) && throw(ArgumentError("mã item bị trùng ở dòng $line_number"))
			item_names[item] = fields[2]
		end
	end
	return item_names
end
