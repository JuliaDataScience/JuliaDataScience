## Layouts {#sec:aog_layouts}

```julia (editor=false, output=false)
using AlgebraOfGraphics
using CairoMakie
using DataFramesMeta
using JDS: all_grades

df = @transform all_grades() :year = ["2020", "2020", "2020", "2020", "2021", "2021", "2021"]
```

`AlgebraOfGraphics.jl` supports layouts with plots in multiple rows and columns,
also known as _faceting_.
These are specified using the keyword arguments `layout`, `row` and `col` inside `mapping`.
The examples use `df`, the grades with a `:year` column from @sec:aog_layers_keyword.
If you use **`layout`**, `AlgebraOfGraphics.jl` will try to use the best combination of rows and columns to lay out the visualization:

```julia (label="fig:aog_layout", caption="AlgebraOfGraphics bar plot with automatic layout.", width="60%")
plt = data(df) *
    mapping(
        :name,
        :grade;
        layout=:year) *
    visual(BarPlot)
draw(plt)
```

However, you can override that by using either `row` or `col` for multiple rows or multiple columns layouts, respectively.
Here's an example with `row`:

```julia (label="fig:aog_row", caption="AlgebraOfGraphics bar plot with row layout.", width="60%")
plt = data(df) *
    mapping(:name, :grade; row=:year) *
    visual(BarPlot)
draw(plt)
```

And, finally, an example with `col`:

```julia (label="fig:aog_col", caption="AlgebraOfGraphics bar plot with column layout.", width="60%")
plt = data(df) *
    mapping(
        :name,
        :grade;
        col=:year) *
    visual(BarPlot)
draw(plt)
```

> **_NOTE:_**
> You can use _both_ `row` and `col`, one for each categorical variable.
