## Variable Transformations {#sec:transform}

```julia (editor=false, output=false)
using DataFrames
import JDS
using JDS: grades_2021
```

<!--
We need to cover `ifelse` and `case_when`
-->

In @sec:filter, we saw that `filter` works by taking one or more source columns and filtering them by applying a "filtering" function.
To recap, here's an example of filter using the `source => f::Function` syntax: `filter(:name => name -> name == "Alice", df)`.

In @sec:select, we saw that `select` can take one or more source columns and put them into one or more target columns `source => target`.
Again, to recap, here's an example: `select(df, :name => :people_names)`.

In this section, we discuss how to **transform** variables, that is, how to **modify data**.
In `DataFrames.jl`, the syntax is `source => transformation => target`.

Like before, we use the `grades_2020` dataset:

```julia
function grades_2020()
    name = ["Sally", "Bob", "Alice", "Hank"]
    grade_2020 = [1, 5, 8.5, 4]
    DataFrame(; name, grade_2020)
end
grades_2020() # hide
```

Suppose we want to increase all the grades in `grades_2020` by 1.
First, we define a function that takes as argument a vector of data and returns all of its elements increased by 1.
Then we use the `transform` function from `DataFrames.jl` that, like most native `DataFrames.jl` functions, takes a `DataFrame` as first argument followed by the transformation syntax:

```julia
plus_one(grades) = grades .+ 1
transform(grades_2020(), :grade_2020 => plus_one)
```

Here, the `plus_one` function receives the whole `:grade_2020` column.
That is the reason why we've added the broadcasting "dot" `.` before the plus `+` operator.
For a recap on broadcasting please see @sec:broadcasting.

Like we said above, the `DataFrames.jl` mini-language is always `source => transformation => target`.
So, if we want the output column to keep its original name, we can do:

```julia
transform(grades_2020(), :grade_2020 => plus_one => :grade_2020)
```

We can also use the keyword argument `renamecols=false`:

```julia
transform(grades_2020(), :grade_2020 => plus_one; renamecols=false)
```

The same transformation can also be written with `select` as follows:

```julia
select(grades_2020(), :, :grade_2020 => plus_one => :grade_2020)
```

where the `:` means "all the columns that we didn't include yet" as described in @sec:select.
Alternatively, you can also use Julia's broadcasting and modify the column `:grade_2020` by accessing it with `df.grade_2020`:

```julia
df = grades_2020()
df.grade_2020 = plus_one.(df.grade_2020)
df
```

But, although the last example is easier since it builds on more native Julia operations, **we strongly advise using the functions provided by `DataFrames.jl` in most cases because they are more capable and easier to work with.**

### Multiple Transformations {#sec:multiple_transform}

To show how to transform two columns at the same time, we use the left joined data from @sec:join:

```julia
leftjoined = leftjoin(grades_2020(), grades_2021(); on=:name)
```

With this, we can add a column saying whether someone was approved by the criterion that at least one of their grades was above 5.5:

```julia
pass(A, B) = [5.5 < a || 5.5 < b for (a, b) in zip(A, B)]
transform(leftjoined, [:grade_2020, :grade_2021] => pass => :pass)
```

Bob's `:pass` is `missing`, because his 2020 grade is below 5.5 and the 2021 table has no grade for "Bob".

We can clean up the outcome and put the logic in a function to get a list of all the approved students:

```julia
function only_pass()
    leftjoined = leftjoin(grades_2020(), grades_2021(); on=:name)
    pass(A, B) = [5.5 < a || 5.5 < b for (a, b) in zip(A, B)]
    leftjoined = transform(leftjoined, [:grade_2020, :grade_2021] => pass => :pass)
    passed = subset(leftjoined, :pass; skipmissing=true)
    return passed.name
end
only_pass() # hide
```
