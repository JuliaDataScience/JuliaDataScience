## Statistical Visualizations {#sec:aog_stats}

```julia (editor=false, output=false)
using AlgebraOfGraphics
using CairoMakie
using DataFramesMeta
using JDS: all_grades
using Random: seed!

df = @transform all_grades() :year = ["2020", "2020", "2020", "2020", "2021", "2021", "2021"]
```

`AlgebraOfGraphics.jl` can perform **statistical transformations** as layers with functions such as:

- **`expectation`**: calculates the mean (_expectation_) of the underlying Y-axis column
- **`frequency`**: computes the frequency (_raw count_) of the underlying X-axis column
- **`density`**: computes the density (_distribution_) of the underlying X-axis column
- **`linear`**: computes a linear trend relationship between the underlying X- and Y-axis columns
- **`smooth`**: computes a smooth relationship between the underlying X- and Y-axis columns

The first three examples use `df`, the grades with a `:year` column from @sec:aog_layers_keyword.
Let's first cover `expectation`:

```julia (label="fig:aog_expectation", caption="AlgebraOfGraphics bar plot with expectation.", width="60%")
plt = data(df) *
    mapping(:name, :grade) *
    expectation()
draw(plt)
```

Here, `expectation` adds a statistical transformation layer that tells `AlgebraOfGraphics.jl` to compute the mean of the Y-axis values for every unique X-axis value.
In our case, it computed the mean of grades for every student.
Note that we don't need a visual transformation layer (`visual(BarPlot)`) since it is the default visual transformation for `expectation`.

Next, we'll show an example with `frequency`:

```julia (label="fig:aog_frequency", caption="AlgebraOfGraphics bar plot with frequency.", width="60%")
plt = data(df) *
    mapping(:name) *
    frequency()
draw(plt)
```

Here we are passing just a single positional argument to `mapping` since this is the underlying column that `frequency` will use to calculate the raw count.
Note that, as previously, we don't need a visual transformation layer (`visual(BarPlot)`) since it is the default visual transformation for `frequency`.

Now, an example with `density`.
Both `AlgebraOfGraphics.jl` and `Makie.jl` export a function named `density`, so we write `AlgebraOfGraphics.density()` to tell Julia which one we want:

```julia (label="fig:aog_density", caption="AlgebraOfGraphics density plot.", width="60%")
plt = data(df) *
    mapping(:grade) *
    AlgebraOfGraphics.density()
draw(plt)
```

Analogous to the previous examples, `density` does not need a visual transformation layer.
Additionally, we only need to pass a single continuous variable as the only positional argument inside `mapping`.
`density` will compute the distribution density of this variable, and we can fuse all the layers together and visualize the plot with `draw`.

For the last two statistical transformations, `linear` and `smooth`, we usually want to see the data points along with the trend.
If we fuse them with the `*` operator, as in `mapping(:x, :y) * linear()`, we only get the trend.
This is because `*` fuses two or more layers into a _single_ layer.
To draw the points as well, we need to **superimpose layers with the `+` operator**.
First, let's generate some data:

```julia
seed!(123) # hide
x = rand(1:5, 100)
y = x + rand(100) .* 2
synthetic_df = DataFrame(; x, y)
first(synthetic_df, 5)
```

Let's begin with `linear`:

```julia (label="fig:aog_linear", caption="AlgebraOfGraphics scatter plot with linear trend estimation.", width="60%")
plt = data(synthetic_df) *
    mapping(:x, :y) *
    (visual(Scatter) + linear())
draw(plt)
```

We are using the **distributive property** (@sec:aog) so that we don't have to repeat the `data` and `mapping` layers,
`a * (b + c) = (a * b) + (a * c)`,
where:

- `a`: the `data` and `mapping` layers fused into a single layer
- `b`: the `visual` transformation layer
- `c`: the statistical `linear` transformation layer

`linear` adds a linear trend between the X- and Y-axis mappings with a 95% confidence interval shaded region.

Finally, the same example as before but now replacing `linear` with `smooth`:

```julia (label="fig:aog_smooth", caption="AlgebraOfGraphics scatter plot with smooth trend estimation.", width="60%")
plt = data(synthetic_df) *
    mapping(:x, :y) *
    (visual(Scatter) + smooth())
draw(plt)
```

`smooth` adds a smooth trend between the X- and Y-axis mappings, also with a 95% confidence interval shaded region.
