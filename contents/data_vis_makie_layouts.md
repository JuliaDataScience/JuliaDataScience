## Layouts {#sec:makie_layouts}

```julia (editor=false, output=false)
using CairoMakie
using Random: seed!
```


A complete _canvas/layout_ is defined by `Figure`, which can be filled with content after creation.
We will start with a simple arrangement of one `Axis`, one `Legend` and one `Colorbar`.
For this task we can think of the canvas as an arrangement of rows and columns, and index a `Figure` much like a regular `Array`/`Matrix`.
The `Axis` content will be in _row 1, column 1_, i.e. `fig[1, 1]`, the `Colorbar` in _row 1, column 2_, namely `fig[1, 2]`,
and the `Legend` in _row 2_ and across _columns 1 and 2_, namely `fig[2, 1:2]`.

```julia (label="fig:first_layout", caption="First Layout.")
function first_layout()
    seed!(123)
    x, y, z = randn(6), randn(6), randn(6)
    fig = Figure(size=(600, 400), backgroundcolor=:snow2)
    ax = Axis(fig[1, 1], backgroundcolor=:white)
    pltobj = scatter!(ax, x, y; color=z, label="scatters")
    lines!(ax, x, 1.1y; label="line")
    Legend(fig[2, 1:2], ax, "labels", orientation=:horizontal)
    Colorbar(fig[1, 2], pltobj, label="colorbar")
    fig
end
first_layout() # hide
```

This does look good already, but it could be better.
We could fix spacing problems using the following keywords and methods:

- `figure_padding=(left, right, bottom, top)`
- `padding=(left, right, bottom, top)`

Taking into account the actual size for a `Legend` or `Colorbar` is done by

> - `tellheight=true` or `false`
> - `tellwidth=true` or `false`
>
> _Setting these to `true` will take into account the actual size (height or width) for a `Legend` or `Colorbar`_.
> Consequently, things will be resized accordingly.

The space between columns and rows is specified as

> - `colgap!(fig.layout, col, separation)`
> - `rowgap!(fig.layout, row, separation)`
>
> _Column gap_ (`colgap!`), if `col` is given then the gap is set between column `col` and column `col + 1`; otherwise all column gaps are set.
>_Row gap_ (`rowgap!`), if `row` is given then the gap is set between row `row` and row `row + 1`; otherwise all row gaps are set.

Also, we will see how to put content into the **protrusions**, _i.e._ the space around an axis reserved for its title, tick labels and axis labels.
We do this by plotting into `fig[i, j, protrusion]` where _`protrusion`_ can be `Left()`, `Right()`, `Bottom()` and `Top()`, or for each corner `TopLeft()`, `TopRight()`, `BottomRight()`, `BottomLeft()`.
See below how these options are being used:

```julia (label="fig:first_layout_fixed", caption="First Layout Fixed.")
function first_layout_fixed()
    seed!(123)
    x, y, z = randn(6), randn(6), randn(6)
    fig = Figure(figure_padding=(0, 3, 5, 2), size=(600, 400),
        backgroundcolor=:snow2)
    ax = Axis(fig[1, 1], xlabel=L"x", ylabel=L"y",
        title="Layout example", backgroundcolor=:white)
    pltobj = scatter!(ax, x, y; color=z, label="scatters")
    lines!(ax, x, 1.1y; label="line")
    Legend(fig[2, 1:2], ax, "Labels", orientation=:horizontal,
        tellheight=true, titleposition=:left)
    Colorbar(fig[1, 2], pltobj, label="colorbar")
    # additional aesthetics
    Box(fig[1, 1, Right()], color=(:snow4, 0.35))
    Label(fig[1, 1, Right()], "protrusion", fontsize=18,
        rotation=pi / 2, padding=(3, 3, 3, 3))
    Label(fig[1, 1, TopLeft()], "(a)", fontsize=18, padding=(0, 3, 8, 0))
    colgap!(fig.layout, 5)
    rowgap!(fig.layout, 5)
    fig
end
first_layout_fixed() # hide
```

