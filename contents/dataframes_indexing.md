## Index and Summarize

```julia (editor=false, output=false)
using DataFrames
import JDS
using JDS: grades_2020
```

Let's go back to the example `grades_2020()` data defined in @sec:dataframes:

```julia
grades_2020()
```

To summarize each column, `describe` returns a `DataFrame` with one row for each column of the data:

```julia
describe(grades_2020())
```

For the numeric column `:grade_2020`, we get the mean, minimum, median and maximum.
For the text column `:name`, the mean and median are left empty, and the minimum and maximum are the first and last names in alphabetical order.
The `:nmissing` column counts the `missing` values in each column (@sec:missing).

To retrieve a **vector** for `name`, we can access the `DataFrame` with the `.`, as we did previously with `struct`s in @sec:struct:

```julia
function names_grades1()
    df = grades_2020()
    df.name
end
names_grades1() # hide
```

or we can index a `DataFrame` much like an `Array` with symbols and special characters.
The **second index is the column indexing**:

```julia
function names_grades2()
    df = grades_2020()
    df[!, :name]
end
names_grades2() # hide
```

Note that `df.name` is exactly the same as `df[!, :name]`, which you can verify yourself by doing:

```
julia> df = DataFrame(name=["Alice"]);

julia> @edit df.name
```

In both cases, it gives you the column `:name`.
There also exists `df[:, :name]` which copies the column `:name`.
In most cases, `df[!, :name]` is the best bet since it is more versatile and does not copy the column.

For any **row**, say the second row, we can use the **first index as row indexing**:

```julia
df = grades_2020()
df[2, :]
```

or create a function to give us any row `i` we want:

```julia
function grade_2020(i::Int)
    df = grades_2020()
    df[i, :]
end
grade_2020(2) # hide
```

We can also get only the `name` column for the first 2 rows using **slicing** (again similar to an `Array`):

```julia
grades_indexing(df) = df[1:2, :name]
grades_indexing(grades_2020()) # hide
```

If we assume that all names in the table are unique, we can also write a function to obtain the grade for a person via their `name`.
To do so, we convert the table back to one of Julia's basic data structures (see @sec:data_structures) which is capable of creating mappings, namely `Dict`s:

```julia (output=text)
function grade_2020(name::String)
    df = grades_2020()
    dic = Dict(zip(df.name, df.grade_2020))
    dic[name]
end
grade_2020("Bob") # hide
```

which works because `zip` loops through `df.name` and `df.grade_2020` at the same time like a "zipper":

```julia
df = grades_2020()
collect(zip(df.name, df.grade_2020))
```

However, converting a `DataFrame` to a `Dict` is only useful when the elements are unique.
Generally that is not the case and that's why we need to learn how to `filter` a `DataFrame`.

## Filter and Subset {#sec:filter_subset}

There are two ways to remove rows from a `DataFrame`: `filter` (@sec:filter) and `subset` (@sec:subset).
`filter` was added earlier to `DataFrames.jl` and is more consistent with syntax from Julia's `Base`, so we start discussing `filter` first.
`subset` is newer and often more convenient, and it is the one we recommend (@sec:subset shows why).

### Filter {#sec:filter}

From this point on, we start to get into the more powerful features of `DataFrames.jl`.
To do this, we need to learn some functions, such as `select` and `filter`.
But don't worry!
It might be a relief to know that the **general design goal of `DataFrames.jl` is to keep the number of functions that a user has to learn to a minimum[^verbs]**.

