# Hemoglobin k-mer application data

The snapshot contains eight UniProtKB/Swiss-Prot (reviewed) mammalian hemoglobin records: three alpha chains and five beta chains, from human, cattle, wild yak, and mouse. The source records were retrieved on 2026-11-27 from the official UniProt REST FASTA endpoints:

- `https://rest.uniprot.org/uniprotkb/P69905.fasta`
- `https://rest.uniprot.org/uniprotkb/P01966.fasta`
- `https://rest.uniprot.org/uniprotkb/P01942.fasta`
- `https://rest.uniprot.org/uniprotkb/P68871.fasta`
- `https://rest.uniprot.org/uniprotkb/P02070.fasta`
- `https://rest.uniprot.org/uniprotkb/P02072.fasta`
- `https://rest.uniprot.org/uniprotkb/P02088.fasta`
- `https://rest.uniprot.org/uniprotkb/P02089.fasta`

Each FASTA record is one transaction. Each distinct contiguous k-mer of canonical amino acids (`ACDEFGHIKLMNPQRSTVWY`) is one item; repeated occurrences within one protein count once. Windows containing ambiguous residues (`B`, `X`, `Z`, `J`, `U`, or `O`) are skipped. The parser rejects other symbols. The application mines alpha and beta records separately, reports absolute support and within-group support ratio, and caps returned itemsets at length two to keep the highly conserved sequences computationally tractable. This is exploratory co-occurrence, not evidence of biochemical function or causality. Because the groups are small and unbalanced, support ratios are descriptive and must not be generalized to mammalian populations.

Run the application from `Group_ID/`:

```powershell
julia --project=. apps/protein_motifs.jl --k 3 --minsup 2 data/application/hemoglobin/hemoglobin_mammals.fasta results/hemoglobin_k3_minsup2
```

Outputs are `alpha_itemsets.tsv`, `beta_itemsets.tsv`, and `kmer_support_comparison.tsv`. `minsup` is an absolute protein count and is applied independently to each group. The snapshot is committed so tests and demonstrations need no network access. Re-fetch the accession endpoints to verify current UniProt annotations; record contents are pinned here for reproducibility.
Snapshot SHA-256: `B2601F310E8A83FB3596BE6523088F92BA14B90F95918D851C4BA835B4C6AB6F`.