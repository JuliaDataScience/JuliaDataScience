## Draw Options and Scales {#sec:aog_draw}

```julia (editor=false, output=false)
using AlgebraOfGraphics
using CairoMakie
using DataFramesMeta
using JDS: all_grades

df = @transform all_grades() :year = ["2020", "2020", "2020", "2020", "2021", "2021", "2021"]
```

So far we have passed only the layers to `draw`.
`draw` also takes options that configure the rest of the figure.
The keyword arguments `axis`, `figure` and `legend` each take a `NamedTuple` of attributes for the axes, the figure and the legend.
How the values of a mapping are shown, such as which color stands for which year, is set by the **scales**.
We pass them with the `scales` function as the second positional argument:

```julia (eval=false)
draw(plt, scales(...); axis=(; ...), figure=(; ...), legend=(; ...))
```

These options act on the whole figure.
The `visual` customizations of @sec:aog_custom change how a single layer is drawn.

We'll use the bar plot of @fig:aog_color, with `df`, the grades with a `:year` column from @sec:aog_layers_keyword:

```julia (output=false)
plt = data(df) *
    mapping(
        :name,
        :grade;
        color=:year,
        dodge=:year) *
    visual(BarPlot)
```

### Axis and Figure {#sec:aog_draw_axis}

The `axis` keyword argument passes its attributes to `Makie.jl`'s `Axis`,
and the `figure` keyword argument passes its attributes to `Figure` (@sec:datavisMakie_create_Figure).
`AlgebraOfGraphics.jl` adds a few attributes of its own to `figure`, such as `title` and `subtitle`, which are placed above all of the axes:

```julia (label="fig:aog_draw_axis", caption="`AlgebraOfGraphics.jl` bar plot with axis and figure options.")
draw(
    plt;
    axis=(;
        xlabel="Student",
        ylabel="Grade",
        limits=(nothing, (0, 10))),
    figure=(;
        size=(600, 400),
        title="Grades by Year",
        subtitle="Our students in 2020 and 2021"))
```

The labels set in `axis` replace the ones that `AlgebraOfGraphics.jl` takes from the column names.
`limits` takes the X- and Y-axis limits.
Here `nothing` leaves the X-axis as it is and `(0, 10)` makes the Y-axis cover the whole range of grades.

### Legend {#sec:aog_draw_legend}

The `legend` keyword argument passes its attributes to `Makie.jl`'s `Legend`, apart from a few that `AlgebraOfGraphics.jl` handles itself.
One of them is `position`, which places the legend on a side of the figure:

```julia (label="fig:aog_draw_legend", caption="`AlgebraOfGraphics.jl` bar plot with the legend at the bottom.")
draw(plt; legend=(; position=:bottom, titleposition=:left, framevisible=true))
```

At the top or the bottom, the legend entries are laid out horizontally.
`titleposition=:left` puts the title beside the entries and `framevisible=true` draws a frame around the legend.
To hide the legend, use `legend=(; show=false)`.

### Scales {#sec:aog_draw_scales}

Every mapping has a scale, which turns the values of a column into what we see, such as positions on an axis or colors.
The keyword arguments of `scales` name the scales: `X` and `Y` for the positional mappings and `Color` for `color`, for example.
Each one takes a `NamedTuple` of options.
With `palette` we choose the colors, and with `label` the title of the legend:

```julia (label="fig:aog_draw_palette", caption="`AlgebraOfGraphics.jl` bar plot with a custom color palette.")
draw(plt, scales(Color=(; palette=[:steelblue, :orange], label="Year")))
```

The colors are given to the years in order.
If the palette has fewer colors than there are years, the colors are repeated.

`AlgebraOfGraphics.jl` sorts the categories of a scale, so the students are in alphabetical order.
With `categories` we choose the order ourselves, and with the `value => label` pair syntax we give a category a new label.
Let's put the students in the order of the `all_grades` table and rename the years:

```julia (label="fig:aog_draw_categories", caption="`AlgebraOfGraphics.jl` bar plot with reordered and relabeled categories.")
draw(
    plt,
    scales(
        X=(; categories=["Sally", "Bob", "Alice", "Hank"]),
        Color=(; categories=["2020" => "First year", "2021" => "Second year"])))
```

`draw` has more keyword arguments, such as `facet` for the facets of @sec:aog_layouts, and the scales have more options.
See [`AlgebraOfGraphics.jl`'s documentation on `draw`](https://aog.makie.org/stable/reference/draw) for all of them.