[^verbs]: According to Bogumił Kamiński (lead developer and maintainer of `DataFrames.jl`) on Discourse (<https://discourse.julialang.org/t/pull-dataframes-columns-to-the-front/60327/5>).

Like before, we start from the `grades_2020()` data:

```julia
grades_2020()
```

We can filter rows by using `filter(source => f::Function, df)`.
Note how this function is very similar to the function `filter(f::Function, V::Vector)` from Julia's `Base` module.
This is because `DataFrames.jl` uses **multiple dispatch** (see @sec:multiple_dispatch) to define a new method of `filter` that accepts a `DataFrame` as argument.

At first sight, defining and working with a function `f` for filtering can be a bit difficult in practice.
Hold tight: that effort pays off, since **it is a very powerful way of filtering data**.
As a simple example, we can create a function `equals_alice` that checks whether its input equals "Alice":

```julia (output=text)
equals_alice(name::String) = name == "Alice"
equals_alice("Bob") # hide
```

```julia (output=text)
equals_alice("Alice")
```

Equipped with such a function, we can use it as our function `f` to keep only the rows for which `name` equals "Alice":

```julia
filter(:name => equals_alice, grades_2020())
```

Note that this doesn't only work for `DataFrame`s, but also for vectors:

```julia
filter(equals_alice, ["Alice", "Bob", "Dave"])
```

We can make it a bit less verbose by using an **anonymous function** (see @sec:function_anonymous):

```julia
filter(n -> n == "Alice", ["Alice", "Bob", "Dave"])
```

which we can also use on `grades_2020`:

```julia
filter(:name => n -> n == "Alice", grades_2020())
```

To recap, this function call can be read as "for each element in the column `:name`, let's call the element `n`, check whether `n` equals Alice".
For some people, this is still too verbose.
Luckily, Julia has added a _partial function application_ of `==`.
The details are not important -- just know that you can use it just like any other function:

```julia
filter(:name => ==("Alice"), grades_2020())
```

To get all the rows which are *not* Alice, `==` (equality) can be replaced by `!=` (inequality) in all previous examples:

```julia
filter(:name => !=("Alice"), grades_2020())
```

Now, to show **why functions are so powerful**, we can come up with a slightly more complex filter.
In this filter, we want to have the people whose names start with A or B **and** have a grade above 6:

```julia (output=false)
function complex_filter(name, grade)::Bool
    interesting_name = startswith(name, 'A') || startswith(name, 'B')
    interesting_grade = 6 < grade
    interesting_name && interesting_grade
end
```

```julia
filter([:name, :grade_2020] => complex_filter, grades_2020())
```

### Subset {#sec:subset}

Like `select` (@sec:select) and `transform` (@sec:transform), `subset` uses the `source => function` syntax, and it has a `skipmissing` keyword argument that makes it easier to work with missing values (@sec:missing).
In contrast to `filter`, `subset` works on complete columns instead of rows or single values.
If we want to use our earlier defined functions, we should wrap them inside `ByRow`, which turns a function on single values into a function on whole columns:

```julia
subset(grades_2020(), :name => ByRow(equals_alice))
```

Also note that the `DataFrame` is now the first argument `subset(df, args...)`, whereas in `filter` it was the second one `filter(f, df)`.
The reason for this is that Julia defines filter as `filter(f, V::Vector)` and `DataFrames.jl` chose to maintain consistency with existing Julia functions that were extended to the `DataFrame` type by multiple dispatch.

> **_NOTE:_**
> Most native `DataFrames.jl` functions, including `subset`, have a **consistent function signature that always takes a `DataFrame` as first argument**.

Just like with `filter`, we can also use anonymous functions inside `subset`:

```julia
subset(grades_2020(), :name => ByRow(name -> name == "Alice"))
```

Or, the partial function application for `==`:

```julia
subset(grades_2020(), :name => ByRow(==("Alice")))
```

Finally, let's show the real power of `subset`.
First, we create a dataset with some missing values:

```julia (label="tbl:salaries", caption="Salaries.")
function salaries()
    name = ["John", "Hank", "Karen", "Zed"]
    salary = [1_900, 2_800, 2_800, missing]
    DataFrame(; name, salary)
end
salaries() # hide
```

This data is about a plausible situation where you want to figure out your colleagues' salaries, and haven't figured it out for Zed yet.
Even though we don't want to encourage these practices, we suspect it is an interesting example.
Suppose we want to know who earns more than 2000.
If we use `filter`, without taking the `missing` values into account, it will fail:

```julia (error=true)
filter(:salary => >(2_000), salaries())
```

`subset` will also fail, but it will fortunately point us towards an easy solution:

```julia (error=true)
subset(salaries(), :salary => ByRow(>(2_000)))
```

So, we just need to pass the keyword argument `skipmissing=true`:

```julia
subset(salaries(), :salary => ByRow(>(2_000)); skipmissing=true)
```

With more than one condition, `subset` keeps only the rows that meet all of them:

```julia
subset(salaries(), :salary => ByRow(>(2_000)), :name => ByRow(startswith("K")); skipmissing=true)
```
