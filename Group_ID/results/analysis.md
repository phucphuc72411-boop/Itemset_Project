# Measured results notes

## Correctness

`spmf_correctness.csv` records the full 4-dataset × 5-threshold matrix. All 20 configurations matched itemsets and support exactly (0 mismatches). Output item IDs are sorted before comparison because SPMF may print itemsets in a different internal order.

## Output growth and representation trade-off

As absolute `minsup` decreases, frequent-itemset output grows in every benchmark ladder: Retail 45 to 135, Chess 622 to 8,227, Accidents 31 to 529, and T10I4D100K 10 to 60. Median timing/allocation/RSS values are in each `*_summary.csv`.

On sparse Retail and T10I4D100K, sorted vector TID lists are generally faster and allocate less than BitVector. On dense Chess and Accidents, BitVector is substantially faster and allocates less. This supports a data-density-dependent choice; it does not support a universal claim that bitsets are always superior.

Representative median times (vector / BitVector):

| Dataset | Highest tested minsup | Lowest tested minsup | Interpretation |
|---|---:|---:|---|
| Retail | 0.0571 / 0.2535 s at 2,000 | 0.0895 / 0.2613 s at 1,000 | Vector is about 3-4x faster on this sparse input. |
| Chess | 0.0139 / 0.00315 s at 2,877 | 0.2154 / 0.00421 s at 2,557 | BitVector is about 4-51x faster as output grows on dense input. |
| Accidents | 0.604 / 0.571 s at 306,165 | 3.112 / 0.572 s at 238,128 | BitVector gains from near parity to about 5.4x faster at the lower threshold. |
| T10I4D100K | 0.0402 / 0.0742 s at 5,000 | 0.1104 / 0.1577 s at 3,000 | Vector remains faster on this sparse synthetic input. |

These are machine-specific measurements; inspect all repeats in `*_variants.csv` and medians in `*_summary.csv` before drawing conclusions.

SPMF-reported time/memory is recorded separately in `spmf_correctness.csv`. Accidents shows notably high SPMF memory in this environment (about 1.28 to 3.79 GB across selected thresholds); these figures are the SPMF/JVM's own report and must not be conflated with Julia process peak RSS.

## Scalability protocol

`retail_scalability.csv` uses a seeded random permutation (`seed=2026`) and nested transaction samples of 10%, 25%, 50%, 75%, and 100%. For each subset, absolute `minsup = ceil(0.10 * subset_transaction_count)`. This keeps the support fraction fixed while the application convention and CLI continue to use an absolute transaction count. The table stores both the absolute count and seed. Vector median time grows from about 4.1 ms at 8,817 transactions to about 58.4 ms at 88,162; BitVector grows from about 9.8 ms to about 255 ms on this sparse dataset.

## Width experiment

`run_width_experiment.jl` keeps 20,000 transactions, 1,000 possible items, and absolute `minsup=200` fixed, while generating transaction widths 10, 20, 40, and 80 from deterministic seeds derived from 2026. Results are in `transaction_width.csv`. Median vector time rises from about 0.28 s at width 10 to 7.93 s at width 80; BitVector is about 0.18 s at width 10 and 0.70 s at width 80. Output count changes from 513 to 1,000 by width 20, then stays at 1,000, so width 20/40/80 comparisons hold output size constant while intersection input size grows. Interpret both runtime and output size.

## Follow-on optimization directions

1. Add an adaptive tidset representation chosen from measured density/size. Use vector intersections for sparse tidsets and BitVector intersections for dense/long tidsets; determine the switch point empirically per machine and verify exact parity.
2. Reduce allocation in the BitVector path by reusing intersection buffers or introducing a carefully managed bit-vector pool. Accidents shows materially lower allocated bytes for BitVector than vector, but total allocations still grow with transactions and recursion.
3. For sparse data, evaluate galloping intersection when tidset lengths differ substantially; retain the current two-pointer intersection as a baseline and compare with the same correctness fixture.

These are next experiments, not implemented claims.

## Basket-rule pilot

The UCI Online Retail application uses 20,136 invoice baskets after its documented filters. With absolute `minsup=500` and inclusive `minconf=0.3`, Eclat produced 231 frequent itemsets and 78 rules. The saved top-10 includes Regency tea cup/saucer products; highest observed lift is about 18.55. Explain as co-purchase association, not causation.

## Protein k-mer application

`data/application/hemoglobin/hemoglobin_mammals.fasta` pins eight reviewed UniProtKB/Swiss-Prot records (3 alpha and 5 beta) from human, cattle, wild yak, and mouse. The snapshot SHA-256 is recorded in its README. Each protein is a transaction and each distinct canonical trimer is an item; ambiguous-residue windows are skipped. At `k=3`, `minsup=2` per group, and maximum itemset length 2, the run produced 448 unique trimers, 6,779 alpha itemsets, and 15,402 beta itemsets. Outputs are in `hemoglobin_k3_minsup2/`.

Some group-discriminating trimers include `AAW` (alpha 3/3, beta 0/5) and `AHG` (alpha 0/3, beta 5/5). These are descriptive of this small, unbalanced accession snapshot only. The support ratios are not population estimates and k-mer co-occurrence does not establish biochemical function or causality. The pair limit avoids enumerating the exponentially many subsets formed by highly conserved sequences; the Eclat API remains unlimited by default for other uses.
