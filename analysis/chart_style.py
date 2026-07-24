import matplotlib.pyplot as plt


plt.rcParams.update({

    "font.family": "DejaVu Sans",

    "figure.figsize": (10, 6),

    "figure.dpi": 150,

    "axes.titlesize": 14,

    "axes.labelsize": 11,

    "axes.grid": True,

    "grid.alpha": 0.3
})


PALETTE = [
    "#0072B2",
    "#E69F00",
    "#009E73",
    "#CC79A7",
    "#56B4E9"
]


def apply_style(ax, title, subtitle=None):

    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)

    ax.set_title(
        title,
        fontsize=14,
        pad=20
    )

    if subtitle:
        ax.text(
            0.5,
            1.02,
            subtitle,
            transform=ax.transAxes,
            ha="center",
            fontsize=10
        )

    ax.tick_params(
        labelsize=10
    )
