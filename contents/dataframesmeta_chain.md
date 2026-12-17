## Piping Operations {#sec:dataframesmeta_chain}

```julia (editor=false, output=false)
using DataFramesMeta
using Statistics
import JDS
leftjoined = leftjoin(JDS.grades_2020(), JDS.grades_2021(); on=:name)
@rtransform! leftjoined :grade_2021 = coalesce(:grade_2021, 5.0)
```

R users are familiar with the pipe operator `%>%` which allows **chaining** operations together.
That means that the output of an operation will be used as input in the next operation and so on.

This can be accomplished with the `@chain` macro from `Chain.jl`, which `DataFramesMeta.jl` re-exports.
To use it, we start with `@chain` followed by the `DataFrame` and a `begin ... end` block.
The result of every operation inside the `begin ... end` block will be used as input for the next operation,
therefore chaining operations together.

Here is a simple example with a `groupby` followed by a `@combine`.
It uses the `leftjoined` data from @sec:dataframesmeta_transform, in which the missing 2021 grades were replaced by `5.0`:

```julia
@chain leftjoined begin
    groupby(:name)
    @combine :mean_grade_2020 = mean(:grade_2020)
end
```

> **_NOTE:_**
> `@chain` inserts the result of the previous operation as the first positional argument of the next one (use `_` to put it somewhere else).
> This is rarely a problem in `DataFrames.jl` and `DataFramesMeta.jl`,
> since the `DataFrame` is the first positional argument of almost every function (`filter` is an exception, see @sec:filter).

We can also nest as many `begin ... end` blocks as we want inside the operations:

```julia
@chain leftjoined begin
    groupby(:name)
    @combine begin
        :mean_grade_2020 = mean(:grade_2020)
        :mean_grade_2021 = mean(:grade_2021)
    end
end
```

To conclude, let's show a `@chain` example with most of the `DataFramesMeta.jl` macros we covered so far:

```julia
@chain leftjoined begin
    @rtransform begin
        :grade_2020 = :grade_2020 * 10
        :grade_2021 = :grade_2021 * 10
    end
    groupby(:name)
    @combine begin
        :mean_grade_2020 = mean(:grade_2020)
        :mean_grade_2021 = mean(:grade_2021)
    end
    @rtransform :mean_grades = (:mean_grade_2020 + :mean_grade_2021) / 2
    @rsubset :mean_grades > 50
    @orderby -:mean_grades
end
```
