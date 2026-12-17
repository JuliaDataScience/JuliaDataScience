## Using LaTeXStrings.jl

```julia (editor=false, output=false)
using CairoMakie
using LaTeXStrings
using JDS: publication_theme
```

`Makie.jl` provides the `L"..."` string macro for LaTeX strings, which we used in the previous section.
For anything else, such as building a LaTeX string from other strings with `latexstring`, load `LaTeXStrings.jl`:

```julia
using LaTeXStrings
```

Simple use cases are shown below (@fig:latex_strings).
A basic example includes LaTeX strings for x-y labels and legends:

```julia (output=false)
function LaTeX_Strings()
    x = 0:0.05:4π
    lines(x, x -> sin(3x) / (cos(x) + 2) / x;
        label=L"\frac{\sin(3x)}{x(\cos(x)+2)}",
        figure=(; size=(600, 400)), axis=(; xlabel=L"x")
        )
    lines!(x, x -> cos(x) / x; label=L"\cos(x)/x")
    lines!(x, x -> exp(-x); label=L"e^{-x}")
    limits!(-0.5, 13, -0.6, 1.05)
    axislegend(L"f(x)")
    current_figure()
end
```

```julia (label="fig:latex_strings", caption="Plot with LaTeX strings.", width="60%")
with_theme(LaTeX_Strings, publication_theme())
```

A more involved example adds an equation with `text` and numbers each curve in the legend:

```julia (label="fig:multiple_lines", caption="Multiple lines.", width="60%")
function multiple_lines()
    x = collect(0:10)
    fig = Figure(size=(600, 400), font="CMU Serif")
    ax = Axis(fig[1, 1], xlabel=L"x", ylabel=L"f(x,a)")
    for i = 0:10
        lines!(ax, x, i .* x; label=latexstring("$(i) x"))
    end
    axislegend(L"f(x)"; position=:lt, nbanks=2, labelsize=14)
    text!(L"f(x,a) = ax", position=(4, 80))
    fig
end
multiple_lines() # hide
```

Here `latexstring` from `LaTeXStrings.jl` builds each label from an interpolated string. An alternative to this simple case is `L"%$i x"`, which is used in the next example.

But, before that, there is another problem: some lines have repeated colors and that's no good.
Adding some markers and line styles usually helps.
So, let's do that using [Cycles](https://docs.makie.org/stable/explanations/theming/themes.html#Cycles) for these types.
Setting `covary=true` cycles all elements together:

```julia (label="fig:multiple_scatters_and_lines", caption="Multiple Scatters and Lines.", width="60%")
function multiple_scatters_and_lines()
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
end
multiple_scatters_and_lines() # hide
```

And voilà.
A publication quality plot is here.
What more can we ask for?
Well, what about different default colors or palettes?
In our next section, we will use [Cycles](https://docs.makie.org/stable/explanations/theming/themes.html#Cycles) again and learn a little bit more about them, plus some additional keywords in order to achieve this.
