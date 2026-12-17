## Groupby and Combine {#sec:groupby_combine}

```julia (editor=false, output=false)
using DataFrames
using Statistics
import JDS
using JDS: grades_2020, grades_2021
```

In the R programming language, @wickham2011split has popularized the so-called split-apply-combine strategy for data transformations.
In essence, this strategy **splits** a dataset into distinct groups, **applies** one or more functions to each group, and then **combines** the results.
`DataFrames.jl` fully supports split-apply-combine.
We will use the student grades example like before.
Suppose that we want to know each student's mean grade:

```julia
function all_grades()
    df1 = grades_2020()
    df1 = select(df1, :name, :grade_2020 => :grade)
    df2 = grades_2021()
    df2 = select(df2, :name, :grade_2021 => :grade)
    rename_bob2(data_col) = replace.(data_col, "Bob 2" => "Bob")
    df2 = transform(df2, :name => rename_bob2 => :name)
    return vcat(df1, df2)
end
all_grades() # hide
```

`all_grades` puts the grades of both years in one table.
It renames both grade columns to `:grade`, corrects the name "Bob 2" in the 2021 table to "Bob" (see @sec:join), and stacks the two tables on top of each other with `vcat`.

The strategy is to **split** the dataset into distinct students, **apply** the mean function to each student, and **combine** the result.

The split is called `groupby` and we give as second argument the column that we want to split the dataset by:

```julia (output=text)
groupby(all_grades(), :name)
Text(string(groupby(all_grades(), :name))) # hide
```

We apply the `mean` function from Julia's standard library `Statistics` module:

```julia
using Statistics
```

To apply this function, use the `combine` function:

```julia
gdf = groupby(all_grades(), :name)
combine(gdf, :grade => mean)
```

Imagine having to do this without the `groupby` and `combine` functions.
We would need to loop over our data to split it up into groups, then loop over each split to apply a function, **and** finally loop over each group to gather the final result.
Therefore, the split-apply-combine technique is a great one to know.

### Multiple Columns {#sec:groupby_combine_multiple_source}

But what if we want to apply a function to multiple columns of our dataset?

```julia
group = [:A, :A, :B, :B]
X = 1:4
Y = 5:8
df = DataFrame(; group, X, Y)
```

This is accomplished in a similar manner:

```julia
gdf = groupby(df, :group)
combine(gdf, [:X, :Y] .=> mean; renamecols=false)
```

Note that we've used the dot `.` operator before the right arrow `=>` to indicate that the `mean` has to be applied to each of the columns `[:X, :Y]` separately.

To apply several functions in sequence, a simple way is to create a function that does all of them.
For instance, for a series of values, let's first take the `mean` followed by `round` to a whole number (also known as an integer `Int`):

```julia
gdf = groupby(df, :group)
rounded_mean(data_col) = round(Int, mean(data_col))
combine(gdf, [:X, :Y] .=> rounded_mean; renamecols=false)
```
