## Statistical Visualizations {#sec:aog_stats}

```julia (editor=false, output=false)
using AlgebraOfGraphics
using CairoMakie
# Makie exports a `density` too; the cells use the one from AlgebraOfGraphics.
using AlgebraOfGraphics: density
using DataFramesMeta
using JDS: all_grades
using Random: seed!

df = @transform all_grades() :year = ["2020", "2020", "2020", "2020", "2021", "2021", "2021"]
```

`AlgebraOfGraphics.jl` can perform **statistical transformations** as layers with five functions:

- **`expectation`**: calculates the mean (_expectation_) of the underlying Y-axis column
- **`frequency`**: computes the frequency (_raw count_) of the underlying X-axis column
- **`density`**: computes the density (_distribution_) of the underlying X-axis column
- **`linear`**: computes a linear trend relationship between the underlying X- and Y-axis columns
- **`smooth`**: computes a smooth relationship between the underlying X- and Y-axis columns

Let's first cover `expectation`:

```julia (label="fig:aog_expectation", caption="AlgebraOfGraphics bar plot with expectation.", width="60%")
plt = data(df) *
    mapping(:name, :grade) *
    expectation()
draw(plt)
```

Here, `expectation` adds a statistical transformation layer that tells `AlgebraOfGraphics.jl` to compute the mean of the Y-axis values for every unique X-axis values.
In our case, it computed the mean of grades for every student.
Note that we could safely remove the visual transformation layer (`visual(BarPlot)`) since it is the default visual transformation for `expectation`.

Next, we'll show an example with `frequency`:

```julia (label="fig:aog_frequency", caption="AlgebraOfGraphics bar plot with frequency.", width="60%")
plt = data(df) *
    mapping(:name) *
    frequency()
draw(plt)
```

Here we are passing just a single positional argument to `mapping` since this is the underlying column that `frequency` will use to calculate the raw count.
Note that, as previously, we could also safely remove the visual transformation layer (`visual(BarPlot)`) since it is the default visual transformation for `frequency`.

Now, an example with `density`:

```julia (label="fig:aog_density", caption="AlgebraOfGraphics bar plot with density estimation.", width="60%")
plt = data(df) *
    mapping(:grade) *
    density()
draw(plt)
```

Analogous to the previous examples, `density` does not need a visual transformation layer.
Additionally, we only need to pass a single continuous variable as the only positional argument inside `mapping`.
`density` will compute the distribution density of this variable which we can fuse all the layers together and visualize the plot with `draw`.

For the last two statistical transformations, `linear` and `smooth`, they cannot be used with the `*` operator.
This is because `*` fuses two or more layers into a _single_ layer.
`AlgebraOfGraphics.jl` cannot represent these transformations with a _single_ layer.
Hence, we need to **superimpose layers with the `+` operator**.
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

We are using the **distribute property** (@sec:aog) for more efficient code inside our `mapping`,
`a  * (b + c) = (a * b) + (a + b)`,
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

`smooth` adds a smooth trend between the X- and Y-axis mappings.
