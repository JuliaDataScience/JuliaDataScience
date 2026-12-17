## Cheat Sheets {#sec:makie_cheat_sheets}

```julia (editor=false, output=false)
import JDS
```

What are all the possible plotting functions available in `Makie.jl`?
To answer this question, a _CHEAT SHEET_ is shown in @fig:cheat_sheet_cairo.
These work especially well with the `CairoMakie.jl` backend:

```julia (editor=false, label="fig:cheat_sheet_cairo", caption="Plotting functions: CHEAT SHEET. Output given by CairoMakie.", width="100%")
JDS.cheatsheet_cairomakie()
```

For completeness, in @fig:cheat_sheet_glmakie, we show the corresponding functions _CHEAT SHEET_ for `GLMakie.jl`, which supports mostly 3D plots.
Those will be explained in detail in @sec:glmakie.

```julia (editor=false, label="fig:cheat_sheet_glmakie", caption="Plotting functions: CHEAT SHEET. Output given by GLMakie.", width="100%", figure=webgl)
JDS.cheatsheet_glmakie()
```

Now, that we have an idea of all the things we can do, let's go back and continue with the basics.
It's time to learn how to change the general appearance of our plots.
