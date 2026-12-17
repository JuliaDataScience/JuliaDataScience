## Plot Customizations {#sec:aog_custom}

```julia (editor=false, output=false)
using AlgebraOfGraphics
using CairoMakie
using DataFrames
using Random: seed!

# The data from the Statistical Visualizations section.
seed!(123)
x = rand(1:5, 100)
y = x + rand(100) .* 2
synthetic_df = DataFrame(; x, y)
```

Apart from mappings inside a `mapping` layer,
you can **customize `AlgebraOfGraphics.jl` visualizations inside the `visual` transformation layers**.

For example the `linear` statistical transformation plot of `synthetic_df` from @sec:aog_stats can be customized both with the marker objects in the scatter plot and with the line object in the linear trend plot.
We can customize anything that `Makie.jl`'s plotting types support inside `visual`:

```julia (label="fig:aog_custom_visual", caption="`AlgebraOfGraphics.jl` customized scatter plot with linear trend estimation.")
blue = visual(Scatter; color=:steelblue, marker=:cross)
red = linear() *
    subvisual(:prediction; color=:red, linestyle=:dot, linewidth=5) *
    subvisual(:ci; color=:red)
plt = data(synthetic_df) * mapping(:x, :y) * (blue + red)
draw(plt)
```

As you can see we are adding the following keyword arguments to the `visual(Scatter)` transformation layer:

- `color`: a `Symbol` for a steel blue color, `:steelblue`
- `marker`: a `Symbol` for a vertical cross marker type, `:cross`

The `linear` transformation creates two layers, labeled `:prediction` (the trend line) and `:ci` (the confidence band).
With `subvisual` we style each of them separately, because a line and a band accept different attributes:

- `:prediction` line: `color=:red`, `linestyle=:dot`, `linewidth=5`
- `:ci` band: `color=:red`, which comes out semi-transparent because `linear` gives the band an `alpha` of 0.15

You can use as many customizations as you want in your plot.
To change the axes, the figure, the legend or the colors given to a mapping, we pass options to `draw` (@sec:aog_draw).