Here, having the label `(a)` in the `TopLeft()` is probably not necessary; this will only make sense for more than one plot. Also, note the use of `padding`, which allows more fine control over its position.

For our next example let's keep using the previous tools and some more to create a richer and more complex figure.

Having the same limits across different plots can be done via your `Axis` with:

> - `linkaxes!`, `linkyaxes!` and `linkxaxes!`
>
> This could be useful when shared axes are desired.
> Another way of getting shared axes is by setting the same `limits!`.

Now, the example:

```julia (label="fig:complex_layout_double_axis", caption="Complex layout double axis.")
function complex_layout_double_axis()
    seed!(123)
    x = range(0, 1, 10)
    y = range(0, 1, 10)
    z = rand(10, 10)
    fig = Figure(size=(700, 400),
        backgroundcolor=:snow2
        )
    ax1 = Axis(fig, xlabel=L"x", ylabel=L"y")
    ax2 = Axis(fig, xlabel=L"x")
    heatmap!(ax1, x, y, z; colorrange=(0, 1))
    series!(ax2, abs.(z[1:4, :]);
        labels=["lab $i" for i = 1:4], color=:Set1_4)
    hm = scatter!(10x, y; color=z[1, :], label="dots", colorrange=(0, 1))
    hideydecorations!(ax2, ticks=false, grid=false)
    linkyaxes!(ax1, ax2)
    #layout
    fig[1, 1] = ax1
    fig[1, 2] = ax2
    Label(fig[1, 1, TopLeft()], "(a)", fontsize=18, padding=(0, 6, 8, 0))
    Label(fig[1, 2, TopLeft()], "(b)", fontsize=18, padding=(0, 6, 8, 0))
    Colorbar(fig[2, 1:2], hm, label="colorbar",
        vertical=false, flipaxis=false
        )
    Legend(fig[1, 3], ax2, "Legend")
    colgap!(fig.layout, 5)
    rowgap!(fig.layout, 5)
    fig
end
complex_layout_double_axis() # hide
```

So, now our `Colorbar` is horizontal and the bar ticks are in the lower part.
This is done by setting `vertical=false` and `flipaxis=false`.
Additionally, note that we can create several `Axis`, `Colorbar` and `Legend` objects first, and then afterwards build the layout (`fig[1, 1] = ax1`).

Another common layout is a grid of squares for heatmaps:

```julia (label="fig:squares_layout", caption="Squares layout.")
function squares_layout()
    seed!(123)
    letters = reshape(collect('a':'d'), (2, 2))
    fig = Figure(size=(600, 400), fontsize=14, font="CMU Serif",
        backgroundcolor=:snow2)
    axs = [Axis(fig[i, j], aspect=DataAspect()) for i = 1:2, j = 1:2]
    hms = [heatmap!(axs[i, j], randn(10, 10), colorrange=(-2, 2))
           for i = 1:2, j = 1:2]
    Colorbar(fig[1:2, 3], hms[1], label="colorbar")
    [Label(fig[i, j, TopLeft()], "($(letters[i, j]))", fontsize=16,
        padding=(-2, 0, -20, 0)) for i = 1:2, j = 1:2]
    colgap!(fig.layout, 5)
    rowgap!(fig.layout, 5)
    fig
end
squares_layout() # hide
```

where all labels are in the **protrusions** and each `Axis` has a `DataAspect()` ratio.
The `Colorbar` is located in the third column and expands from row 1 up to row 2.

The next case uses the so-called `Mixed()` **alignmode**, which is especially useful when dealing with large empty spaces between `Axis` due to long tick labels.
Also, the `Dates` module from Julia's standard library will be needed for this example.

```julia
using Dates
```

