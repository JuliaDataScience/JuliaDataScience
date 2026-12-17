## Cheat Sheets {#sec:makie_cheat_sheets}

```julia (editor=false, output=false)
import JDS
```

What are all the possible plotting functions available in `Makie.jl`?
To answer this question, a cheat sheet is shown in @fig:cheat_sheet_cairo.
All of these functions work with the `CairoMakie.jl` backend:

```julia (editor=false, label="fig:cheat_sheet_cairo", caption="Plotting functions: cheat sheet. Drawn with CairoMakie.", width="100%")
JDS.cheatsheet_cairomakie()
```

For completeness, in @fig:cheat_sheet_glmakie, we show a second cheat sheet that focuses on 3D plots, with a few more 2D ones.
Those will be explained in detail in @sec:glmakie.
It is also drawn with `CairoMakie.jl`.
`volume` and `contour` on a 3D array need `GLMakie.jl` or `WGLMakie.jl`, so they are missing here; you can see them in @fig:mesh_volume_contour.
The full list of plotting functions is in [`Makie.jl`'s documentation](https://docs.makie.org/stable/reference/plots/overview.html).

```julia (editor=false, label="fig:cheat_sheet_glmakie", caption="Plotting functions in 3D: cheat sheet. Drawn with CairoMakie.", width="100%")
JDS.cheatsheet_glmakie()
```

Now that we have an idea of all the things we can do, let's go back and continue with the basics.
It's time to learn how to change the general appearance of our plots.
