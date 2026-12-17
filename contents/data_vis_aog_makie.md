## Makie.jl and AlgebraOfGraphics.jl {#sec:aog_makie}

```julia (editor=false, output=false)
using AlgebraOfGraphics
using CairoMakie
using DataFramesMeta
using JDS: all_grades
using Random: seed!

# The data from the earlier sections of this chapter.
df = @transform all_grades() :year = ["2020", "2020", "2020", "2020", "2021", "2021", "2021"]
seed!(123)
x = rand(1:5, 100)
y = x + rand(100) .* 2
synthetic_df = DataFrame(; x, y)
```

The axes, the figure, the legend and the scales of a single `AlgebraOfGraphics.jl` plot can be configured in `draw` (@sec:aog_draw).
Since `AlgebraOfGraphics.jl` is built on **`Makie.jl`**,
we can go further by interacting directly with `Makie.jl`, for example to build layouts that combine different plots.
`Makie.jl` layouts use `Figure`, `Axis` and other types (see @sec:makie_layouts).

You can instantiate a `Figure` and use the *mutating* `draw!` function to draw a layer into an existing `Figure` or `Axis`.
It is preferable to pass a `GridPosition`,
e.g. `fig[1, 1]`,
instead of an `Axis` because `draw!` can pass `Axis` attributes,
such as axis labels and axis tick labels,
to the underlying visualization.
If you pass an `Axis` to `draw!` these attributes need to be specified again as keyword arguments inside `Axis`:

```julia (eval=false)
fig = Figure()

# preferable
draw!(fig[1, 1], plt)

# avoid
ax = Axis(fig[1, 1])
draw!(ax, plt)
```

As an example, let's create an advanced layout by combining `Makie.jl` with `AlgebraOfGraphics.jl`.
We'll use visualizations that we have already covered in this chapter, with `df` from @sec:aog_layers_keyword and `synthetic_df` from @sec:aog_stats:

```julia (label="fig:aog_makie", caption="`AlgebraOfGraphics.jl` custom layout with `Makie.jl`.")
# Figure
fig = Figure()

# First Axis
plt_barplot = data(df) *
    mapping(
        :name,
        :grade;
        color=:year,
        dodge=:year) *
visual(BarPlot)
subfig1 = draw!(fig[1, 1], plt_barplot)

# Second Axis
plt_custom = data(synthetic_df) *
    mapping(:x, :y) *
    (
        visual(Scatter; color=:steelblue, marker=:cross)
        + (
            linear() *
                subvisual(:prediction; color=:red, linestyle=:dot, linewidth=5) *
                subvisual(:ci; color=:red)
        )
    )
subfig2 = draw!(fig[2, 1:2], plt_custom)

# Third Axis
plt_expectation = data(df) *
    mapping(:name, :grade) *
    expectation()
subfig3 = draw!(fig[1, 2], plt_expectation)

# Insert the legend
legend!(
    fig[end+1, 1:2],
    subfig1;
    orientation=:horizontal,
    tellheight=true
)

# Recover the Figure
fig
```

Here, we are instantiating a `Figure` called `fig`.
Then, we proceed by creating three layers that have the prefix `plt_`.
Each one of these is followed by a `draw!` with the desired `fig`'s `GridPosition` as the first positional argument followed by the `Layer` as the second argument.
Furthermore, we use `AlgebraOfGraphics.jl`'s `legend!` to add the legend to the visualization.
The way `legend!` works is by passing first the desired `fig`'s `GridPosition` for the placement of the legend,
and then the output of a `draw!` call that has the legend entries we want.
In our case, that is `subfig1`, the output of `draw!` for `plt_barplot`.
All of the `Legend`/`axislegend` keyword arguments (@sec:datavisMakie_create_Figure and @sec:makie_layouts) can be used in `legend!`.
Finally, as the last step, we return the Figure, `fig`, after it was mutated by all of the mutating "bang" functions,
e.g. `draw!` and `legend!`,
in order to render our visualization.

> **_NOTE:_**
> Don't forget to check [`AlgebraOfGraphics.jl` documentation](https://aog.makie.org) for additional examples.