```julia (label="fig:mixed_mode_layout", caption="Mixed mode layout.")
function mixed_mode_layout()
    seed!(123)
    longlabels = ["$(today() - Day(1))", "$(today())", "$(today() + Day(1))"]
    fig = Figure(size=(600, 400), fontsize=12,
        backgroundcolor=:snow2)
    ax1 = Axis(fig[1, 1], xlabel="x", alignmode=Mixed(bottom=0))
    ax2 = Axis(fig[1, 2], xticklabelrotation=π/2, alignmode=Mixed(bottom=0),
        xticks=([1, 5, 10], longlabels))
    ax3 = Axis(fig[2, 1:2])
    ax4 = Axis(fig[3, 1:2])
    axs = [ax1, ax2, ax3, ax4]
    [lines!(ax, 1:10, rand(10)) for ax in axs]
    hidexdecorations!(ax3; ticks=false, grid=false)
    Box(fig[2:3, 1:2, Right()], color=(:snow4, 0.35))
    Label(fig[2:3, 1:2, Right()], "protrusion", rotation=π/2, fontsize=14,
        padding=(3, 3, 3, 3))
    Label(fig[1, 1:2, Top()], "Mixed alignmode", fontsize=16,
        padding=(0, 0, 15, 0))
    colsize!(fig.layout, 1, Auto(2))
    rowsize!(fig.layout, 2, Auto(0.5))
    rowsize!(fig.layout, 3, Auto(0.5))
    rowgap!(fig.layout, 1, 15)
    rowgap!(fig.layout, 2, 0)
    colgap!(fig.layout, 5)
    fig
end
mixed_mode_layout() # hide
```

Here, the argument `alignmode=Mixed(bottom=0)` makes the tick labels and the axis label at the bottom count as part of each `Axis`, with no extra padding below them.
The panel on the left, whose labels are short, then extends downward and fills the space that would otherwise stay empty next to the long tick labels of the panel on the right.

Also, see how `colsize!` and `rowsize!` are being used for different columns and rows.
You could also put a number instead of `Auto()`, but then that row or column gets a fixed size.
And, additionally, one could also give a `height` or `width` when defining the `Axis`, as in `Axis(fig, height=50)` which will be fixed as well.

### Nested `Axis` (_Subplots_)

It is also possible to define a set of `Axis` (_subplots_) explicitly, and use it to build a main figure with several rows and columns.
For instance, the following is a "complicated" arrangement of `Axis`:

```julia (output=false)
function nested_sub_plot!(f)
    backgroundcolor = rand(resample_cmap(:Pastel1_6, 6, alpha=0.25))
    ax1 = Axis(f[1, 1]; backgroundcolor)
    ax2 = Axis(f[1, 2]; backgroundcolor)
    ax3 = Axis(f[2, 1:2]; backgroundcolor)
    ax4 = Axis(f[1:2, 3]; backgroundcolor)
    return (ax1, ax2, ax3, ax4)
end
```

Calling it several times builds a more complex figure:

```julia (label="fig:main_figure", caption="Main figure.")
function main_figure()
    seed!(123) # hide
    fig = Figure()
    Axis(fig[1, 1])
    nested_sub_plot!(fig[1, 2])
    nested_sub_plot!(fig[1, 3])
    nested_sub_plot!(fig[2, 1:3])
    fig
end
main_figure() # hide
```

Note that different subplot functions can be called here.
Also, each call to `nested_sub_plot!` puts its four `Axis` in a nested layout of its own.
So, if you need to do some `rowgap!` or `colsize!` operations, you will need to apply them to each of those layouts separately.
You get the layout at a position with `content`, as in `content(fig[1, 2])`.
Applied to `fig.layout`, the same operations only arrange the groups.

For grouped `Axis` (_subplots_) we can use `GridLayout()` which, then, could be used to compose a more complicated `Figure`.

### Nested GridLayout

By using `GridLayout()` we can group subplots, allowing more freedom to build complex figures.
Here, using our previous `nested_sub_plot!` we define three sub-groups and one normal `Axis`:

```julia (label="fig:nested_Grid_Layouts", caption="Nested Grid Layouts.")
function nested_Grid_Layouts()
    seed!(123) # hide
    fig = Figure(backgroundcolor=RGBf(0.96, 0.96, 0.96))
    ga = fig[1, 1] = GridLayout()
    gb = fig[1, 2] = GridLayout()
    gc = fig[1, 3] = GridLayout()
    gd = fig[2, 1:3] = GridLayout()
    gA = Axis(ga[1, 1])
    nested_sub_plot!(gb)
    axsc = nested_sub_plot!(gc)
    nested_sub_plot!(gd)
    hidedecorations!.(axsc, grid=false, ticks=false)
    colgap!(gc, 5)
    rowgap!(gc, 5)
    rowsize!(fig.layout, 2, Auto(0.5))
    colsize!(fig.layout, 1, Auto(0.5))
    fig
end
nested_Grid_Layouts() # hide
```

