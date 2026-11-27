from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd


PROJECT_ROOT = Path(__file__).resolve().parents[1]
RESULTS_DIR = PROJECT_ROOT / "results"
FIGURES_DIR = PROJECT_ROOT / "docs" / "figures"
DATASETS = ("retail", "chess", "accidents", "T10I4D100K")
LABELS = {
    "retail": "Retail",
    "chess": "Chess",
    "accidents": "Accidents",
    "T10I4D100K": "T10I4D100K",
}
COLORS = {"vector": "#176B87", "bitvector": "#D97732"}


def plot_benchmark_ladder(summary, spmf, value_column, ylabel, filename, include_spmf=False):
    figure, axes = plt.subplots(2, 2, figsize=(11, 7.5), constrained_layout=True)
    for axis, dataset in zip(axes.flat, DATASETS):
        rows = summary[summary["dataset"].str.replace(".txt", "", regex=False).str.lower() == dataset.lower()]
        for variant in ("vector", "bitvector"):
            series = rows[rows["variant"] == variant].sort_values("minsup", ascending=False)
            axis.plot(
                series["minsup"],
                series[value_column],
                marker="o",
                color=COLORS[variant],
                label=variant.capitalize(),
            )
        if include_spmf:
            reference = spmf[spmf["dataset"].str.lower() == dataset.lower()].sort_values("minsup", ascending=False)
            axis.plot(
                reference["minsup"],
                reference["spmf_elapsed_ms"] / 1000,
                marker="x",
                linestyle="--",
                color="#444444",
                label="SPMF",
            )
        axis.set_title(LABELS[dataset])
        axis.set_xlabel("Absolute minsup (transactions)")
        axis.set_ylabel(ylabel)
        axis.grid(alpha=0.22)
        axis.legend(frameon=False)
    figure.savefig(FIGURES_DIR / filename, dpi=180)
    plt.close(figure)


def plot_memory(summary, spmf):
    figure, axes = plt.subplots(2, 2, figsize=(11, 7.5), constrained_layout=True)
    for axis, dataset in zip(axes.flat, DATASETS):
        rows = summary[summary["dataset"].str.replace(".txt", "", regex=False).str.lower() == dataset.lower()]
        for variant in ("vector", "bitvector"):
            series = rows[rows["variant"] == variant].sort_values("minsup", ascending=False)
            axis.plot(
                series["minsup"],
                series["median_process_peak_rss_bytes"] / (1024**2),
                marker="o",
                color=COLORS[variant],
                label=f"{variant.capitalize()} process peak RSS",
            )
        reference = spmf[spmf["dataset"].str.lower() == dataset.lower()].sort_values("minsup", ascending=False)
        axis.plot(
            reference["minsup"],
            reference["spmf_reported_memory_mb"],
            marker="x",
            linestyle="--",
            color="#444444",
            label="SPMF-reported memory",
        )
        axis.set_title(LABELS[dataset])
        axis.set_xlabel("Absolute minsup (transactions)")
        axis.set_ylabel("Memory (MiB / MB as reported)")
        axis.grid(alpha=0.22)
        axis.legend(frameon=False, fontsize=8)
    figure.savefig(FIGURES_DIR / "memory_by_minsup.png", dpi=180)
    plt.close(figure)


def plot_scalability():
    raw = pd.read_csv(RESULTS_DIR / "retail_scalability.csv")
    medians = raw.groupby(["variant", "subset_percent", "transactions"], as_index=False)["elapsed_seconds"].median()
    figure, axis = plt.subplots(figsize=(7, 4.5), constrained_layout=True)
    for variant in ("vector", "bitvector"):
        series = medians[medians["variant"] == variant].sort_values("transactions")
        axis.plot(series["transactions"], series["elapsed_seconds"], marker="o", color=COLORS[variant], label=variant.capitalize())
    axis.set_xlabel("Transactions in sampled Retail database")
    axis.set_ylabel("Median runtime (s)")
    axis.set_title("Retail scalability (seed 2026)")
    axis.grid(alpha=0.22)
    axis.legend(frameon=False)
    figure.savefig(FIGURES_DIR / "retail_scalability.png", dpi=180)
    plt.close(figure)


def plot_transaction_width():
    raw = pd.read_csv(RESULTS_DIR / "transaction_width.csv")
    medians = raw.groupby(["variant", "average_transaction_width"], as_index=False)["elapsed_seconds"].median()
    figure, axis = plt.subplots(figsize=(7, 4.5), constrained_layout=True)
    for variant in ("vector", "bitvector"):
        series = medians[medians["variant"] == variant].sort_values("average_transaction_width")
        axis.plot(series["average_transaction_width"], series["elapsed_seconds"], marker="o", color=COLORS[variant], label=variant.capitalize())
    axis.set_xlabel("Average transaction width (items)")
    axis.set_ylabel("Median runtime (s)")
    axis.set_title("Effect of transaction width (seed 2026)")
    axis.grid(alpha=0.22)
    axis.legend(frameon=False)
    figure.savefig(FIGURES_DIR / "transaction_width.png", dpi=180)
    plt.close(figure)


def main():
    FIGURES_DIR.mkdir(parents=True, exist_ok=True)
    summary = pd.concat(
        [pd.read_csv(RESULTS_DIR / f"{dataset}_summary.csv") for dataset in DATASETS],
        ignore_index=True,
    )
    spmf = pd.read_csv(RESULTS_DIR / "spmf_correctness.csv")
    plot_benchmark_ladder(
        summary,
        spmf,
        "median_elapsed_seconds",
        "Median runtime (s)",
        "runtime_by_minsup.png",
        include_spmf=True,
    )
    plot_benchmark_ladder(summary, spmf, "frequent_itemsets", "Frequent itemsets", "output_by_minsup.png")
    plot_memory(summary, spmf)
    plot_scalability()
    plot_transaction_width()
    print(f"Generated 5 figures in {FIGURES_DIR}")


if __name__ == "__main__":
    main()