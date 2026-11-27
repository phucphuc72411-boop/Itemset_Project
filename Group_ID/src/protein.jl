struct ProteinSequence
	accession::String
	group::String
	organism::String
	sequence::String
end

const _CANONICAL_AMINO_ACIDS = Set("ACDEFGHIKLMNPQRSTVWY")
const _VALID_FASTA_AMINO_ACIDS = union(_CANONICAL_AMINO_ACIDS, Set("BXZJUO"))

function _normalize_protein_sequence(sequence::AbstractString)
	normalized = uppercase(replace(sequence, r"\s+" => ""))
	all(residue -> residue in _VALID_FASTA_AMINO_ACIDS, normalized) ||
		throw(ArgumentError("protein sequence contains an invalid amino-acid symbol"))
	return normalized
end

function _fasta_record(header::AbstractString, raw_sequence::String, line_number::Int)
	fields = split(header[2:end]; limit=2)
	 isempty(fields) && throw(ArgumentError("empty FASTA header at line $line_number"))
	identifier_parts = split(first(fields), '|')
	accession = length(identifier_parts) >= 2 ? identifier_parts[2] : first(identifier_parts)
	description = length(fields) == 2 ? fields[2] : ""
	group = if occursin(r"hemoglobin subunit alpha|GN=HBA"i, header)
		"alpha"
	elseif occursin(r"hemoglobin subunit beta|GN=HBB|GN=Hbb-b"i, header)
		"beta"
	else
		throw(ArgumentError("FASTA record is not a recognized hemoglobin alpha/beta sequence at line $line_number"))
	end
	organism_match = match(r"\bOS=(.+?)(?=\s+(?:OX|GN|PE|SV)=|$)", header)
	organism = isnothing(organism_match) ? "unknown" : strip(organism_match.captures[1])
	sequence = _normalize_protein_sequence(raw_sequence)
	isempty(sequence) && throw(ArgumentError("empty protein sequence at line $line_number"))
	return ProteinSequence(accession, group, organism, sequence)
end

function read_protein_fasta(path::AbstractString)::Vector{ProteinSequence}
	records = ProteinSequence[]
	header = nothing
	header_line = 0
	sequence_buffer = IOBuffer()
	open(path, "r") do input
		for (line_number, raw_line) in enumerate(eachline(input))
			line = strip(raw_line)
			isempty(line) && continue
			if startswith(line, '>')
				if !isnothing(header)
					push!(records, _fasta_record(header, String(take!(sequence_buffer)), header_line))
				end
				header = line
				header_line = line_number
			else
				isnothing(header) && throw(ArgumentError("sequence data before FASTA header at line $line_number"))
				write(sequence_buffer, line)
			end
		end
	end
	if !isnothing(header)
		push!(records, _fasta_record(header, String(take!(sequence_buffer)), header_line))
	end
	isempty(records) && throw(ArgumentError("FASTA file contains no protein records"))
	length(unique(record.accession for record in records)) == length(records) ||
		throw(ArgumentError("FASTA file contains duplicate accessions"))
	return records
end

function protein_kmers(sequence::AbstractString, k::Integer)::Vector{String}
	k > 0 || throw(ArgumentError("k must be a positive integer"))
	normalized = _normalize_protein_sequence(sequence)
	residues = collect(normalized)
	k > length(residues) && return String[]
	kmers = Set{String}()
	for start in 1:(length(residues) - k + 1)
		window = @view residues[start:(start + k - 1)]
		all(residue -> residue in _CANONICAL_AMINO_ACIDS, window) || continue
		push!(kmers, String(window))
	end
	return sort!(collect(kmers))
end

function encode_protein_kmers(records::AbstractVector{ProteinSequence}, k::Integer)
	k > 0 || throw(ArgumentError("k must be a positive integer"))
	per_protein = [protein_kmers(record.sequence, k) for record in records]
	kmer_names = sort!(unique!(String[kmer for kmers in per_protein for kmer in kmers]))
	item_ids = Dict(kmer => item for (item, kmer) in enumerate(kmer_names))
	transactions = [sort!(Int[item_ids[kmer] for kmer in kmers]) for kmers in per_protein]
	item_names = Dict(item => kmer for (item, kmer) in enumerate(kmer_names))
	return (transactions=transactions, item_names=item_names)
end