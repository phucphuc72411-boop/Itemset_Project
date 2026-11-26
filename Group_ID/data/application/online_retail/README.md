# Market-basket application data

Source: UCI Machine Learning Repository, [Online Retail](https://archive.ics.uci.edu/dataset/352/online+retail), DOI `10.24432/C5BW33`, CC BY 4.0. It records online retail invoice lines and includes `InvoiceNo`, `StockCode`, `Description`, and `Quantity`. The original workbook and generated transaction/mapping files are not committed; `notebooks/demo.ipynb` downloads the source and regenerates them.

## Transaction definition

- One invoice (`InvoiceNo`) is one transaction.
- Drop rows missing invoice, stock code, description, or quantity.
- Drop invoice IDs beginning with `C` (cancellations) and rows with `Quantity <= 0` (returns/non-positive line quantities).
- A product appears at most once in an invoice, regardless of purchased quantity.
- Sort distinct StockCodes deterministically and assign integer item IDs from 1. For a StockCode with inconsistent descriptions, use its modal non-empty description; ties use pandas' stable sorted mode.
- Group remaining lines by invoice, sort IDs in each transaction, and retain only non-empty baskets.

Local preprocessing produced 20,136 invoice transactions and 3,925 item IDs. These counts differ from the row count in the source workbook because the application uses invoices as baskets and removes cancellations/non-positive quantities. The report must use transaction count after this preprocessing when interpreting absolute `minsup`.

Pilot application parameters: absolute `minsup=500`, inclusive support threshold, `minconf=0.3`. Eclat produced 231 frequent itemsets and 78 rules meeting minconf. The top-10 are saved in `results/online_retail_top10_minconf_0.3_minsup_500.txt`.

This is a pilot result, not a causal claim. Lift indicates co-occurrence relative to independence and does not prove that purchasing one product causes another purchase. Cite the UCI dataset and report the preprocessing and license attribution.
