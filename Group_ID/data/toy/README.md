# Toy data and reference output

`toy_transactions.txt` contains five transactions. At absolute `minsup = 2`, SPMF Eclat v2.65 (from the official SPMF v2.69 release JAR) was run with `30%`, which maps to the absolute threshold 2 on five transactions. Its result is saved in `spmf_eclat_minsup2.txt`.

The project CLI output was normalized and compared itemset-by-itemset and support-by-support with SPMF: 7/7 itemsets matched, with 0 mismatches. The full assignment still requires comparing on the benchmark datasets; this fixture only verifies the toy case and boundary semantics.
