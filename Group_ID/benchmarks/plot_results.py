from pathlib import Path
import sys

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd


PROJECT_ROOT = Path(__file__).resolve().parents[1]
RESULTS_DIR = PROJECT_ROOT / "results"
FIGURES_DIR = PROJECT_ROOT / "docs" / "figures"
DATASETS = ("retail", "chess", "accidents", "T10I4D100K")
LABELS = {
    "retail": "Retail (thưa)",
    "chess": "Chess (dày)",
    "accidents": "Accidents (dày)",
    "T10I4D100K": "T10I4D100K (thưa)",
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
                label="BitVector" if variant == "bitvector" else "Vector TID",
            )
        if include_spmf:
            reference = spmf[spmf["dataset"].str.lower() == dataset.lower()].sort_values("minsup", ascending=False)
            axis.plot(
                reference["minsup"],
                reference["spmf_elapsed_ms"] / 1000,
                marker="x",
                linestyle="--",
                color="#444444",
                label="SPMF tham chiếu",
            )
        axis.set_title(LABELS[dataset])
        axis.set_xlabel("minsup tuyệt đối (số giao dịch)")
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
                label=f"{'BitVector' if variant == 'bitvector' else 'Vector TID'}: RSS đỉnh tiến trình",
            )
        reference = spmf[spmf["dataset"].str.lower() == dataset.lower()].sort_values("minsup", ascending=False)
        axis.plot(
            reference["minsup"],
            reference["spmf_reported_memory_mb"],
            marker="x",
            linestyle="--",
            color="#444444",
            label="Bộ nhớ do SPMF báo",
        )
        axis.set_title(LABELS[dataset])
        axis.set_xlabel("minsup tuyệt đối (số giao dịch)")
        axis.set_ylabel("Bộ nhớ (MiB/MB theo nguồn báo cáo)")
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
        label = "BitVector" if variant == "bitvector" else "Vector TID"
        axis.plot(series["transactions"], series["elapsed_seconds"], marker="o", color=COLORS[variant], label=label)
    axis.set_xlabel("Số giao dịch Retail được lấy mẫu")
    axis.set_ylabel("Thời gian trung vị (giây)")
    axis.set_title("Khả năng mở rộng trên Retail (seed 2026)")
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
        label = "BitVector" if variant == "bitvector" else "Vector TID"
        axis.plot(series["average_transaction_width"], series["elapsed_seconds"], marker="o", color=COLORS[variant], label=label)
    axis.set_xlabel("Độ rộng trung bình của giao dịch (item)")
    axis.set_ylabel("Thời gian trung vị (giây)")
    axis.set_title("Ảnh hưởng của độ rộng giao dịch (seed 2026)")
    axis.grid(alpha=0.22)
    axis.legend(frameon=False)
    figure.savefig(FIGURES_DIR / "transaction_width.png", dpi=180)
    plt.close(figure)


def main():
    sys.stdout.reconfigure(encoding="utf-8")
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
        "Thời gian trung vị (giây)",
        "runtime_by_minsup.png",
        include_spmf=True,
    )
    plot_benchmark_ladder(summary, spmf, "frequent_itemsets", "Số itemset phổ biến", "output_by_minsup.png")
    plot_memory(summary, spmf)
    plot_scalability()
    plot_transaction_width()
    print(f"Đã tạo 5 biểu đồ trong {FIGURES_DIR}")


if __name__ == "__main__":
    main()