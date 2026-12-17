## Faceting {#sec:aog_layouts}

```julia (editor=false, output=false)
using AlgebraOfGraphics
using CairoMakie
using DataFramesMeta
using JDS: all_grades

df = @transform all_grades() :year = ["2020", "2020", "2020", "2020", "2021", "2021", "2021"]
```

`AlgebraOfGraphics.jl` can split a plot into multiple rows and columns of plots, one for each value of a categorical variable.
This is called _faceting_, and each of the smaller plots is a _facet_.
Facets are specified using the keyword arguments `layout`, `row` and `col` inside `mapping`.
The examples use `df`, the grades with a `:year` column from @sec:aog_layers_keyword.
If you use **`layout`**, `AlgebraOfGraphics.jl` will try to use the best combination of rows and columns to lay out the facets:

```julia (label="fig:aog_layout", caption="`AlgebraOfGraphics.jl` bar plot with facets in an automatic layout.")
plt = data(df) *
    mapping(
        :name,
        :grade;
        layout=:year) *
    visual(BarPlot)
draw(plt)
```

However, you can override that by using either `row` or `col` to place the facets in multiple rows or multiple columns, respectively.
Here's an example with `row`:

```julia (label="fig:aog_row", caption="`AlgebraOfGraphics.jl` bar plot with facets in rows.")
plt = data(df) *
    mapping(:name, :grade; row=:year) *
    visual(BarPlot)
draw(plt)
```

`col` works the same way for columns.
With only two years, `col=:year` gives the same figure as `layout=:year` in @fig:aog_layout, because the best layout for two facets is a single row.

> **_NOTE:_**
> You can use _both_ `row` and `col`, one for each categorical variable.
