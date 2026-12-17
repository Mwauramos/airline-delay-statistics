"""Create README figures from the committed bootstrap and validation tables."""

from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd


ROOT = Path(__file__).resolve().parents[1]
TABLES = ROOT / "reports" / "tables"
OUTPUT = ROOT / "reports" / "visuals"
OUTPUT.mkdir(parents=True, exist_ok=True)

BLUE = "#276FBF"
ORANGE = "#E07A3F"
NAVY = "#17324D"
GRAY = "#697586"
plt.rcParams.update(
    {
        "font.family": "DejaVu Sans",
        "font.size": 11,
        "axes.titlesize": 15,
        "axes.titleweight": "bold",
        "axes.labelcolor": NAVY,
        "text.color": NAVY,
        "xtick.color": GRAY,
        "ytick.color": GRAY,
        "axes.spines.top": False,
        "axes.spines.right": False,
        "figure.facecolor": "white",
        "axes.facecolor": "white",
    }
)


def plot_airport_rates() -> None:
    rates = pd.read_csv(TABLES / "bootstrap_origin_rates.csv")
    rates["origin"] = pd.Categorical(rates.origin, ["EWR", "JFK", "LGA"], ordered=True)
    rates = rates.sort_values("origin")
    fig, ax = plt.subplots(figsize=(8.2, 4.8), constrained_layout=True)
    y = np.arange(len(rates))
    estimate = rates.estimate_pct.to_numpy()
    lower = estimate - rates.low_pct.to_numpy()
    upper = rates.high_pct.to_numpy() - estimate
    ax.errorbar(estimate, y, xerr=[lower, upper], fmt="o", markersize=8,
                color=BLUE, ecolor=BLUE, capsize=5, linewidth=2)
    ax.set_yticks(y, rates.origin.astype(str))
    ax.invert_yaxis()
    ax.set_ylim(len(rates) - 0.35, -0.65)
    ax.set_xlabel("Flights delayed at least 15 minutes (%)")
    ax.set_title("Departure delay rates by airport")
    ax.set_xlim(15, 29)
    ax.set_xticks(np.arange(15, 30, 2))
    ax.grid(axis="x", color="#E8EDF2", linewidth=1)
    ax.set_axisbelow(True)
    for yy, value in zip(y, estimate):
        ax.annotate(f"{value:.1f}%", (value, yy), xytext=(0, 13),
                    textcoords="offset points", ha="center", va="bottom",
                    fontweight="bold", color=NAVY)
    fig.text(0.01, -0.02,
             "95% percentile intervals from 2,000 date-cluster bootstrap replicates (seed 2026).",
             fontsize=9, color=GRAY)
    fig.savefig(OUTPUT / "airport_delay_rates_bootstrap.png", dpi=200, bbox_inches="tight")
    plt.close(fig)


def plot_airport_differences() -> None:
    pairs = pd.read_csv(TABLES / "bootstrap_origin_differences.csv")
    fig, ax = plt.subplots(figsize=(8.2, 4.8), constrained_layout=True)
    y = np.arange(len(pairs))
    estimate = pairs.estimate_pp.to_numpy()
    lower = estimate - pairs.low_pp.to_numpy()
    upper = pairs.high_pp.to_numpy() - estimate
    ax.axvline(0, color=GRAY, linewidth=1.2, linestyle="--")
    ax.errorbar(estimate, y, xerr=[lower, upper], fmt="o", markersize=8,
                color=ORANGE, ecolor=ORANGE, capsize=5, linewidth=2)
    ax.set_yticks(y, pairs.contrast)
    ax.invert_yaxis()
    ax.set_ylim(len(pairs) - 0.35, -0.65)
    ax.set_xlabel("Difference in delay rate (percentage points)")
    ax.set_title("Paired airport rate differences")
    ax.grid(axis="x", color="#E8EDF2", linewidth=1)
    ax.set_axisbelow(True)
    for yy, value in zip(y, estimate):
        ax.annotate(f"{value:+.2f}", (value, yy), xytext=(0, 13),
                    textcoords="offset points", ha="center", va="bottom",
                    fontweight="bold", color=NAVY)
    fig.text(0.01, -0.02,
             "Negative values mean the first airport listed had a lower rate. 95% paired date-cluster bootstrap intervals.",
             fontsize=9, color=GRAY)
    fig.savefig(OUTPUT / "airport_rate_differences_bootstrap.png", dpi=200, bbox_inches="tight")
    plt.close(fig)


def plot_validation() -> None:
    validation = pd.read_csv(TABLES / "validation_by_date_fold.csv")
    fig, axes = plt.subplots(1, 2, figsize=(10, 4.8), constrained_layout=True)
    folds = validation.fold.astype(str).to_numpy()
    x = np.arange(len(validation))
    width = 0.34
    axes[0].bar(x - width / 2, validation.auc_full, width,
                label="Full model", color=BLUE)
    axes[0].bar(x + width / 2, validation.auc_schedule_only, width,
                label="Schedule only", color="#A9C5E5")
    axes[0].set_title("AUC (higher is better)")
    axes[0].set_ylim(0.62, 0.75)
    axes[0].set_xticks(x, folds)
    axes[0].set_xlabel("Held-out date fold")
    axes[0].set_ylabel("AUC")
    axes[1].bar(x - width / 2, validation.brier_full, width,
                label="Full model", color=BLUE)
    axes[1].bar(x + width / 2, validation.brier_schedule_only, width,
                label="Schedule only", color="#A9C5E5")
    axes[1].set_title("Brier score (lower is better)")
    axes[1].set_ylim(0.13, 0.19)
    axes[1].set_xticks(x, folds)
    axes[1].set_xlabel("Held-out date fold")
    axes[1].set_ylabel("Brier score")
    for ax in axes:
        ax.grid(axis="y", color="#E8EDF2", linewidth=1)
        ax.set_axisbelow(True)
    axes[1].legend(frameon=False, loc="upper right")
    fig.suptitle("Date-held-out validation by fold", fontsize=15,
                 fontweight="bold", color=NAVY)
    fig.text(0.01, -0.03,
             "Each calendar date was assigned wholly to one fold.",
             fontsize=9, color=GRAY)
    fig.savefig(OUTPUT / "date_held_out_validation.png", dpi=200, bbox_inches="tight")
    plt.close(fig)


if __name__ == "__main__":
    plot_airport_rates()
    plot_airport_differences()
    plot_validation()
    print(f"Saved README figures to {OUTPUT}")
