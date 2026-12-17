## A Makie Recipe for a DataFrame {#sec:recipe_df}

```julia (editor=false, output=false)
using CairoMakie
import Makie
using DataFrames: DataFrame
import Random
Random.seed!(123)
```

Unlike other libraries that already support a wide set of input formats via recipes, e.g. `Plots.jl`, in `Makie.jl` most of the time we need to pass the raw data to functions.
However, we can also define our own `recipe` in `Makie.jl`.
A `recipe` is your own custom plotting type command.
Recipes only depend on `Makie.jl`, so you can define plotting rules for your own types without depending on a backend. This is especially useful if you want to include your own plotting commands in one of your own packages.
However, in order for them to work you will still need to use one of the backends, such as `GLMakie.jl` or `CairoMakie.jl`.

As an example we will code a small **full recipe** for a `DataFrame`. Please refer to the [documentation](https://docs.makie.org/stable/explanations/recipes.html) for more details.

A Makie `recipe` consists of two parts, a plot `type` name defined via `@recipe` and a custom `Makie.plot!` method which creates the actual plot via plotting functions already defined.

```julia (output=false)
@recipe(DfPlot, df) do scene
    Attributes(
        x = :A,
        y = :B,
        c = :C,
        color = :red,
        colormap = :plasma,
        markersize = 20,
        marker = :rect,
        label = "",
    )
end
```

Note that the macro `@recipe` will automatically create two new functions for us, `dfplot` and `dfplot!`, all lowercase from our type `DfPlot`.
The first one will create a complete new figure whereas the second one will plot into the current axis or an axis of your choosing.
By default, it plots the columns `:A`, `:B` and `:C` of a `DataFrame`, and the attributes `x`, `y` and `c` let us choose other columns.
Now, let's take care of our plot definition.
We will do a simple scatter plot:

```julia
import Makie
```

```julia (output=false)
function Makie.plot!(p::DfPlot{<:Tuple{<:DataFrame}})
    df = p[:df][]
    x = getproperty(df, p[:x][])
    y = getproperty(df, p[:y][])
    c = getproperty(df, p[:c][])
    scatter!(p, x, y; color = c, markersize = p[:markersize][],
        colormap = p[:colormap][], marker = p[:marker][],
        colorrange = extrema(c), label = p[:label][])
    return p
end
```

Note the extra `[]` at the end of each variable.
The arguments and attributes of a plot in Makie can change after the plot is created, and `[]` reads their current value.
Because we read each value only once, this simple recipe does not update when its inputs change.
See [observables](https://docs.makie.org/stable/explanations/observables.html) to know more.
Now, we apply our new plotting function to the following `DataFrame`:

```julia (output=false)
df_recipe = DataFrame(A=randn(10), B=randn(10), C=rand(10))
```

```julia (label="fig:dfRecipe", caption="DataFrames recipe.", width="60%")
fig, ax, obj = dfplot(df_recipe; label = "test")
axislegend()
Colorbar(fig[1,2], obj)
fig
```

The named attributes in the recipe allow us to pass custom names to our new plotting function. Namely:

```julia (output=false)
df_names = DataFrame(a1=rand(100), a2=rand(100), a3=rand(100))
```

and:

```julia (label="fig:dfRecipeArgs", caption="DataFrames recipe with arguments.", width="60%")
dfplot(df_names; x = :a1, y = :a2, c = :a3, marker = 'o',
    axis = (; aspect=1, xlabel = "a1", ylabel = "a2"),
    figure = (; backgroundcolor = :grey90))
```

Note that now we are calling by name each column as well as the marker type, allowing us to use this definition for different DataFrames.
Additionally, the usual keyword arguments, such as `axis` or `figure`, also work!
