## Row Selection {#sec:dataframesmeta_subset}

```julia (editor=false, output=false)
using DataFramesMeta
using Statistics
import JDS
df = JDS.all_grades()
```

We already covered two macros that operate on _columns_, `@select` and `@transform`.

Now let's cover the macro for **selecting _rows_: `@subset`**.
It follows the same principles we've seen so far with `DataFramesMeta.jl`,
_except_ that the **operation must return a Boolean value** (`true` or `false`) for row selection.

As in @sec:dataframesmeta_select, `df` holds the `all_grades()` data.
Let's keep the grades above 7:

```julia
@rsubset df :grade > 7
```

As you can see, `@subset` also has a row-wise variant, `@rsubset`.
Sometimes we want to mix and match vectorized and non-vectorized function calls.
For instance, suppose that we want to keep only the grades above the mean grade:

```julia
@subset df :grade .> mean(:grade)
```

For this, we need a `@subset` macro with the `>` operator vectorized,
since we want an element-wise comparison,
but the `mean` function needs to operate on the whole column of values.

`@subset` also supports multiple operations inside a `begin ... end` block, and it keeps only the rows that meet all of them:

```julia
@rsubset df begin
    :grade > 7
    startswith(:name, "A")
end
```

Unlike the `subset` function (@sec:subset), `@subset` and `@rsubset` drop the rows for which a condition is `missing`, as if you had passed `skipmissing=true`.
