## Piping Operations {#sec:dataframesmeta_chain}

```julia (editor=false, output=false)
using DataFramesMeta
using Statistics
using JDS: all_grades
```

R users are familiar with the pipe operator `%>%` which allows **chaining** operations together.
That means that the output of an operation will be used as input in the next operation and so on.

This can be accomplished with the `@chain` macro from `Chain.jl`, which `DataFramesMeta.jl` re-exports.
To use it, we start with `@chain` followed by the `DataFrame` and a `begin ... end` block.
The result of every operation inside the `begin ... end` block will be used as input for the next operation,
therefore chaining operations together.

Here is a simple example with a `groupby` followed by a `@combine`.
It uses `all_grades()` from @sec:groupby_combine, which has one row for each grade that a student got in 2020 or 2021:

```julia
@chain all_grades() begin
    groupby(:name)
    @combine :mean_grade = mean(:grade)
end
```

> **_NOTE:_**
> `@chain` inserts the result of the previous operation as the first positional argument of the next one (use `_` to put it somewhere else).
> This is rarely a problem in `DataFrames.jl` and `DataFramesMeta.jl`,
> since the `DataFrame` is the first positional argument of almost every function (`filter` is an exception, see @sec:filter).

We can also nest as many `begin ... end` blocks as we want inside the operations:

```julia
@chain all_grades() begin
    groupby(:name)
    @combine begin
        :mean_grade = mean(:grade)
        :n_grades = length(:grade)
    end
end
```

To conclude, let's show a `@chain` example with most of the `DataFramesMeta.jl` macros we covered so far:

```julia
@chain all_grades() begin
    @rtransform :grade = :grade * 10
    groupby(:name)
    @combine begin
        :mean_grade = mean(:grade)
        :n_grades = length(:grade)
    end
    @rsubset :mean_grade > 50
    @orderby -:mean_grade
end
```
