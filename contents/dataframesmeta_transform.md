## Column Transformation {#sec:dataframesmeta_transform}

```julia (editor=false, output=false)
using DataFramesMeta
import JDS
using JDS: grades_2020, grades_2021
df = JDS.all_grades()
```

Whereas the `@select` macro variants perform column selection,
the `@transform` macro variants do _not_ perform any column selection.
They can either _overwrite_ existing columns or _create_ new columns that will be added to the right of our `DataFrame`.

For example, the previous operation on `:grade` in the `all_grades()` data (@sec:dataframesmeta_select) can be invoked as a transformation with:

```julia
@rtransform df :grade_100 = :grade * 10
```

As you can see, `@transform` does not perform column selection,
and the `:grade_100` column is created as a new column and added to the right of our `DataFrame`.

`DataFramesMeta.jl` macros also support `begin ... end` blocks.
For example, suppose that you are creating two columns in a `@transform` macro:

```julia
@rtransform df :grade_100 = :grade * 10 :grade_5 = :grade / 2
```

It can be cumbersome and difficult to read the performed transformations.
To facilitate that, we can use `begin ... end` blocks and put one transformation per line:

```julia
@rtransform df begin
    :grade_100 = :grade * 10
    :grade_5 = :grade / 2
end
```

We can also use other columns in our transformations,
which makes `DataFramesMeta.jl` more appealing than `DataFrames.jl` due to the easier syntax.

First, let's revisit the left joined `DataFrame` from @sec:multiple_transform:

```julia
leftjoin(grades_2020(), grades_2021(); on=:name)
```

Additionally, we'll replace the missing values with `5.0` (@sec:missing).
Note the `!` in the in-place variant `@rtransform!`.
We use it inside a function, so that it only changes the `DataFrame` that the function has just made:

```julia
function leftjoined_grades()
    leftjoined = leftjoin(grades_2020(), grades_2021(); on=:name)
    @rtransform! leftjoined :grade_2021 = coalesce(:grade_2021, 5.0)
end
leftjoined = leftjoined_grades()
```

This is how you calculate the mean of grades in both years using `DataFramesMeta.jl`:

```julia
@rtransform leftjoined :mean_grades = (:grade_2020 + :grade_2021) / 2
```

This is how you would perform it in `DataFrames.jl`:

```julia
transform(leftjoined, [:grade_2020, :grade_2021] => ByRow((x, y) -> (x + y) / 2) => :mean_grades)
```

As you can see, the case for easier syntax is not hard to argue for `DataFramesMeta.jl`.
