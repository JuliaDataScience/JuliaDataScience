## Select {#sec:select}

```julia (editor=false, output=false)
using DataFrames
using Dates
using CategoricalArrays
import JDS
```

Whereas **`filter` removes rows**, **`select` removes columns**.
However, `select` is much more versatile than just removing columns, as we will discuss in this section.
First, let's create a dataset with multiple columns:

```julia (label="tbl:responses", caption="Responses.")
function responses()
    id = [1, 2]
    q1 = [28, 61]
    q2 = [:us, :fr]
    q3 = ["F", "B"]
    q4 = ["B", "C"]
    q5 = ["A", "E"]
    DataFrame(; id, q1, q2, q3, q4, q5)
end
responses() # hide
```

Here, the data represents answers for five questions (`:q1`, `:q2`, ..., `:q5`) in a given questionnaire.
We will start by "selecting" a few columns from this dataset.
As usual, we use **symbols** to specify columns:

```julia
select(responses(), :id, :q1)
```

We can also use **strings** if we want:

```julia
select(responses(), "id", "q1", "q2")
```

Additionally, we can use **regular expressions** with [Julia's regex string literal](https://docs.julialang.org/en/v1/manual/strings/#man-regex-literals).
Julia has special string literals, where a prefix before the quotes changes what is built.
For example, the regex string literal can be created with `r"..."` where `...` is the regular expression.
Suppose you only want to select the columns that start with `q`:

```julia
select(responses(), r"^q")
```

> **_NOTE:_**
> We won't cover regular expressions in this book, but you are encouraged to learn about them.
> To build and test regular expressions interactively, we advise using online tools such as <https://regex101.com/>.

To select **everything _except_ one or more columns**, use **`Not`** with either a single column:

```julia
select(responses(), Not(:q5))
```

Or, with multiple columns:

```julia
select(responses(), Not([:q4, :q5]))
```

It's also fine to mix and match columns that we want to preserve with columns that we do `Not` want to select:

```julia
select(responses(), :q5, Not(:q5))
```

Note how `:q5` is now the first column in the `DataFrame` returned by `select`.
There is a more clever way to achieve the same using `:`.
The colon `:` can be thought of as "all the columns that we didn't include yet".
For example:

```julia
select(responses(), :q5, :)
```

Or, to put `:q5` at the second position[^sudete]:

[^sudete]: thanks to Sudete on Discourse (<https://discourse.julialang.org/t/pull-dataframes-columns-to-the-front/60327/4>) for this suggestion.

```julia
select(responses(), 1, :q5, :)
```

> **_NOTE:_**
> As you might have observed, there are several ways to select a column.
> These are known as [_column selectors_](https://bkamins.github.io/julialang/2021/02/06/colsel.html).
>
> We can use:
>
> - **`Symbol`**: `select(df, :col)`
> - **`String`**: `select(df, "col")`
> - **`Integer`**: `select(df, 1)`
> - **`Regex`**: `select(df, r"RegEx")`
> - **`Not`**: `select(df, Not(:col))`
> - **`:`**, all the columns that we didn't include yet: `select(df, :col, :)`
> - **`Vector`** of the above: `select(df, [:col1, :col2])`

Even renaming columns is possible via `select` using the **`source => target`** pair syntax:

```julia
select(responses(), 1 => "participant", :q1 => "age", :q2 => "nationality")
```

Additionally, thanks to the "splat" operator `...` (see @sec:splat), we can also write:

```julia
renames = (1 => "participant", :q1 => "age", :q2 => "nationality")
select(responses(), renames...)
```

## Types and Categorical Data {#sec:types}

As discussed in @sec:load_save, `CSV.jl` will do its best to guess the type of each column.
However, this won't always work perfectly.
In this section, we show why suitable types are important and we fix wrong data types.
To be more clear about the types, we show the text output for `DataFrame`s instead of a pretty-formatted table.
In this section, we work with the following dataset:

```julia (output=text)
function wrong_types()
    id = 1:4
    date = ["28-01-2018", "03-04-2019", "01-08-2018", "22-11-2020"]
    age = ["adolescent", "adult", "infant", "adult"]
    DataFrame(; id, date, age)
end
wrong_types() # hide
```

`sort(df, :col)` sorts the rows of `df` by the column `:col`.
Because the date column has the wrong type, sorting won't work correctly:

```julia (output=text)
sort(wrong_types(), :date)
```

To fix the sorting, we can use the `Dates` module from Julia's standard library as described in @sec:dates:

<!--
Not using `transform(df, :date => str2date; renamecols=false)`, because it's less readable.
-->

```julia (output=text)
function fix_date_column(df::DataFrame)
    strings2dates(dates::Vector) = Date.(dates, dateformat"dd-mm-yyyy")
    dates = strings2dates(df[!, :date])
    df[!, :date] = dates
    df
end
fix_date_column(wrong_types()) # hide
```

Now, sorting will work as intended:

```julia (output=text)
df = fix_date_column(wrong_types())
sort(df, :date)
```

For the age column, we have a similar problem:

```julia (output=text)
sort(wrong_types(), :age)
```

This isn't right, because an infant is younger than adults and adolescents.
The solution for this issue and any sort of categorical data is to use `CategoricalArrays.jl`.

### CategoricalArrays.jl {#sec:categoricalarrays}

```julia
using CategoricalArrays
```

With the `CategoricalArrays.jl` package, we can add levels that represent the ordering of our categorical variable to our data:

```julia (output=text)
function fix_age_column(df)
    levels = ["infant", "adolescent", "adult"]
    ages = categorical(df[!, :age]; levels, ordered=true)
    df[!, :age] = ages
    df
end
fix_age_column(wrong_types()) # hide
```

> **_NOTE:_**
> Note that we are passing the argument `ordered=true` which tells `CategoricalArrays.jl`'s `categorical` function that our categorical data is "ordered".
> Without this, bigger/smaller comparisons such as `<` would throw an error.

Now, we can sort the data correctly on the age column:

```julia (output=text)
df = fix_age_column(wrong_types())
sort(df, :age)
```

Because we have defined convenient functions, we can now define our fixed data by just performing the function calls:

```julia (output=text)
function correct_types()
    df = wrong_types()
    df = fix_date_column(df)
    df = fix_age_column(df)
end
correct_types() # hide
```

Since age in our data is ordinal (`ordered=true`), we can properly compare categories of age:

```julia (output=text)
df = correct_types()
a = df[3, :age]
b = df[2, :age]
a < b
```

which would give wrong comparisons if the element type were strings:

```julia (output=text)
"infant" < "adult"
```
