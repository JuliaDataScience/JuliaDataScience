function custom_plot()
    CairoMakie.activate!() # hide
    caption = "An example plot with Makie.jl."
    label = missing
    x = 1:10
    fig, ax, _ = lines(x, x .^ 2, color=:black, linewidth=2, linestyle=".-",
        label="x²", figure=(; size=(700, 450), fontsize=18,
        backgroundcolor="#D0DFE6FF"), axis=(xlabel="x", ylabel="x²",
        backgroundcolor=:white))
    axislegend("legend", position=:lt)
    limits!(ax, 0, 10, 0, 100)
    fig
    filename = "customPlot"
    Options(fig; filename, caption, label)
end

function custom_plot2()
    CairoMakie.activate!() # hide
    x = 1:10
    lines(x, x .^ 2, color=:black, linewidth=2, linestyle=".-",
        label="x²", figure=(; size=(700, 450), fontsize=18,
        backgroundcolor="#D0DFE6FF"), axis=(xlabel="x", ylabel="x²",
        backgroundcolor=:white))
    axislegend("legend", position=:lt)
    limits!(0, 10, 0, 100)
    caption = "An example plot with Makie.jl."
    label = missing
    Options(current_figure(); caption, label)
end

function areaUnder()
    CairoMakie.activate!() # hide
    x = 0:0.05:1
    y = x .^ 2
    fig = Figure(size=(700, 450))
    ax = Axis(fig, xlabel="x", ylabel="y")
    linea = lines!(x, y, color=:dodgerblue)
    fillB = band!(x, fill(0, length(x)), y; color=(:dodgerblue, 0.1))
    leg = Legend(fig, [[linea, fillB]], ["Label"], halign=:left, valign=:top,
        tellheight=false, tellwidth=false, margin=(10, 10, 10, 10))
    fig[1, 1] = ax
    fig[1, 1] = leg
    fig
    caption = "An example plot with Makie.jl."
    label = missing
    Options(fig; caption, label)
end

function makiejl()
    CairoMakie.activate!() # hide
    x = range(0, 10, length=100)
    y = sin.(x)
    p = lines(x, y)
    caption = "An example plot with Makie.jl." # hide
    label = missing # hide
    Options(p; caption, label) # hide
end

function LaTeX_Strings()
    CairoMakie.activate!() # hide
    x = 0:0.05:4π
    lines(x, x -> sin(3x) / (cos(x) + 2) / x;
        label=L"\frac{\sin(3x)}{x(\cos(x)+2)}",
        figure=(; size=(600, 400)), axis=(; xlabel=L"x"),
    )
    lines!(x, x -> cos(x) / x; label=L"\cos(x)/x")
    lines!(x, x -> exp(-x); label=L"e^{-x}")
    limits!(-0.5, 13, -0.6, 1.05)
    axislegend(L"f(x)")
    current_figure()
end

publication_theme() = Theme(
    fontsize=16,
    font="CMU Serif",
    Axis=(
        xlabelsize=20, xlabelpadding=-5,
        xgridstyle=:dash, ygridstyle=:dash,
        xtickalign=1, ytickalign=1,
        yticksize=10, xticksize=10,
        xlabel="x", ylabel="y",
    ),
    Legend=(framecolor=(:black, 0.5), backgroundcolor=(:white, 0.5)),
    Colorbar=(ticksize=16, tickalign=1, spinewidth=0.5),
)

function plot_with_legend_and_colorbar()
    CairoMakie.activate!() # hide
    fig, ax, _ = scatterlines(1:10; label="line")
    hm = heatmap!(ax, range(6, 9, 15), range(2, 5, 15), randn(15, 15);
        colormap=:Spectral_11)
    axislegend("legend"; position=:lt)
    Colorbar(fig[1, 2], hm, label="values")
    colsize!(fig.layout, 1, Aspect(1, 1.0))
    ax.title = "my custom theme"
    fig
end

function multiple_lines()
    CairoMakie.activate!() # hide
    x = collect(0:10)
    fig = Figure(size=(600, 400), font="CMU Serif")
    ax = Axis(fig[1, 1], xlabel=L"x", ylabel=L"f(x,a)")
    for i = 0:10
        lines!(ax, x, i .* x; label=latexstring("$(i) x"))
    end
    axislegend(L"f(x)"; position=:lt, nbanks=2, labelsize=14)
    text!(L"f(x,a) = ax", position=(4, 80))
    fig
    caption = "Multiple lines." # hide
    label = "multiple_lines" # hide
    link_attributes = "width=60%" # hide
    Options(fig; caption, label, link_attributes) # hide
end

