## Create Plot Figure {#sec:datavisMakie_create_Figure}

```julia (editor=false, output=false)
using CairoMakie
using Random: seed!
```

The basic container object in Makie is `Figure`, a canvas where we can add objects like `Axis`, `Colorbar`, `Legend`, etc.

For `Figure`, we have attributes like `backgroundcolor`, `size`, `font` and `fontsize` as well as the `figure_padding` which changes the amount of space around the figure content, see the colored area in @fig:fig.
It can take one number for all sides, or a tuple of four numbers for left, right, bottom and top.
The following subsections add the components one at a time.

### Figure

```julia (label="fig:fig", caption="Figure canvas.", width="60%")
function figure_canvas()
    fig = Figure(;
        figure_padding=(5,5,10,10),
        backgroundcolor=:snow2,
        size=(600,400),
        )
end
figure_canvas() # hide
```

### Figure + Axis

`Axis` has many more attributes, such as `backgroundcolor`, `xgridcolor` and `title`.
For a full list, type `?Axis` in the REPL.

```julia (label="fig:fig_axis", caption="Figure and Axis.", width="60%")
function figure_axis()
    fig = Figure(;
        figure_padding=(5,5,10,10),
        backgroundcolor=:snow2,
        size=(600,400),
        )
    ax = Axis(fig[1,1];
        xlabel="x",
        ylabel="y",
        title="Title",
        )
    fig
end
figure_axis() # hide
```

You can hide decorations and axis spines with:

> - `hidedecorations!(ax; kwargs...)`
> - `hidexdecorations!(ax; kwargs...)`
> - `hideydecorations!(ax; kwargs...)`
> - `hidespines!(ax; kwargs...)`

Remember, we can always ask for help to see what kind of arguments we can use.
In the REPL, type `?hidespines!`; in code, use the `@doc` macro, e.g.,

```julia
@doc hidespines!
```

Alternatively, for decorations

```julia
@doc hidedecorations!
```

For elements that **you don't want to hide**, pass `false`, e.g., `hideydecorations!(ax; ticks=false, grid=false)`.

Setting `limits` at once or independently for each axis is done by calling

> - `limits!(ax, l, r, b, t)`, where `l` is left, `r` right, `b` bottom, and `t` top.
>
> You can also do `ylims!(low, high)` or `xlims!(low, high)`, and leave one side open with `ylims!(low=0)` or `xlims!(high=1)`.

### Figure + Axis + plot

Now, we add a plotting function into our new Axis:

```julia (label="fig:fig_axis_plot", caption="Figure, Axis and plot.", width="60%")
function figure_axis_plot()
    fig = Figure(;
        figure_padding=(5,5,10,10),
        backgroundcolor=:snow2,
        size=(600,400),
        )
    ax = Axis(fig[1,1];
        xlabel="x",
        ylabel="y",
        title="Title",
        )
    lines!(ax, 0.5:0.2:3pi, x -> cos(x)/x;
        color=:black,
        linewidth=2,
        linestyle=:dash,
        )
    fig
end
figure_axis_plot() # hide
```

This example already uses many of the attributes you will typically need.
When a plot shows more than one function, it also needs a legend, so that readers can tell the curves apart.

### Figure + Axis + plot + axislegend

So, let's add a second plot with a mutating function and a legend with `axislegend`.
This will collect all the `labels` you might have passed to your plotting functions and by default will be located in the right top position.
Here we ask for that position explicitly with `position=:rt`, where `:rt` means `right` and `top`; see @fig:plot_legend:


