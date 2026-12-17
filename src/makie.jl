publication_theme() = merge(
    Theme(
        fontsize=16,
        Axis=(
            xlabelsize=20, xlabelpadding=-5,
            xgridstyle=:dash, ygridstyle=:dash,
            xtickalign=1, ytickalign=1,
            yticksize=10, xticksize=10,
            xlabel="x", ylabel="y",
        ),
        Legend=(framecolor=(:black, 0.5), backgroundcolor=(:white, 0.5)),
        Colorbar=(ticksize=16, tickalign=1, spinewidth=0.5),
    ),
    theme_latexfonts(),
)