Now, using `rowgap!` or `colsize!` over each group is possible and `rowsize!` and `colsize!` can also be applied to the set of `GridLayout()`s.

### Inset Plots

Here, we show two possible ways of doing `inset` plots by initially defining auxiliary functions.
`Makie.jl`'s documentation also has a tutorial on [creating an inset plot](https://docs.makie.org/stable/tutorials/inset-plot-tutorial.html).
The first one is by doing a `BBox`, which lives in the whole `Figure` space:

```julia (output=false)
function add_box_inset(fig; backgroundcolor=:snow2,
    left=100, right=250, bottom=200, top=300)
    # https://discourse.julialang.org/t/makie-inset-axes-and-their-drawing-order/60987 # hide
    inset_box = Axis(fig, bbox=BBox(left, right, bottom, top),
        xticklabelsize=12, yticklabelsize=12, backgroundcolor=backgroundcolor)
    translate!(inset_box.scene, 0, 0, 10)  # bring content upfront
    return inset_box
end
```

Then, the `inset` is easily done, as in:

```julia (label="fig:figure_box_inset", caption="Figure box inset.")
function figure_box_inset()
    fig = Figure(size=(600, 400))
    ax = Axis(fig[1, 1], backgroundcolor=:white)
    inset_ax1 = add_box_inset(fig; backgroundcolor=:snow2,
        left=100, right=250, bottom=200, top=300)
    inset_ax2 = add_box_inset(fig; backgroundcolor=(:white, 0.85),
        left=500, right=580, bottom=100, top=200)
    lines!(ax, 1:10)
    lines!(inset_ax1, 1:10)
    scatter!(inset_ax2, 1:10, color=:black)
    fig
end
figure_box_inset() # hide
```

where the `BBox` dimensions are given in pixels of the `Figure`, so the inset does not move or resize with the `Axis`.
Note that an inset can also lie outside the `Axis`.
The other approach is to place a new `Axis` at a position `fig[i, j]` and set its `width`, `height`, `halign` and `valign`.
We do that in the following function:

```julia (output=false)
function add_axis_inset(pos; backgroundcolor=:snow2,
    halign, valign, width=Relative(0.5),height=Relative(0.35),
    alignmode=Mixed(left=5, right=5))
    inset_box = Axis(pos; width, height, halign, valign, alignmode,
        xticklabelsize=12, yticklabelsize=12, backgroundcolor=backgroundcolor)
    # bring content upfront
    translate!(inset_box.scene, 0, 0, 10)
    return inset_box
end
```

In the following example, the inset `Axis` with the light gray background would be rescaled if the total figure size changed.
The _insets_ are bound by the `Axis` positioning.

```julia (label="fig:figure_axis_inset", caption="Figure axis inset.")
function figure_axis_inset()
    fig = Figure(size=(600, 400))
    ax = Axis(fig[1, 1], backgroundcolor=:white)
    inset_ax1 = add_axis_inset(fig[1, 1]; backgroundcolor=:snow2,
        halign=:left, valign=:center,
        width=Relative(0.3), height=Relative(0.35),
        alignmode=Mixed(left=5, right=5, bottom=15))
    inset_ax2 = add_axis_inset(fig[1, 1]; backgroundcolor=(:white, 0.85),
        halign=:right, valign=:center,
        width=Relative(0.25), height=Relative(0.3))
    lines!(ax, 1:10)
    lines!(inset_ax1, 1:10)
    scatter!(inset_ax2, 1:10, color=:black)
    fig
end
figure_axis_inset() # hide
```

And this should cover the most common layout cases in Makie.
Now, let's do some nice 3D examples, some of which you can turn with the mouse (@sec:glmakie).
