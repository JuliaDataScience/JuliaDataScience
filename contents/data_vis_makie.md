# Data Visualization with Makie.jl {#sec:DataVisualizationMakie}

> From the japanese word Maki-e, which is a technique to sprinkle lacquer with gold and silver powder.
> Data is the gold and silver of our age, so let's spread it out beautifully on the screen!
>
> _Simon Danisch, Creator of `Makie.jl`_

[`Makie.jl`](https://docs.makie.org/stable/) is a high-performance, extendable, and multi-platform plotting ecosystem for the Julia programming language.
In our opinion, it is the prettiest and most powerful plotting package.

> **_NOTE:_**
> There are other plotting packages in the Julia ecosystem.
> One of the most popular ones is [`Plots.jl`](https://docs.juliaplots.org/stable/).
> However, we believe that the future of the Julia plotting tooling is in the `Makie.jl` ecosystem,
> due to the native Julia codebase and official support from [JuliaHub](https://juliahub.com).
> Therefore, this is where we'll focus all of our data visualization efforts.

`Makie.jl` deals with arrays (@sec:array), such as vectors and matrices.
This means that `Makie.jl` can plot the columns of any table, such as a `DataFrame` (@sec:dataframes).
Moreover, it uses special point types, such as `Point2f` and `Point3f`, which come in handy
when defining vectors of points in 2D or 3D space.

Like many plotting libraries, `Makie.jl` is split into several packages.
`Makie.jl` itself defines the plotting functions and builds plot objects.
A plot object holds everything about a plot, but it is not an image yet.
Turning it into an image is the job of a backend, and every backend reexports `Makie.jl`, so you only need to install and load the backend that you want to use.
`Makie.jl` has four of them:

- `CairoMakie.jl` draws static images, such as PNG, SVG and PDF files. Use it for publication-quality vector graphics, mostly in 2D.
- `GLMakie.jl` uses your graphics card through OpenGL to draw interactive 2D and 3D plots in a window of its own.
- `WGLMakie.jl` draws interactive 2D and 3D plots in a web browser with WebGL.
- `RPRMakie.jl` is an experimental ray tracing backend built on AMD's [RadeonProRender](https://radeon-pro.github.io/RadeonProRenderDocs/en/index.html). According to `Makie.jl`'s documentation, it only works on Windows and Linux.

[`Makie.jl`'s documentation on backends](https://docs.makie.org/stable/explanations/backends/backends.html) describes each of them in more detail.

Most figures in this book are static images drawn by `CairoMakie.jl`.
The 3D figures in @sec:glmakie that you can turn with the mouse are drawn in your browser by `WGLMakie.jl`.
On your own computer, the same code works with any backend, and with `GLMakie.jl` every figure opens in an interactive window.

To switch backends, load the backend's package and call its `activate!` function.
For example:

```julia (eval=false)
using GLMakie
GLMakie.activate!()
```

Now, we will start with some basic plots and later on some more advanced publication-quality plots.
But, before going into plotting it is important to know how to save our plots.
The easiest option to `save` a figure `fig` is to type `save("filename.png", fig)`.
Other formats are also available for `CairoMakie.jl`, such as `svg` and `pdf`.
The size of the output image can easily be adjusted by passing extra arguments.
For example, for vector formats you specify `pt_per_unit`:

```julia (eval=false)
save("filename.pdf", fig; pt_per_unit=2)
```

or

```julia (eval=false)
save("filename.pdf", fig; pt_per_unit=0.5)
```

For a PNG you specify `px_per_unit`.
`Makie.jl` measures the size of a figure in units that become pixels on a screen.
By default, `CairoMakie.jl` saves a PNG with 2 pixels per unit, and a PDF or SVG with 0.75 points per unit.
See [Figure size and resolution](https://docs.makie.org/stable/explanations/figure.html#Figure-size-and-resolution) in `Makie.jl`'s documentation for details.

Another important issue is to actually visualize your output plot.
Where the plot shows up depends on where you run Julia.
In an IDE (Integrated Development Environment) such as VS Code, or in a notebook such as Jupyter or `Pluto.jl`, plots appear next to your code.
In a terminal REPL, `CairoMakie.jl` saves the plot as a PNG and opens it in your system's image viewer.
On the other hand, `GLMakie.jl` can open interactive windows, or alternatively display bitmaps inline if `Makie.inline!(true)` is called.
