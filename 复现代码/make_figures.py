from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd


ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "原文与数据包" / "原始数据与代码" / "数据" / "基准回归数据.dta"
RESULTS = ROOT / "复现结果" / "复现系数.csv"
FIGDIR = ROOT / "图表"
FIGDIR.mkdir(parents=True, exist_ok=True)

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 10,
    "axes.titlesize": 11,
    "axes.labelsize": 10,
    "figure.dpi": 160,
    "savefig.dpi": 300,
})


def load_results():
    result = pd.read_csv(RESULTS)
    result["b"] = pd.to_numeric(result["b"], errors="coerce")
    result["se"] = pd.to_numeric(result["se"], errors="coerce")
    return result


def figure_descriptive():
    df = pd.read_stata(DATA)
    fig, axes = plt.subplots(1, 2, figsize=(10.5, 4.1))

    axes[0].hist(df["Digital"], bins=30, color="#4878a8", edgecolor="white")
    axes[0].axvline(df["Digital"].mean(), color="#c44e52", linestyle="--", linewidth=1.5)
    axes[0].set_title("(a) Distribution of Digital transformation")
    axes[0].set_xlabel("Digital")
    axes[0].set_ylabel("Frequency")

    ranked = df[["Digital", "Invest"]].dropna().sort_values("Digital").reset_index(drop=True)
    ranked["bin"] = pd.qcut(ranked.index, 20, labels=False)
    grouped = ranked.groupby("bin", observed=True).agg(
        x=("Digital", "mean"),
        y=("Invest", "mean"),
        n=("Invest", "size"),
        sd=("Invest", "std"),
    )
    grouped["halfci"] = 1.96 * grouped["sd"] / np.sqrt(grouped["n"])

    axes[1].errorbar(
        grouped["x"], grouped["y"], yerr=grouped["halfci"],
        fmt="o", color="#4878a8", ecolor="#b7c9db", capsize=2,
        label="Binned means (95% CI)",
    )
    slope, intercept = np.polyfit(df["Digital"], df["Invest"], 1)
    xline = np.linspace(df["Digital"].min(), df["Digital"].max(), 200)
    axes[1].plot(xline, intercept + slope * xline, color="#c44e52", linewidth=1.7,
                 label=f"Raw fit: slope={slope:.4f}")
    axes[1].set_title(
        "(b) Digital transformation and outward-investment efficiency",
        fontsize=9.5,
    )
    axes[1].set_xlabel("Digital")
    axes[1].set_ylabel("Invest")
    axes[1].legend(frameon=False, loc="best")

    fig.tight_layout()
    fig.savefig(FIGDIR / "figure1_descriptive.png", bbox_inches="tight")
    plt.close(fig)


def figure_identification(paths, labels, title, filename):
    selected = []
    for path, label in zip(paths, labels):
        row = result[(result["table"] == path[0]) & (result["model"] == path[1])].iloc[0]
        selected.append((label, row["b"], row["se"]))

    labels_plot = [x[0] for x in selected]
    beta = np.array([x[1] for x in selected])
    se = np.array([x[2] for x in selected])
    y = np.arange(len(selected))

    fig, ax = plt.subplots(figsize=(7.2, 3.9))
    ax.errorbar(beta, y, xerr=1.96 * se, fmt="o", color="#274c77",
                ecolor="#8aa4c0", capsize=4, markersize=6)
    ax.axvline(0, color="#555555", linestyle="--", linewidth=1)
    ax.set_yticks(y, labels_plot)
    ax.invert_yaxis()
    ax.set_xlabel("Coefficient on Digital (95% CI)")
    ax.set_title(title)
    ax.grid(axis="x", alpha=0.25)
    fig.tight_layout()
    fig.savefig(FIGDIR / filename, bbox_inches="tight")
    plt.close(fig)


if __name__ == "__main__":
    result = load_results()
    figure_descriptive()
    figure_identification(
        [("table3", "M3"), ("table4", "IV"), ("table5", "M3")],
        ["OLS with controls + FE", "IV / 2SLS", "DID policy shock"],
        "Main identification results",
        "figure2_identification.png",
    )
    figure_identification(
        [
            ("table9", "SOE"),
            ("table9", "NonSOE"),
            ("table10", "Manufacturing"),
            ("table10", "NonManufacturing"),
            ("table10", "Overinvestment"),
            ("table10", "Underinvestment"),
            ("table10", "Greenfield"),
            ("table10", "CrossBorderMA"),
        ],
        [
            "State-owned",
            "Non-state-owned",
            "Manufacturing",
            "Non-manufacturing",
            "Overinvestment",
            "Underinvestment",
            "Greenfield",
            "Cross-border M&A",
        ],
        "Heterogeneity in the effect of digital transformation",
        "figure3_heterogeneity.png",
    )
