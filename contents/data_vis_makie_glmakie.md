## Interactive 3D Plots {#sec:glmakie}

```julia (editor=false, output=false)
using CairoMakie
using Random: seed!
using TestImages
using LinearAlgebra
using GeometryBasics, Colors, ColorSchemes
```

`CairoMakie.jl` fulfills all our needs for static 2D images.
But sometimes we want interactivity, especially when we are dealing with 3D images.
Visualizing data in 3D is also a common practice to gain insight from your data.

On your own computer, this is where `GLMakie.jl` comes into play.
It draws with [OpenGL](https://www.khronos.org/opengl/) in a window of its own, where you can rotate, zoom and pan every plot with the mouse.
The plotting code stays the same; you only load and activate another backend:

```julia (eval=false)
using GLMakie
GLMakie.activate!()
```

A web page cannot open such a window, so the interactive figures on this page are drawn in your browser by `WGLMakie.jl`, with WebGL.
No Julia session runs behind the page, and that limits what the mouse can do here.
A 3D plot in an `LScene` rotates when you drag it and zooms when you scroll, because your browser moves its camera.
Four figures in this section are built that way, and their captions say so.
An `Axis3` or a 2D `Axis` needs Julia to respond to the mouse, so on this page those figures are static images drawn by `CairoMakie.jl`, which can draw most 3D plots too.
Run the code with `GLMakie.jl` and you can turn every one of them.

Like before, a simple plot includes, of course, lines and points. So, we will start with those and since we already know how layouts work, we will put that into practice.

### Scatters and Lines

For scatter plots we have two options, the first one is `scatter(x, y, z)` and the second one is `meshscatter(x, y, z)`.
In the former, markers don't scale in the axis directions and in the latter they do because they are actual geometries in 3D space.
See the next example:

```julia (label="fig:scatters_in_3D", caption="Scatters in 3D.")
function scatters_in_3D()
    seed!(123)
    n = 10
    x, y, z = randn(n), randn(n), randn(n)
    aspect=(1, 1, 1)
    perspectiveness=0.5
    # the figure
    fig = Figure(; size=(1200, 400))
    ax1 = Axis3(fig[1, 1]; aspect, perspectiveness)
    ax2 = Axis3(fig[1, 2]; aspect, perspectiveness)
    ax3 = Axis3(fig[1, 3]; aspect=:data, perspectiveness)
    scatter!(ax1, x, y, z; markersize=15)
    meshscatter!(ax2, x, y, z; markersize=0.25)
    hm = meshscatter!(ax3, x, y, z; markersize=0.25,
        marker=Rect3f(Vec3f(0), Vec3f(1)), color=1:n,
        colormap=:plasma, transparency=false)
    Colorbar(fig[1, 4], hm, label="values", height=Relative(0.5))
    colgap!(fig.layout, 5)
    fig
end
scatters_in_3D() # hide
```

Note also that a different geometry can be passed as markers, for example a cube (`Rect3f`), and we can assign a `colormap` for them as well.
In the middle panel one could get perfect spheres by doing `aspect = :data` as in the right panel.

And doing `lines` or `scatterlines` is also straightforward:

```julia (label="fig:lines_in_3D", caption="Lines in 3D.")
function lines_in_3D()
    seed!(123)
    n = 10
    x, y, z = randn(n), randn(n), randn(n)
    aspect=(1, 1, 1)
    perspectiveness=0.5
    # the figure
    fig = Figure(; size=(1200, 500))
    ax1 = Axis3(fig[1, 1]; aspect, perspectiveness)
    ax2 = Axis3(fig[1, 2]; aspect, perspectiveness)
    ax3 = Axis3(fig[1, 3]; aspect=:data, perspectiveness)
    lines!(ax1, x, y, z; color=1:n, linewidth=3)
    scatterlines!(ax2, x, y, z; markersize=15)
    hm = meshscatter!(ax3, x, y, z; markersize=0.2, color=1:n)
    lines!(ax3, x, y, z; color=1:n)
    Colorbar(fig[2, 1], hm; label="values", height=15, vertical=false,
        flipaxis=false, ticksize=15, tickalign=1, width=Relative(3.55/4))
    fig
end
lines_in_3D() # hide
```

Plotting a `surface` is also easy to do as well as a `wireframe` and `contour` lines in 3D.

### Surfaces, Wireframe, Contour, Contourf and Contour3d

To show these cases we'll use the following `peaks` function:

```julia (output=false)
function peaks(; n=49)
    x = range(-3, 3, n)
    y = range(-3, 3, n)
    a = 3 * (1 .- x') .^ 2 .* exp.(-(x' .^ 2) .- (y .+ 1) .^ 2)
    b = 10 * (x' / 5 .- x' .^ 3 .- y .^ 5) .* exp.(-x' .^ 2 .- y .^ 2)
    c = 1 / 3 * exp.(-(x' .+ 1) .^ 2 .- y .^ 2)
    return (x, y, a .- b .- c)
end
```

The output for the different plotting functions is in @fig:plot_peaks_function.
This time we draw into an `LScene` instead of an `Axis3`, so that you can turn the figure: drag a panel to rotate it and scroll to zoom.
An `LScene` shows the data in its true proportions, which is why the surface looks taller than in an `Axis3` with `aspect=(1, 1, 1)`.

```julia (label="fig:plot_peaks_function", caption="A `surface`, a `wireframe` and a `contour3d` of the `peaks` function. Drag a panel to rotate it.", figure=webgl)
function plot_peaks_function()
    x, y, z = peaks()
    x2, y2, z2 = peaks(; n=15)
    fig = Figure(size=(1200, 400))
    axs = [LScene(fig[1, i]) for i = 1:3]
    hm = surface!(axs[1], x, y, z)
    wireframe!(axs[2], x2, y2, z2)
    contour3d!(axs[3], x, y, z; levels=20)
    Colorbar(fig[1, 4], hm, height=Relative(0.5))
    fig
end
plot_peaks_function() # hide
```

But, it can also be plotted with a `heatmap(x, y, z)`, `contour(x, y, z)` or `contourf(x, y, z)`:

```julia (label="fig:heatmap_contour_and_contourf", caption="A `heatmap`, a `contour` and a `contourf` of the `peaks` function.")
function heatmap_contour_and_contourf()
    x, y, z = peaks()
    fig = Figure(size=(1200, 400))
    axs = [Axis(fig[1, i]; aspect=DataAspect()) for i = 1:3]
    hm = heatmap!(axs[1], x, y, z)
    contour!(axs[2], x, y, z; levels=20)
    contourf!(axs[3], x, y, z)
    Colorbar(fig[1, 4], hm, height=Relative(0.5))
    fig
end
heatmap_contour_and_contourf() # hide
```

Additionally, by changing `Axis` to an `Axis3`, these plots will automatically be in the x-y plane at `z=0`:

```julia (label="fig:heatmap_contour_and_contourf_in_a_3d_plane", caption="Heatmap, contour and contourf in a 3D plane.")
function heatmap_contour_and_contourf_in_a_3d_plane()
    x, y, z = peaks()
    fig = Figure(size=(1200, 400))
    axs = [Axis3(fig[1, i]) for i = 1:3]
    hm = heatmap!(axs[1], x, y, z)
    contour!(axs[2], x, y, z; levels=20)
    contourf!(axs[3], x, y, z)
    Colorbar(fig[1, 4], hm, height=Relative(0.5))
    fig
end
heatmap_contour_and_contourf_in_a_3d_plane() # hide
```

Something else that is easy to do is to mix all these plotting functions into just one plot, namely:

```julia
using TestImages
```

```julia (label="fig:mixing_surface_contour3d_contour_and_contourf", caption="Mixing surface, contour3d, contour and contourf.", width="60%")
function mixing_surface_contour3d_contour_and_contourf()
    img = testimage("coffee.png")
    x, y, z = peaks()
    cmap = :Spectral_11
    fig = Figure(size=(1200, 800), fontsize=26)
    ax1 = Axis3(fig[1, 1]; aspect=(1, 1, 1),
        elevation=π/6, perspectiveness=0.5,
        xzpanelcolor=(:black, 0.75), yzpanelcolor=:black,
        zgridcolor=:grey70, ygridcolor=:grey70, xgridcolor=:grey70)
    ax2 = Axis3(fig[1, 3]; aspect=(1, 1, 1),
        elevation=π/6, perspectiveness=0.5)
    hm = surface!(ax1, x, y, z; colormap=(cmap, 0.95), shading=true)
    contour3d!(ax1, x, y, z .+ 0.02; colormap=cmap, levels=20, linewidth=2)
    # compute the final limits, then read them
    reset_limits!(ax1)
    xmin, ymin, zmin = minimum(ax1.finallimits[])
    xmax, ymax, zmax = maximum(ax1.finallimits[])
    contour!(ax1, x, y, z; colormap=cmap, levels=20,
        transformation=(:xy, zmax))
    contourf!(ax1, x, y, z; colormap=cmap,
        transformation=(:xy, zmin))
    Colorbar(fig[1, 2], hm, width=15, ticksize=15, tickalign=1,
        height=Relative(0.35))
    # transformations into planes
    heatmap!(ax2, x, y, z; colormap=:viridis,
        transformation=(:yz, 3.5))
    contourf!(ax2, x, y, z; colormap=:CMRmap,
        transformation=(:xy, -3.5))
    contourf!(ax2, x, y, z; colormap=:bone_1,
        transformation=(:xz, 3.5))
    image!(ax2, -3 .. 3, -3 .. 2, rotr90(img);
        transformation=(:xy, 3.8), interpolate=false)
    xlims!(ax2, -3.8, 3.8)
    ylims!(ax2, -3.8, 3.8)
    zlims!(ax2, -3.8, 3.8)
    fig
end
mixing_surface_contour3d_contour_and_contourf() # hide
```

Not bad, right? From there it is clear that any `heatmap`, `contour`, `contourf` or `image` can be plotted into any plane via a `transformation`, and that the panels of an `Axis3` can be colored, e.g. `xzpanelcolor=:black`.
We call `reset_limits!` before reading `ax1.finallimits`: Makie computes the limits of an axis only when the figure is drawn, so without it the two planes would sit at the default limits, 0 and 1.
`CairoMakie.jl` can draw an `image` in a 3D plane only without interpolation, hence `interpolate=false`.

### Arrows and Streamplots

`arrows3d` and `streamplot` are plots that might be useful when we want to know the directions that a given variable will follow (`arrows2d` draws flat arrows; see the cheat sheets in @sec:makie_cheat_sheets).
See a demonstration below^[we are using the `LinearAlgebra` module from Julia's standard library.]:

```julia
using LinearAlgebra
```

```julia (label="fig:arrows_and_streamplot_in_3d", caption="Arrows and streamplot in 3D.", width="60%")
function arrows_and_streamplot_in_3d()
    seed!(123)
    ps = [Point3f(x, y, z) for x=-3:1:3 for y=-3:1:3 for z=-3:1:3]
    ns = map(p -> 0.1 * rand() * Vec3f(p[2], p[3], p[1]), ps)
    lengths = norm.(ns)
    flowField(x, y, z) = Point(-y + x * (-1 + x^2 + y^2)^2,
        x + y * (-1 + x^2 + y^2)^2, z + x * (y - z^2))
    fig = Figure(size=(1200, 800), fontsize=26)
    axs = [Axis3(fig[1, i]; aspect=(1,1,1), perspectiveness=0.5) for i=1:2]
    # http://makie.juliaplots.org/stable/plotting_functions/arrows.html # hide
    arrows3d!(axs[1], ps, ns, color=lengths, tiplength=0.25)
    streamplot!(axs[2], flowField, -4 .. 4, -4 .. 4, -4 .. 4,
        colormap=:plasma, gridsize=(7, 7), arrow_size=0.25, linewidth=1)
    fig
end
arrows_and_streamplot_in_3d() # hide
```

Other interesting examples are a `mesh(obj)`, a `volume(x, y, z, vals)`, and a `contour(x, y, z, vals)`.

### Meshes and Volumes

Drawing meshes comes in handy when you want to plot geometries, like a `Sphere` or a box, i.e. `Rect3f`.
Another approach to visualize points in 3D space is by calling the functions `volume` and `contour` on a 3D array, which draw it by casting rays through the data ([volume rendering](https://en.wikipedia.org/wiki/Volume_rendering)).
`CairoMakie.jl` cannot draw these two, so the next figure is drawn in your browser, in `LScene`s that you can turn:

```julia
using GeometryBasics
```

```julia (label="fig:mesh_volume_contour", caption="A `mesh`, a `volume` and a `contour` of a 3D array. Drag a panel to rotate it.", figure=webgl)
function mesh_volume_contour()
    seed!(123)
    # mesh objects
    rectMesh = Rect3f(Vec3f(-0.5), Vec3f(1))
    recmesh = GeometryBasics.mesh(rectMesh)
    sphere = Sphere(Point3f(0), 1)
    # https://juliageometry.github.io/GeometryBasics.jl/stable/primitives/
    spheremesh = GeometryBasics.mesh(Tesselation(sphere, 64))
    # uses 64 for tesselation, a smoother sphere
    colors = [rand() for v in recmesh.position]
    # cloud points for volume
    x = y = z = 1..10
    vals = randn(10, 10, 10)
    fig = Figure(size=(1200, 400))
    axs = [LScene(fig[1, i]) for i=1:3]
    mesh!(axs[1], recmesh; color=colors, colormap=:rainbow, shading=NoShading)
    mesh!(axs[1], spheremesh; color=(:white, 0.25), transparency=true)
    volume!(axs[2], x, y, z, vals; colormap=Reverse(:plasma))
    contour!(axs[3], x, y, z, vals; colormap=Reverse(:plasma))
    fig
end
mesh_volume_contour() # hide
```

Note that here we are plotting two meshes into the same axis, one transparent sphere and a cube.
So far, we have covered most of the 3D use cases.

Taking as reference the previous example one can do the following custom plot with spheres and rectangles:

```julia
using GeometryBasics, Colors
```

For the spheres let's do a rectangular grid. Also, we will use a different color for each one of them.
Additionally, we can mix spheres and a rectangular plane. Next, we define all the necessary data.

```julia (output=false)
seed!(123)
spheresGrid = [Point3f(i,j,k) for i in 1:2:10 for j in 1:2:10
    for k in 1:2:10]
colorSphere = [RGBA(i * 0.1, j * 0.1, k * 0.1, 0.75) for i in 1:2:10
    for j in 1:2:10 for k in 1:2:10]
spheresPlane = [Point3f(i,j,k) for i in 1:2.5:20 for j in 1:2.5:10
    for k in 1:2.5:4]
cmap = get(colorschemes[:plasma], range(0, 1, 50))
colorsPlane = cmap[rand(1:50, length(spheresPlane))]
rectMesh = Rect3f(Vec3f(-1, -1, 2.1), Vec3f(16, 11, 0.5))
recmesh = GeometryBasics.mesh(rectMesh)
colors = [RGBA(rand(4)...) for v in recmesh.position]
```

Then, the plot is simply done with the following function.
Like the next one, it draws into `LScene`s, so you can turn it:

```julia (label="fig:grid_spheres_and_rectangle_as_plate", caption="Grid spheres and rectangle as plate. Drag a panel to rotate it.", width="60%", figure=webgl)
function grid_spheres_and_rectangle_as_plate()
    seed!(123) # hide
    spheresGrid = [Point3f(i, j, k) for i = 1:2:10 for j = 1:2:10 for k = 1:2:10] # hide
    colorSphere = [RGBA(i * 0.1, j * 0.1, k * 0.1, 0.75) for i = 1:2:10 for j = 1:2:10 for k = 1:2:10] # hide
    spheresPlane = [Point3f(i, j, k) for i = 1:2.5:20 for j = 1:2.5:10 for k = 1:2.5:4] # hide
    cmap = get(colorschemes[:plasma], range(0, 1, 50)) # hide
    colorsPlane = cmap[rand(1:50, length(spheresPlane))] # hide
    rectMesh = Rect3f(Vec3f(-1, -1, 2.1), Vec3f(16, 11, 0.5)) # hide
    recmesh = GeometryBasics.mesh(rectMesh) # hide
    colors = [RGBA(rand(4)...) for v in recmesh.position] # hide
    # now the figure
    fig = with_theme(theme_dark()) do
        fig = Figure(size=(1200, 800))
        ax1 = LScene(fig[1, 1])
        ax2 = LScene(fig[1, 2])
        meshscatter!(ax1, spheresGrid; color=colorSphere, markersize=1,
            shading=NoShading)
        meshscatter!(ax2, spheresPlane; color=colorsPlane, markersize=0.75,
            backlight=1.0f0)
        mesh!(ax2, recmesh; color=colors, colormap=:rainbow, shading=NoShading)
        fig
    end
    fig
end
grid_spheres_and_rectangle_as_plate() # hide
```

Here, the rectangle is semi-transparent due to the alpha channel added to the RGB color.
The rectangle function is quite versatile; for instance, 3D boxes are easy to build, and they can be used for plotting a 3D histogram.
See our next example, where we are using again the `peaks` function and some additional definitions:

```julia (output=false)
x, y, z = peaks(; n=15)
δx = (x[2] - x[1]) / 2
δy = (y[2] - y[1]) / 2
cbarPal = :Spectral_11
ztmp = (z .- minimum(z)) ./ (maximum(z .- minimum(z)))
cmap = get(colorschemes[cbarPal], ztmp)
cmap2 = reshape(cmap, size(z))
ztmp2 = abs.(z) ./ maximum(abs.(z)) .+ 0.15
```

Here $\delta x, \delta y$ are used to specify the box sizes. `cmap2` and `ztmp2` set the color and the transparency of the outline of each box in the right panel. See the output in the next figure.

```julia (label="fig:histogram_or_bars_in_3d", caption="Histogram or bars in 3D. Drag a panel to rotate it.", width="60%", figure=webgl)
function histogram_or_bars_in_3d()
    x, y, z = peaks(; n=15) # hide
    δx = (x[2] - x[1]) / 2 # hide
    δy = (y[2] - y[1]) / 2 # hide
    cbarPal = :Spectral_11 # hide
    ztmp = (z .- minimum(z)) ./ (maximum(z .- minimum(z))) # hide
    cmap = get(colorschemes[cbarPal], ztmp) # hide
    cmap2 = reshape(cmap, size(z)) # hide
    ztmp2 = abs.(z) ./ maximum(abs.(z)) .+ 0.15 # hide
    fig = Figure(size=(1200, 800), fontsize=26)
    ax1 = LScene(fig[1, 1])
    ax2 = LScene(fig[1, 2])
    rectMesh = Rect3f(Vec3f(-0.5, -0.5, 0), Vec3f(1, 1, 1))
    meshscatter!(ax1, x, y, 0 * z; marker=rectMesh, color=z[:],
        markersize=Vec3f.(2δx, 2δy, z[:]), colormap=:Spectral_11,
        shading=NoShading)
    meshscatter!(ax2, x, y, 0 * z; marker=rectMesh, color=z[:],
        markersize=Vec3f.(2δx, 2δy, z[:]), colormap=(:Spectral_11, 0.25),
        shading=NoShading, transparency=true)
    for (idx, i) in enumerate(x), (idy, j) in enumerate(y)
        rectMesh=Rect3f(Vec3f(i-δx, j-δy, 0), Vec3f(2δx, 2δy, z[idx,idy]))
        recmesh=GeometryBasics.mesh(rectMesh)
        lines!(ax2, recmesh; color=(cmap2[idx, idy], ztmp2[idx, idy]))
    end
    fig
end
histogram_or_bars_in_3d() # hide
```

Note that you can also call `lines` or `wireframe` over a mesh object.

### Filled Line and Band

For our last example we will show how to do a filled curve in 3D with `band` and some `linesegments`:

```julia (label="fig:filled_line_and_linesegments_in_3D", caption="Filled line and linesegments in 3D.", width="60%")
function filled_line_and_linesegments_in_3D()
    xs = range(-3, 3, 10)
    lower = [Point3f(i, -i, 0) for i in range(0, 3, 100)]
    upper = [Point3f(i, -i, sin(i) * exp(-(i + i)))
        for i in range(0, 3, length=100)]
    fig = Figure(size=(1200, 800))
    axs = [Axis3(fig[1, i]; elevation=π/6, perspectiveness=0.5) for i=1:2]
    band!(axs[1], lower, upper; color=repeat(norm.(upper), outer=2),
        colormap=:CMRmap)
    lines!(axs[1], upper, color=:black)
    linesegments!(axs[2], cos.(xs), xs, sin.(xs); linewidth=5,
        color=1:length(xs))
    fig
end
filled_line_and_linesegments_in_3D() # hide
```

Finally, our journey doing 3D plots has come to an end.
You can combine everything we showed here to create amazing 3D images!
