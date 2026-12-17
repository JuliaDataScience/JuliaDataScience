## Column Selection {#sec:dataframesmeta_select}

```julia (editor=false, output=false)
using DataFramesMeta
import JDS
using JDS: all_grades
```

Let's revisit our example `all_grades()` data defined in @sec:groupby_combine:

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

`@select` also accepts column selectors (@sec:select) such as `Not`:

```julia
@select df Not(:grade)
```

The `DataFramesMeta.jl` syntax, for some users, is easier and more intuitive than the `DataFrames.jl` mini-language `source => transformation => target`.
The mini-language is replaced by `target = transformation(source)`.

Suppose that you want to represent the grades as a number between 0 and 100:

```julia
@select df :grade_100 = :grade .* 10
```

Of course, the `.*` can be omitted by using the row-wise form of the macro, `@rselect`:

```julia
@rselect df :grade_100 = :grade * 10
```