function multiple_scatters_and_lines()
    CairoMakie.activate!() # hide
    x = collect(0:10)
    cycle = Cycle([:color, :linestyle, :marker], covary=true)
    set_theme!(Lines=(cycle=cycle,), Scatter=(cycle=cycle,))
    fig = Figure(size=(600, 400), font="CMU Serif")
    ax = Axis(fig[1, 1], xlabel=L"x", ylabel=L"f(x,a)")
    for i in x
        lines!(ax, x, i .* x; label=L"%$i x")
        scatter!(ax, x, i .* x; markersize=13, strokewidth=0.25,
            label=L"%$i x")
    end
    axislegend(L"f(x)"; merge=true, position=:lt, nbanks=2, labelsize=14)
    text!(L"f(x,a) = ax", position=(4, 80))
    set_theme!() # reset to default theme
    fig
    caption = "Multiple Scatters and Lines." # hide
    label = "multiple_scatters_and_lines" # hide
    link_attributes = "width=60%" # hide
    Options(fig; caption, label, link_attributes) # hide
end

function demo_themes(y, xv, yv, matrix)
    CairoMakie.activate!() # hide
    fig, _ = series(y; labels=["$i" for i = 1:6], markersize=10,
        color=:Set1, figure=(; size=(600, 300)),
        axis=(; xlabel="time (s)", ylabel="Amplitude",
            title="Measurements"))
    hmap = heatmap!(xv, yv, matrix; colormap=:plasma)
    limits!(-3.1, 8.5, -6, 5.1)
    axislegend("legend"; merge=true)
    Colorbar(fig[1, 2], hmap)
    fig
end

function multiple_example_themes()
    CairoMakie.activate!() # hide
    filenames = ["theme_dark()", "theme_black()", "theme_ggplot2()", # hide
        "theme_minimal()", "theme_light()"] # hide
    function demo_theme()
        seed!(123)
        n = 6
        y = cumsum(randn(n, 10), dims=2)
        labels = ["$i" for i = 1:n]
        fig, _ = series(y; labels=labels, markersize=10, color=:Set1,
            axis=(; xlabel="time (s)", ylabel="Amplitude",
                title="Measurements"), figure=(; size=(600, 300)))
        xh = LinRange(-3, 0.5, 20)
        yh = LinRange(-3.5, 3.5, 20)
        hmap = heatmap!(xh, yh, randn(20, 20); colormap=:plasma)
        limits!(-3.1, 13, -6, 5.1)
        axislegend("legend"; merge=true)
        Colorbar(fig[1, 2], hmap)
        current_figure()
    end

    objects = [
        with_theme(demo_theme, theme_dark())
        with_theme(demo_theme, theme_black())
        with_theme(demo_theme, theme_ggplot2())
        with_theme(demo_theme, theme_minimal())
        with_theme(demo_theme, theme_light())
    ]
    #Options.(objects, filenames) # hide
end

