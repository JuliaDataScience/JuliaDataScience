## CairoMakie.jl {#sec:cairomakie}

```julia (editor=false, output=false)
using CairoMakie
```

Let's start with our first plot: some scatter points with a line across them.
Remember, first we load the backend and activate it:

```julia
using CairoMakie
CairoMakie.activate!()
```

And then the plotting function, in this case `scatterlines(x,y)` for points
`x=1:10` and `y=1:10`:

```julia (label="fig:firstplot", caption="First plot.", width="60%")
fig = scatterlines(1:10, 1:10)
```

Note that the previous plot is the default output, which we will usually want to adjust with axis labels and a title.

Every plotting function like `scatterlines` creates and returns a new

- `Figure`
- `Axis`
- plot object

in a collection called `FigureAxisPlot`.
These are known as the non-mutating methods.
On the other hand, the mutating methods (e.g. `scatterlines!`, note the `!`) add a plot to an existing `Axis` (or to `current_axis()`) and return only the plot object.

The next question that one might have is: how do I change the color or the marker type?
This can be done via `attributes`, which we explain in the next section.

## Attributes {#sec:datavisMakie_attributes}

A custom plot can be created by using attributes, which we pass as keyword arguments.
The names of the attributes of a plotting function, such as `scatterlines`, are listed by `help_attributes`:

```julia
help_attributes(scatterlines)
```

The current value of an attribute is stored in the plot object, `pltobj`:

```julia
fig, ax, pltobj = scatterlines(1:10)
pltobj.color[]
```

Asking for help in the `REPL` as `?ablines` for any given plotting function will show you its attributes plus a short description on how to use that specific function.
In code, the `@doc` macro shows the same help.
For example, for `ablines`:

```julia
@doc ablines
```

Plot objects are not the only ones with attributes; in the next section we will see that the `Axis` and `Figure` objects have them too.