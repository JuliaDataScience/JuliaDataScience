## Data Summaries {#sec:dataframesmeta_combine}

```julia (editor=false, output=false)
using DataFramesMeta
using Statistics
import JDS
using JDS: all_grades
leftjoined = leftjoin(JDS.grades_2020(), JDS.grades_2021(); on=:name)
@rtransform! leftjoined :grade_2021 = coalesce(:grade_2021, 5.0)
```

Similar to the `combine` `DataFrames.jl` function (@sec:groupby_combine),
`DataFramesMeta.jl` has a **`@combine` macro**.
We use it on the `leftjoined` data from @sec:dataframesmeta_transform, in which the missing 2021 grades were replaced by `5.0`:

```julia
@combine leftjoined :mean_grade_2020 = mean(:grade_2020)
```

`@combine` also supports multiple operations inside a `begin ... end` block:

```julia
@combine leftjoined begin
    :mean_grade_2020 = mean(:grade_2020)
    :mean_grade_2021 = mean(:grade_2021)
end
```

Most of the time we would use `@combine` on a grouped `DataFrame` by pairing it with `groupby`.
`leftjoined` has one row for each student, so grouping it by `:name` would give groups of a single row.
Instead, we use `all_grades()` from @sec:groupby_combine, which has one row for each grade that a student got in 2020 or 2021:

```julia
gdf = groupby(all_grades(), :name)
@combine gdf begin
    :mean_grade = mean(:grade)
    :n_grades = length(:grade)
end
```
