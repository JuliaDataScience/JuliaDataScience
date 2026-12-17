## Row Sorting {#sec:dataframesmeta_orderby}

```julia (editor=false, output=false)
using DataFramesMeta
using Statistics
import JDS
leftjoined = leftjoin(JDS.grades_2020(), JDS.grades_2021(); on=:name)
@rtransform! leftjoined :grade_2021 = coalesce(:grade_2021, 5.0)
```

**`DataFramesMeta.jl` has a macro for sorting rows: `@orderby`**.
It corresponds to the `sort` function from `DataFrames.jl` (@sec:types).
`@orderby` has a row-wise variant, `@rorderby`, but no in-place variant.

We use the `leftjoined` data from @sec:dataframesmeta_transform, in which the missing 2021 grades were replaced by `5.0`.
Let's sort it by grade in 2021:

```julia
@orderby leftjoined :grade_2021
```

By default, `@orderby` will sort in ascending order.
But you can change this to descending order with the minus sign `-` in front of the column:

```julia
@orderby leftjoined -:grade_2021
```

Like all the other `DataFramesMeta.jl` macros,
`@orderby` also supports multiple operations inside a `begin ... end` block:

```julia
@orderby leftjoined begin
    :grade_2021
    :name
end
```

Here, we are sorting first by grade in 2021 and then by name, both in ascending order.