```julia (label="fig:plot_legend", caption="Figure, Axis, plot and legend.", width="60%")
function figure_axis_plot_leg()
    fig = Figure(;
        figure_padding=(5,5,10,10),
        backgroundcolor=:snow2,
        size=(600,400),
        )
    ax = Axis(fig[1,1];
        xlabel="x",
        ylabel="y",
        title="Title",
        xgridstyle=:dash,
        ygridstyle=:dash,
        )
    lines!(ax, 0.5:0.2:3pi, x -> cos(x)/x;
        linewidth=2,
        linestyle=:solid,
        label = "cos(x)/x",
        )
    scatterlines!(ax, 0.5:0.2:3pi, x -> -cos(x)/x;
        color=:black,
        linewidth=2,
        linestyle=:dash,
         label = "-cos(x)/x",
        )
    axislegend("legend"; position=:rt)
    fig
end
figure_axis_plot_leg() # hide
```

Other positions are also available by combining *left(l), center(c), right(r)* and *bottom(b), center(c), top(t)*.
For instance, for left top, use `:lt`.

However, having to write this much code just for two lines is cumbersome.
So, if you plan on doing a lot of plots with the same general aesthetics, then setting a theme will be better.
We can do this with `set_theme!()` as follows:

```julia (output=false)
set_theme!(;
    size=(600,400),
    backgroundcolor=(:mistyrose, 0.1),
    fontsize=16,
    Axis=(;
        xlabel="x",
        ylabel="y",
        title="Title",
        xgridstyle=:dash,
        ygridstyle=:dash,
        ),
    Legend=(;
        backgroundcolor=(:grey, 0.1),
        framecolor=:orangered,
        ),
    )
```

Plotting the previous figure should take the new default settings defined by `set_theme!(kwargs)`:

```julia (label="fig:setTheme", caption="Example of `set_theme!`.", width="60%")
function fig_theme()
    fig = Figure()
    ax = Axis(fig[1,1])
    lines!(ax, 0.5:0.2:3pi, x -> cos(x)/x;
        linewidth=2,
        linestyle=:dash,
        label = "cos(x)/x",
        )
    scatterlines!(ax, 0.5:0.2:3pi, x -> -cos(x)/x;
        color=:black,
        linewidth=2,
        linestyle=:dash,
        label = "-cos(x)/x",
        )
    axislegend("legend"; position=:rt)
    fig
end
fig_theme() # hide
```

Calling `set_theme!()` without arguments resets Makie to its default settings:

```julia (output=false)
set_theme!()
```
For more on `themes` please go to @sec:themes.

### Figure + Axis + plot + Legend + Colorbar

Before moving on into the next section, it's worthwhile to see an example where an array of attributes is passed at once to a plotting function.
For this example, we will use the `scatter` plotting function to do a bubble plot.

The data for this could be an array with 100 rows and 3 columns, which we generated at random from a normal distribution.
Here, the first column could be the positions in the `x` axis, the second one the positions in `y` and the third one an intrinsic associated value for each point.
The latter could be represented in a plot by a different `color` or with a different marker size. In a bubble plot we can do both.

```julia
using Random: seed!
seed!(28)
xyz = randn(100, 3)
xyz[1:4, :]
```

Next, the corresponding plot can be seen in @fig:bubble:

```julia (label="fig:bubble", caption="Bubble plot.", width="60%")
function fig_bubbles(xyz)
    fig = Figure(size=(600,400))
    ax = Axis(fig[1,1]; aspect = DataAspect())
    pltobj = scatter!(ax, xyz[:, 1], xyz[:, 2];
        color=xyz[:, 3],
        label="Bubbles",
        colormap=:plasma,
        markersize=15 * abs.(xyz[:, 3]),
        )
    limits!(ax, -3, 3, -3, 3)
    Legend(fig[1, 2], ax, valign=:top)
    Colorbar(fig[1, 2], pltobj, height=Relative(3/4))
    fig
end
fig_bubbles(xyz) # hide
```

where we create the `Figure` and the `Axis` ourselves and keep the plot object `pltobj`, so that we can add a `Legend` and a `Colorbar` next to the axis.
We will discuss layout options in more detail in @sec:makie_layouts.

We have seen some basic but still interesting examples to show how to use `Makie.jl` and by now you might be wondering: what else can we do?
