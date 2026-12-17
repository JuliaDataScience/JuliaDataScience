## Themes {#sec:themes}

```julia (editor=false, output=false)
using CairoMakie
import Makie
import Random
CairoMakie.activate!()
Random.seed!(123)
```

There are several ways to affect the general appearance of your plots.
You can use a [predefined theme](https://docs.makie.org/stable/explanations/theming/predefined_themes.html) or your own custom theme.
For example, use the predefined dark theme via `with_theme(your_plot_function, theme_dark())`.
You can also build your own with `Theme(kwargs)`, or update the one that is active with `update_theme!(kwargs)`.

You can also do `set_theme!(theme; kwargs...)` to change the current default theme to `theme` and override or add attributes given by `kwargs`.
If you do this and want to reset all previous settings just do `set_theme!()` with no arguments.
See the following examples, where we prepared a `demo_figure` that shows most of the attributes a theme changes.

Our `demo_figure` plotting function looks as follows:

```julia (output=false)
function demo_figure()
    Random.seed!(123) # hide
    # contourf
    x=y= range(-2.3, 2.3, length=100)
    z=-2x .* exp.(-x .^ 2 .- (y') .^ 2)
    # density
    μσpairs=[[4,2],[2,0.5],[-1,2],[0.25,1],[-4, 2],[8, 1.5]]
    # lines
    xs=range(0, 4π, 100)
    ys=[sin.(xs),cos.(xs),-sin.(xs),-cos.(xs),0.5cos.(xs),-0.5cos.(xs)]
    labs=["sin(x)","cos(x)","-sin(x)","-cos(x)","cos(x)/2","-cos(x)/2"]
    # figure
    fig = Figure(figure_padding=(10,15,5,35),
        size = (900,600), fontsize = 20)
    ax1 = Axis(fig[1,1]; xlabel="x", ylabel="y")
    ax2 = Axis(fig[1,2]; xlabel="x", ylabel="pdf")
    ax3 = Axis(fig[2,1:2]; xlabel="x", ylabel="y")
    obj = contourf!(ax1, x,y,z; levels=30)
    Colorbar(fig[1,1, Top()], obj;
        vertical=false,
        tellheight=false,
        tellwidth=false,
        valign=:top
        )
    for μσ in μσpairs
        density!(ax2, μσ[1] .+ μσ[2] .* randn(1000);
            label="$(μσ[1]),$(μσ[2])")
    end
    Legend(fig[1,2, Top()], ax2;
        orientation=:horizontal,
        nbanks=2,
        backgroundcolor =:transparent,
        tellheight=false,
        valign=:center,
        )
    limits!(ax2, -10,15,0,1)
    [lines!(ax3, xs, y, label = "$(labs[i])") for (i,y) in enumerate(ys)]
    limits!(ax3, 0,4π,-1,1)
    Legend(fig[2,1:2, Top()], ax3, orientation=:horizontal)
    fig
    Makie.colorbuffer(fig.scene) # hide
end
```

We used several keyword arguments for `Axis`, `Legend` and `Colorbar`;
please play with them and see how they work.

`Makie.jl` comes with six predefined themes:

> - `theme_dark()`
> - `theme_black()`
> - `theme_ggplot2()`
> - `theme_minimal()`
> - `theme_light()`
> - `theme_latexfonts()`

```julia (editor=false, label="fig:makie_themes", caption="Predefined themes.", width="100%")
function themes_gallery()
    fig = Figure(size=(1200, 1650))
    aximg = [Axis(fig[i,j], aspect = DataAspect()) for i in 1:4 for j in 1:2]
    img = demo_figure()
    image!(aximg[1], rotr90(img), interpolate=false)
    aximg[1].title="demo_figure()"
    imgb = with_theme(demo_figure, theme_light())
    image!(aximg[2], rotr90(imgb), interpolate=false)
    aximg[2].title="with_theme(demo_figure, theme_light())"
    imgb = with_theme(demo_figure, theme_minimal())
    image!(aximg[3], rotr90(imgb), interpolate=false)
    aximg[3].title="with_theme(demo_figure, theme_minimal())"
    imgb = with_theme(demo_figure, theme_ggplot2())
    image!(aximg[4], rotr90(imgb), interpolate=false)
    aximg[4].title="with_theme(demo_figure, theme_ggplot2())"
    imgb = with_theme(demo_figure, theme_dark())
    image!(aximg[5], rotr90(imgb), interpolate=false)
    aximg[5].title="with_theme(demo_figure, theme_dark())"
    imgb = with_theme(demo_figure, theme_black())
    image!(aximg[6], rotr90(imgb), interpolate=false)
    aximg[6].title="with_theme(demo_figure, theme_black())"
    imgb = with_theme(demo_figure, theme_latexfonts())
    image!(aximg[7], rotr90(imgb), interpolate=false)
    aximg[7].title="with_theme(demo_figure, theme_latexfonts())"
    hidedecorations!.(aximg)
    hidespines!.(aximg)
    rowgap!(fig.layout,0)
    colgap!(fig.layout,10)
    fig
end
themes_gallery()
```

You can also define a custom `Theme` and apply it with `with_theme(your_plot, your_theme())`.
For instance, the following theme could be a simple version for a publication quality template:

```julia (output=false)
publication_theme() = merge(
    Theme(
        fontsize=16,
        Axis=(
            xlabelsize=20,xlabelpadding=-5,
            xgridstyle=:dash, ygridstyle=:dash,
            xtickalign=1, ytickalign=1,
            yticksize=10, xticksize=10,
            xlabel="x", ylabel="y"
            ),
        Legend=(framecolor=(:black, 0.5), backgroundcolor=(:white, 0.5)),
        Colorbar=(ticksize=16, tickalign=1, spinewidth=0.5),
    ),
    theme_latexfonts(),
)
```

`merge` adds the fonts of `theme_latexfonts()` to our settings, so that all the text in a figure uses the same fonts as its LaTeX labels.

For simplicity, we use our theme to plot `scatterlines` and a `heatmap`:

```julia (output=false)
function plot_with_legend_and_colorbar()
    fig, ax, _ = scatterlines(1:10; label="line")
    hm = heatmap!(ax, range(6, 9, 15), range(2, 5, 15), randn(15, 15);
        colormap=:Spectral_11)
    axislegend("legend"; position=:lt)
    Colorbar(fig[1, 2], hm, label="values")
    colsize!(fig.layout, 1, Aspect(1, 1.0))
    ax.title = "my custom theme"
    fig
end
```

Then, using the previously defined `Theme` the output is shown in @fig:plot_with_legend_and_colorbar.

```julia (label="fig:plot_with_legend_and_colorbar", caption="Themed plot with Legend and Colorbar.")
with_theme(plot_with_legend_and_colorbar, publication_theme())
```

Here we passed the plotting function to `with_theme` directly, which is more convenient for the direct application of a theme than the `do` syntax.
The `do` syntax reads better when you also pass extra arguments to the theme that is going to be applied, as we do below.

Now, if something needs to be changed after `set_theme!(your_theme)`, we can do it with `update_theme!(size=(500, 400), fontsize=18)`, for example.
Another approach is to pass additional arguments to the `with_theme` function:

```julia (label="fig:plot_theme_extra_args", caption="Theme with extra args.")
fig = (size=(600, 400), figure_padding=1, backgroundcolor=:grey90)
ax = (; aspect=DataAspect(), xlabel=L"x", ylabel=L"y")
cbar = (; height=Relative(4 / 5))
with_theme(publication_theme(); fig..., Axis=ax, Colorbar=cbar) do
    plot_with_legend_and_colorbar()
end
```

The $x$ and $y$ labels are rendered as LaTeX because of `L"..."`.
`Makie.jl` provides the `L"..."` string macro itself, so this works without loading another package.
To build LaTeX strings in other ways, for example with the `latexstring` function, you also need `LaTeXStrings.jl`, as shown in the next section.
