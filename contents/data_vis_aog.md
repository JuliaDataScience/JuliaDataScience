# Data Visualization with AlgebraOfGraphics.jl {#sec:aog}

```julia (editor=false, output=false)
using AlgebraOfGraphics
using CairoMakie
using DataFramesMeta
using JDS: grades_2020, all_grades
```

`AlgebraOfGraphics.jl` is a higher-level plotting package that uses `Makie.jl` under the hood.
It is geared towards data visualization workflows with support for `DataFrame`s.
`AlgebraOfGraphics.jl` abstracts away some common patterns in data visualization using an interface similar to R's `ggplot2` package.

`AlgebraOfGraphics.jl` follows a layered approach to construct visualizations in a structured manner.
There are four main types of layers:

- **data** layer
- **mapping** layer
- **visual transformation** layer
- **statistical transformation** layer

> **_NOTE:_**
> `AlgebraOfGraphics.jl` has some guiding principles described in their [philosophy section](https://aog.makie.org/stable/philosophy).

`AlgebraOfGraphics.jl` allows you to construct all of these types of layers with functions that return a `Layer` object,
in which all of the information necessary will be encoded.
You can then perform **two operations on layers**:

- **multiplication with `*`**: this fuses two or more layers into a _single_ layer
- **addition with `+`**: this superimposes two or more layers into a `Layers` object, which holds a vector of `Layer`s

Finally, as the name suggests, `AlgebraOfGraphics.jl` is an algebra for `Layer` objects.
And, as such, it defines two algebraic properties.
Let `a`, `b` and `c` be `Layer` objects, then the following two properties hold:

- **associative property**: `(a * b) * c = a * (b * c)`
- **distributive property**: `a * (b + c) = (a * b) + (a * c)`

To get started with `AlgebraOfGraphics.jl`,
you'll need to load it along with a desired `Makie.jl` backend (Chapter -@sec:DataVisualizationMakie):

```julia
using AlgebraOfGraphics
using CairoMakie
```

## Layers {#sec:aog_layers}

We'll cover the **data layer** first,
which can be created with the `data` function:

```julia
data_layer = data(grades_2020())
```

As you can see, `data` takes any `DataFrame` and returns a `Layer` type.
You can see that we do not have any mapping, visual, or statistical transformation information yet.
That will need to be specified in different layer types with different functions.

> **_NOTE:_**
> `data` layers can use any [`Tables.jl`](https://github.com/JuliaData/Tables.jl/blob/main/INTEGRATIONS.md) data format,
> including `DataFrames` and `NamedTuples`.

Let's see how to encode data information in a **mapping layer** with the `mapping` function.
This function has the following signature:

```julia (eval=false)
mapping(
    x, y, z;
    color,
    size,
    ...
)
```

The positional arguments `x`, `y`, and `z` correspond to the X-, Y- and Z-axis mappings and the keyword arguments `color`, `size`, and so on, correspond to the aesthetics mappings.
The purpose of `mapping` is to encode in a `Layer` information about which columns of the underlying data `AlgebraOfGraphics.jl` will map onto the axes and other visualization aesthetics, e.g. color and size.
Let's use `mapping` to encode information regarding X- and Y-axis:

```julia
mapping_layer = mapping(:name, :grade_2020)
```

We pass the columns as `Symbol`s in a similar manner as we did for `DataFrames.jl` (Chapter -@sec:dataframes) and `DataFramesMeta.jl` (Chapter -@sec:dataframesmeta).
In the output, we see that we have successfully encoded both `:name` and `:grade_2020` columns as the X- and Y-axis, respectively.

Finally, we can use a **visual transformation layer** to encode which type of plot we want to make.
This is done with the `visual` function which takes a **`Makie.jl` plotting type** as a single positional argument.
All of the mappings specified in the mapping layer will be passed to the plotting type.

```julia
visual_layer = visual(BarPlot)
```

The `visual_layer` is a visual transformation layer that encodes information about which type of visual transformation you want to use in your visualization plus keyword arguments that might apply to the selected plotting type.

> **_NOTE:_**
> We are using the plotting _type_ (`BarPlot`) instead of the plotting _function_ (`barplot`).
> This is due to how `AlgebraOfGraphics.jl` works.
> You can see all of the available mappings for all of the plotting types by inspecting their functions either using Julia's help REPL, e.g. `?barplot`, or [`Makie.jl`'s documentation on plotting functions](https://docs.makie.org/stable/reference/plots/overview.html).

### Drawing Layers {#sec:aog_layers_draw}

Once we have all of the necessary layers we can fuse them together with `*` and apply the `draw` function to get a plot.
The **`draw` function** will use all of the information from the layer it is being supplied and will send it as **plotting instructions to the activated `Makie.jl` backend**:

```julia (label="fig:aog_basic", caption="AlgebraOfGraphics bar plot.", width="60%")
draw(data_layer * mapping_layer * visual_layer)
```

`AlgebraOfGraphics.jl` will automatically pass the underlying columns of the mapping layer from the data layer's `DataFrame` as the X- and Y-labels.

Note that you can just perform all of the `*` operations in a single expression if you don't want to create intermediate variables:

```julia (label="fig:aog_basic_verbose", caption="AlgebraOfGraphics bar plot from a single expression.", width="60%")
plt = data(grades_2020()) * mapping(:name, :grade_2020) * visual(BarPlot)
draw(plt)
```

### Mapping Layer Keyword Arguments {#sec:aog_layers_keyword}

Let's try to use other mappings such as the keyword arguments `color` and `dodge` in our bar plot,
since they are supported by the `BarPlot` plotting type.
First, let's revisit our example `all_grades()` data defined in Chapter -@sec:dataframes and add a `:year` column:

```julia
df = @transform all_grades() :year = ["2020", "2020", "2020", "2020", "2021", "2021", "2021"]
```

Now we can pass the `:year` column to be mapped as both a `color` and `dodge` aesthetic inside `mapping`:

```julia (label="fig:aog_color", caption="AlgebraOfGraphics bar plot with colors as year.", width="60%")
plt = data(df) *
    mapping(
        :name,
        :grade;
        color=:year,
        dodge=:year) *
    visual(BarPlot)
draw(plt)
```

`AlgebraOfGraphics.jl` creates for us a legend with the underlying information from the `color` mapping column inside the data layer's `DataFrame`.

### Transformations Inside Mapping Layers {#sec:aog_layers_transformations}

We can also perform **transformations** inside the `mapping` function.
It supports the `DataFrames.jl` minilanguage `source => transformation => target`,
where `source` is the original column name and `target` is a `String` representing the new desired label.
If we simply use `source => target`, the underlying transformation will be the `identity` function, i.e., no transformation is performed and the data is passed as it is.
Here's an example:

```julia (label="fig:aog_color_custom", caption="AlgebraOfGraphics bar plot with colors as year and custom labels.", width="60%")
plt = data(df) *
    mapping(
        :name => "Name",
        :grade => "Grade";
        color=:year => "Year",
        dodge=:year) *
    visual(BarPlot)
draw(plt)
```

Let's make use of the `transformation` in `source => transformation => target` to transform our grades scale from 0-10 to 0-100 and also our names to uppercase:

```julia (label="fig:aog_color_custom2", caption="AlgebraOfGraphics bar plot with colors as year, custom labels and transformations.", width="60%")
plt = data(df) *
    mapping(
        :name => uppercase => "Name",
        :grade => (x -> x*10) => "Grade";
        color=:year => "Year",
        dodge=:year) *
    visual(BarPlot)
draw(plt)
```

As you can see, we can pass both regular and anonymous functions.

> **_NOTE:_**
> By default `AlgebraOfGraphics.jl` transformations inside `mapping` are vectorized (broadcasted).
> Hence, we don't need to use the dot operator `.`.
