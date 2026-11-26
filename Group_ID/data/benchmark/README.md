# Benchmark data

Source repository: [stephent9/Lab1_Frequent_Itemset_Mining](https://huggingface.co/datasets/stephent9/Lab1_Frequent_Itemset_Mining). Its dataset card states MIT and says the benchmark files are sourced from the SPMF Data Mining Library and FIMI Repository. Files are stored locally for experiments but excluded from Git by `.gitignore`; download them again from the source URL for a fresh checkout.

The parser validated these transaction counts and statistics:

| File | Transactions | Distinct items | Average width | SHA-256 |
|---|---:|---:|---:|---|
| `retail.txt` | 88,162 | 16,470 | 10.306 | `732C26DE19888CB570D3FBB97E47206A9B1C0CE064F85DC1403314BA38F04EAA` |
| `chess.txt` | 3,196 | 75 | 37.000 | `A12EA887DF58A396709430AF5BF0A9A32D1F6EBA8E7C13DD41F28B98572C5DB2` |
| `accidents.txt` | 340,183 | 468 | 33.808 | `8C2275550966E3CB4B6066F2BB168489A9566C500AF559FA3925F1B11D97F0CD` |
| `T10I4D100K.txt` | 100,000 | 870 | 10.102 | `949983F61AA976D1B774474FADD31C5F15775B24728A5E7C8B79801822AB3F89` |
| `mushroom.txt` | 8,416 | 119 | 23.000 | `3BC1159B06BAA231932810D1D58CBB958684BE88B6DAA8E3672F8D76C5F0EB98` |

**Mushroom discrepancy:** `itemset.md` lists 8,124 transactions, but this SPMF/FIMI mirror contains 8,416. Do not mix its results with the 8,124-transaction variant. The current benchmark plan uses the four datasets whose counts match the assignment; Mushroom is retained locally for investigation only.

Preprocessing: none beyond the project's parser, which ignores blank lines and the algorithm removes duplicate items within a transaction. The original transactions and order are retained; duplicate transactions remain distinct. All raw benchmark files are gitignored and must not be committed.
