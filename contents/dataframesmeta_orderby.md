## Row Sorting {#sec:dataframesmeta_orderby}

```julia (editor=false, output=false)
using DataFramesMeta
using Statistics
import JDS
leftjoined = leftjoin(JDS.grades_2020(), JDS.grades_2021(); on=:name)
@rtransform! leftjoined :grade_2021 = coalesce(:grade_2021, 5)
```

**`DataFramesMeta.jl` has a macro for sorting rows: `@orderby`**.
`@orderby` does not have an in-place or vectorized variant.

Let's sort our `leftjoined` by grade in 2021:

```julia
@orderby leftjoined :grade_2021
```

By default, `@orderby` will sort in ascending order.
But you can change this to decreasing order with the minus sign `-` in front of the column:

```julia
@orderby leftjoined -:grade_2021
```

Like all the other `DataFramesMeta.jl` macros,
`@orderby` also supports multiple operations inside a `begin ... end` statement:

```julia
@orderby leftjoined begin
    :grade_2021
    :name
end
```

Here, we are sorting first by grade in 2020 then by name.
Both in ascending order.
