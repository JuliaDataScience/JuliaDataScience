## Data Summaries {#sec:dataframesmeta_combine}

```julia (editor=false, output=false)
using DataFramesMeta
using Statistics
import JDS
leftjoined = leftjoin(JDS.grades_2020(), JDS.grades_2021(); on=:name)
@rtransform! leftjoined :grade_2021 = coalesce(:grade_2021, 5)
```

Similar to the `combine` `DataFrames.jl` function (@sec:groupby_combine),
`DataFramesMeta.jl` has a **`@combine` macro**.

```julia
@combine leftjoined :mean_grade_2020 = mean(:grade_2020)
```

`@combine` also supports multiple operations inside a `begin ... end` statement:

```julia
@combine leftjoined begin
    :mean_grade_2020 = mean(:grade_2020)
    :mean_grade_2021 = mean(:grade_2021)
end
```

Most of the time we would use `@combine` in a grouped dataframe by pairing it with `groupby`:

```julia
gdf = groupby(leftjoined, :name)
@combine gdf begin
    :mean_grade_2020 = mean(:grade_2020)
    :mean_grade_2021 = mean(:grade_2021)
end
```