function demo_figure()
    CairoMakie.activate!() # hide
    # contourf
    x=y = range(-2.3, 2.3, length=100)
    z=-2x .* exp.(-x .^ 2 .- (y') .^ 2)
    # density
    μσpairs=[[4, 2], [2, 0.5], [-1, 2], [0.25, 1], [-4, 2], [8, 1.5]]
    # lines
    xs=range(0, 4π, 100)
    ys=[sin.(xs), cos.(xs), -sin.(xs), -cos.(xs), 0.5cos.(xs), -0.5cos.(xs)]
    labs=["sin(x)", "cos(x)", "-sin(x)", "-cos(x)", "cos(x)/2", "-cos(x)/2"]
    # figure
    fig = Figure(figure_padding=(10, 15, 5, 35),
        size=(900, 600), fontsize=20)
    ax1 = Axis(fig[1, 1]; xlabel="x", ylabel="y")
    ax2 = Axis(fig[1, 2]; xlabel="x", ylabel="pdf")
    ax3 = Axis(fig[2, 1:2]; xlabel="x", ylabel="y")
    obj = contourf!(ax1, x, y, z; levels=30)
    Colorbar(fig[1, 1, Top()], obj;
        vertical=false,
        tellheight=false,
        tellwidth=false,
        valign=:top,
    )
    for μσ in μσpairs
        density!(ax2, rand(Distributions.Normal(μσ...), 1000);
            label="$(μσ[1]),$(μσ[2])")
    end
    Legend(fig[1, 2, Top()], ax2;
        orientation=:horizontal,
        nbanks=2,
        backgroundcolor=:transparent,
        tellheight=false,
        valign=:center,
    )
    limits!(ax2, -10, 15, 0, 1)
    [lines!(ax3, xs, y, label="$(labs[i])") for (i, y) in enumerate(ys)]
    limits!(ax3, 0, 4π, -1, 1)
    Legend(fig[2, 1:2, Top()], ax3, orientation=:horizontal)
    fig
    Makie.colorbuffer(fig.scene) # hide
end

function themes_gallery()
    GLMakie.activate!() # hide
    fig = Figure(size=(1200, 1250))
    aximg = [Axis(fig[i, j], aspect=DataAspect()) for i = 1:3 for j = 1:2]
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
    hidedecorations!.(aximg)
    hidespines!.(aximg)
    rowgap!(fig.layout, 0)
    colgap!(fig.layout, 10)
    fig
    caption="Predefined themes." # hide
    label="makie_themes" # hide
    link_attributes="width=100%" # hide
    Options(fig; caption, label, link_attributes) # hide
end

function set_colors_and_cycle()
    CairoMakie.activate!() # hide
    # Epicycloid lines
    x(r, k, θ) = r * (k .+ 1.0) .* cos.(θ) .- r * cos.((k .+ 1.0) .* θ)
    y(r, k, θ) = r * (k .+ 1.0) .* sin.(θ) .- r * sin.((k .+ 1.0) .* θ)
    θ = range(0, 6.2π, 1000)

    axis = (; xlabel=L"x(\theta)", ylabel=L"y(\theta)",
        title="Epicycloid", aspect=DataAspect())
    figure = (; size=(600, 400), font="CMU Serif")

    fig, ax, _ = lines(x(1, 1, θ), y(1, 1, θ); color="firebrick1", # string
        label=L"1.0", axis=axis, figure=figure)
    lines!(ax, x(4, 2, θ), y(4, 2, θ); color=:royalblue1, #symbol
        label=L"2.0")
    for k = 2.5:0.5:5.5
        lines!(ax, x(2k, k, θ), y(2k, k, θ); label=latexstring("$(k)")) #cycle
    end
    Legend(fig[1, 2], ax, latexstring("k, r = 2k"), merge=true)
    colsize!(fig.layout, 1, Aspect(1, 1.0))
    fig
end

function new_cycle_theme()
    # https://nanx.me/ggsci/reference/pal_locuszoom.html
    my_colors = ["#D43F3AFF", "#EEA236FF", "#5CB85CFF", "#46B8DAFF",
        "#357EBDFF", "#9632B8FF", "#B8B8B8FF"]
    cycle = Cycle([:color, :linestyle, :marker], covary=true) # altogether
    my_markers = [:circle, :rect, :utriangle, :dtriangle, :diamond,
        :pentagon, :cross, :xcross]
    my_linestyle = [:solid, :dash, :dot, :dashdot, :dashdotdot]
    Theme(
        fontsize=16, font="CMU Serif",
        colormap=:linear_bmy_10_95_c78_n256,
        palette=(color=my_colors, marker=my_markers, linestyle=my_linestyle),
        Lines=(cycle=cycle,),
        Scatter=(cycle=cycle,),
        Axis=(xlabelsize=20, xlabelpadding=-5,
            xgridstyle=:dash, ygridstyle=:dash,
            xtickalign=1, ytickalign=1,
            yticksize=10, xticksize=10,
            xlabel="x", ylabel="y"),
        Legend=(framecolor=(:black, 0.5), backgroundcolor=(:white, 0.5)),
        Colorbar=(ticksize=16, tickalign=1, spinewidth=0.5),
    )
end

function scatters_and_lines()
    CairoMakie.activate!() # hide
    x = collect(0:10)
    xh = range(4, 6, 25)
    yh = range(70, 95, 25)
    h = randn(25, 25)
    fig = Figure(size=(600, 400), font="CMU Serif")
    ax = Axis(fig[1, 1]; xlabel=L"x", ylabel=L"f(x,a)")
    for i in x
        lines!(ax, x, i .* x; label=latexstring("$(i) x"))
        scatter!(ax, x, i .* x; markersize=13, strokewidth=0.25,
            label=latexstring("$(i) x"))
    end
    hm = heatmap!(xh, yh, h)
    axislegend(L"f(x)"; merge=true, position=:lt, nbanks=2, labelsize=14)
    Colorbar(fig[1, 2], hm, label="new default colormap")
    limits!(ax, -0.5, 10.5, -5, 105)
    colgap!(fig.layout, 5)
    fig
end

function scatters_in_3D()
    GLMakie.activate!() # hide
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

function lines_in_3D()
    GLMakie.activate!() # hide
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

# written by Josef Heinen from GR.jl
"""
    peaks([n=49])

Return a nonlinear function on a grid.  Useful for test cases.
x, y, z
"""
function peaks(; n=49)
    x = range(-3, 3, n)
    y = range(-3, 3, n)
    a = 3 * (1 .- x') .^ 2 .* exp.(-(x' .^ 2) .- (y .+ 1) .^ 2)
    b = 10 * (x' / 5 .- x' .^ 3 .- y .^ 5) .* exp.(-x' .^ 2 .- y .^ 2)
    c = 1 / 3 * exp.(-(x' .+ 1) .^ 2 .- y .^ 2)
    return (x, y, a .- b .- c)
end

function plot_peaks_function()
    GLMakie.activate!() # hide
    x, y, z = peaks()
    x2, y2, z2 = peaks(; n=15)
    fig = Figure(size=(1200, 400))
    axs = [Axis3(fig[1, i]; aspect=(1, 1, 1)) for i = 1:3]
    hm = surface!(axs[1], x, y, z)
    wireframe!(axs[2], x2, y2, z2)
    contour3d!(axs[3], x, y, z; levels=20)
    Colorbar(fig[1, 4], hm, height=Relative(0.5))
    fig
end

function heatmap_contour_and_contourf()
    GLMakie.activate!() # hide
    x, y, z = peaks()
    fig = Figure(size=(1200, 400))
    axs = [Axis(fig[1, i]; aspect=DataAspect()) for i = 1:3]
    hm = heatmap!(axs[1], x, y, z)
    contour!(axs[2], x, y, z; levels=20)
    contourf!(axs[3], x, y, z)
    Colorbar(fig[1, 4], hm, height=Relative(0.5))
    fig
end

function heatmap_contour_and_contourf_in_a_3d_plane()
    GLMakie.activate!() # hide
    x, y, z = peaks()
    fig = Figure(size=(1200, 400))
    axs = [Axis3(fig[1, i]) for i = 1:3]
    hm = heatmap!(axs[1], x, y, z)
    contour!(axs[2], x, y, z; levels=20)
    contourf!(axs[3], x, y, z)
    Colorbar(fig[1, 4], hm, height=Relative(0.5))
    fig
end

function mixing_surface_contour3d_contour_and_contourf()
    GLMakie.activate!() # hide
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
    # get final limits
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
        transformation=(:xy, 3.8))
    xlims!(ax2, -3.8, 3.8)
    ylims!(ax2, -3.8, 3.8)
    zlims!(ax2, -3.8, 3.8)
    fig
    caption = "Mixing surface, contour3d, contour and contourf." # hide
    label = "mixing_surface_contour3d_contour_and_contourf" # hide
    link_attributes = "width=60%" # hide
    Options(fig; caption, label, link_attributes) # hide
end

url = "https://raw.githubusercontent.com/JuliaImages/TestImages.jl/images/images/monarch_color_256.png"
img = load(Downloads.download(url))

function arrows_and_streamplot_in_3d()
    ps = [Point3f(x, y, z) for x = -3:1:3 for y = -3:1:3 for z = -3:1:3]
    ns = map(p -> 0.1 * rand() * Vec3f(p[2], p[3], p[1]), ps)
    lengths = norm.(ns)
    flowField(x, y, z) = Point(-y + x * (-1 + x^2 + y^2)^2,
        x + y * (-1 + x^2 + y^2)^2, z + x * (y - z^2))
    fig = Figure(size=(1200, 800), fontsize=26)
    axs = [Axis3(fig[1, i]; aspect=(1, 1, 1), perspectiveness=0.5) for i = 1:2]
    # http://makie.juliaplots.org/stable/plotting_functions/arrows.html # hide
    arrows3d!(axs[1], ps, ns, color=lengths, tiplength=0.25)
    streamplot!(axs[2], flowField, -4 .. 4, -4 .. 4, -4 .. 4,
        colormap=:plasma, gridsize=(7, 7), arrow_size=0.25, linewidth=1)
    fig
    caption = "Arrows and streamplot in 3d." # hide
    label = "arrows_and_streamplot_in_3d" # hide
    link_attributes = "width=60%" # hide
    Options(fig; caption, label, link_attributes) # hide
end

function mesh_volume_contour()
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
    axs = [Axis3(fig[1, i]; aspect=(1, 1, 1), perspectiveness=0.5) for i = 1:3]
    mesh!(axs[1], recmesh; color=colors, colormap=:rainbow, shading=NoShading)
    mesh!(axs[1], spheremesh; color=(:white, 0.25), transparency=true)
    volume!(axs[2], x, y, z, vals; colormap=Reverse(:plasma))
    contour!(axs[3], x, y, z, vals; colormap=Reverse(:plasma))
    fig
end

function filled_line_and_linesegments_in_3D()
    xs = range(-3, 3, 10)
    lower = [Point3f(i, -i, 0) for i in range(0, 3, 100)]
    upper = [Point3f(i, -i, sin(i) * exp(-(i + i)))
             for i in range(0, 3, length=100)]
    fig = Figure(size=(1200, 800))
    axs = [Axis3(fig[1, i]; elevation=π/6, perspectiveness=0.5) for i = 1:2]
    band!(axs[1], lower, upper; color=repeat(norm.(upper), outer=2),
        colormap=:CMRmap)
    lines!(axs[1], upper, color=:black)
    linesegments!(axs[2], cos.(xs), xs, sin.(xs); linewidth=5,
        color=1:length(xs))
    fig
    caption = "Filled line and linesegments in 3D." # hide
    label = "filled_line_and_linesegments_in_3D" # hide
    link_attributes = "width=60%" # hide
    Options(fig; caption, label, link_attributes) # hide
end

function grid_spheres_and_rectangle_as_plate()
    seed!(123) # hide
    spheresGrid = [Point3f(i, j, k) for i = 1:2:10 for j = 1:2:10 for k = 1:2:10] # hide
    colorSphere = [RGBA(i * 0.1, j * 0.1, k * 0.1, 0.75) for i = 1:2:10 for j = 1:2:10 for k = 1:2:10] # hide
    spheresPlane = [Point3f(i, j, k) for i = 1:2.5:20 for j = 1:2.5:10 for k = 1:2.5:4] # hide
    cmap = get(colorschemes[:plasma], range(0, 1, 50)) # hide
    colorsPlane = cmap[rand(1:50, 50)] # hide
    rectMesh = Rect3f(Vec3f(-1, -1, 2.1), Vec3f(16, 11, 0.5)) # hide
    recmesh = GeometryBasics.mesh(rectMesh) # hide
    colors = [RGBA(rand(4)...) for v in recmesh.position] # hide
    perspectiveness=0.5
    aspect = :data
    # now the figure
    fig = with_theme(theme_dark()) do
        fig = Figure(size=(1200, 800))
        ax1 = Axis3(fig[1, 1]; aspect, perspectiveness, azimuth=0.72)
        ax2 = Axis3(fig[1, 2]; aspect, perspectiveness)
        meshscatter!(ax1, spheresGrid; color=colorSphere, markersize=1,
            shading=NoShading)
        meshscatter!(ax2, spheresPlane; color=colorsPlane, markersize=0.75,
            backlight=1.0f0)
        mesh!(recmesh; color=colors, colormap=:rainbow, shading=NoShading)
        limits!(ax1, 0, 10, 0, 10, 0, 10)
        fig
    end
    fig
    caption = "Grid spheres and rectangle as plate." # hide
    label = "grid_spheres_and_rectangle_as_plate" # hide
    link_attributes = "width=60%" # hide
    Options(fig; caption, label, link_attributes) # hide
end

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
    ax1 = Axis3(fig[1, 1]; aspect=(1, 1, 1), elevation=π/6,
        perspectiveness=0.5)
    ax2 = Axis3(fig[1, 2]; aspect=(1, 1, 1), perspectiveness=0.5)
    rectMesh = Rect3f(Vec3f(-0.5, -0.5, 0), Vec3f(1, 1, 1))
    meshscatter!(ax1, x, y, 0 * z; marker=rectMesh, color=z[:],
        markersize=Vec3f.(2δx, 2δy, z[:]), colormap=:Spectral_11,
        shading=NoShading)
    limits!(ax1, -3.5, 3.5, -3.5, 3.5, -7.45, 7.45)
    meshscatter!(ax2, x, y, 0 * z; marker=rectMesh, color=z[:],
        markersize=Vec3f.(2δx, 2δy, z[:]), colormap=(:Spectral_11, 0.25),
        shading=NoShading, transparency=true)
    for (idx, i) in enumerate(x), (idy, j) in enumerate(y)
        rectMesh=Rect3f(Vec3f(i-δx, j-δy, 0), Vec3f(2δx, 2δy, z[idx, idy]))
        recmesh=GeometryBasics.mesh(rectMesh)
        lines!(ax2, recmesh; color=(cmap2[idx, idy], ztmp2[idx, idy]))
    end
    fig
    caption = "Histogram or bars in 3d." # hide
    label = "histogram_or_bars_in_3d" # hide
    link_attributes = "width=60%" # hide
    Options(fig; caption, label, link_attributes) # hide
end
