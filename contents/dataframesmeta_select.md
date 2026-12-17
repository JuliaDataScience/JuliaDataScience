## Column Selection {#sec:dataframesmeta_select}

```julia (editor=false, output=false)
using DataFramesMeta
import JDS
using JDS: all_grades
```

Let's revisit our example `all_grades()` data defined in Chapter -@sec:dataframes:

```julia
df = all_grades()
```

The `DataFramesMeta.jl` `@select` macro is similar to the `select` `DataFrames.jl` function.
It performs **column selection**:

```julia
@select df :name
```

We can add as many columns as we want to `@select`:

```julia
@select df :name :grade
```

To use the column selectors (@sec:select), you need to wrap them inside `$()`:

```julia
@select df $(Not(:grade))
```

The `DataFramesMeta.jl` syntax, for some users, is easier and more intuitive than the `DataFrames.jl`'s minilanguage `source => transformation => target`.
The minilanguage is replaced by `target = transformation(source)`.

Suppose that you want to represent the grades as a number between 0 and 100:

```julia
@select df :grade_100 = :grade .* 10
```

Of course, the `.*` can be omitted by using the vectorized form of the macro, `@rselect`:

```julia
@rselect df :grade_100 = :grade * 10
```
