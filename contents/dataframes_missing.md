## Missing Data {#sec:missing}

```julia (editor=false, output=false)
using DataFrames
using Statistics
```

This section covers **three** ways to **handle missing values** in `DataFrames.jl`:

1. **filtering missing** values with `ismissing` and `dropmissing`
1. **filling or replacing missing** values with `coalesce`
1. **skipping over missing** values with `skipmissing`

First, we need a `DataFrame` with some missing values to showcase these approaches:

```julia
df_missing = DataFrame(;
    name=[missing, "Sally", "Alice", "Hank"],
    age=[17, missing, 20, 19],
    grade_2020=[5.0, 1.0, missing, 4.0],
)
```

This is the same `DataFrame` as @tbl:grades_for_2020, but with some `missing` values added.

### `Missing` Type {#sec:missing_type}

Some languages have several types to represent missing values.
One such example is R which uses `NA`, `NA_integer_`, `NA_real_`, `NA_character_`, and `NA_complex_`.
**Julia**, on the contrary, has **only one**: `Missing`.

```julia
typeof(missing)
```

As you can see, `missing` is an instance of the type `Missing`.

> **_NOTE:_**
> The [Julia Style Guide](https://docs.julialang.org/en/v1/manual/style-guide/)
> recommends camel case for types and modules (see @sec:notation),
> which is why the type is called `Missing`.

The first thing we need to cover for `missing` values is that they **propagate through several operations**.
For example, addition, subtraction, multiplication, and division:

```julia
missing + 1
```

```julia
missing - 1
```

```julia
missing * 1
```

```julia
missing / 1
```

They also propagate **through equality and comparison operators**:

```julia
missing == 1
```

```julia
missing == missing
```

```julia
missing > 1
```

```julia
missing > missing
```

That's why we need to be very cautious when comparing and testing equalities in the presence of `missing` values.
**To test whether a value is `missing`, use the `ismissing` function instead**.
To compare values that may be `missing`, use `isequal`, which treats `missing` as an ordinary value: `isequal(missing, missing)` is `true`.

### Filtering Missing Values {#sec:missing_filter}

Most of the time we want to **remove missing values from our data**.

Removing `missing` values can be done in two ways:

1. **`dropmissing` function** applied to a whole `DataFrame` or a subset of its columns.
1. **`ismissing` function** applied to a filtering procedure (see @sec:filter_subset).

The `dropmissing` function takes as first positional argument a `DataFrame`,
and as an optional second argument either a single column or a vector of columns from which you want to remove the missing data.

By default, if you do not pass columns as the second positional argument,
it removes every row that contains a `missing` value:

```julia
dropmissing(df_missing)
```

Since 3 out of 4 rows had at least one `missing` value, we get back a `DataFrame` with a single row as a result.

However, if we specify column(s) as the second positional argument to `dropmissing`,
the resulting `DataFrame` will only drop rows that have `missing` values in the specified column(s).

Here's a single column with a `Symbol`:

```julia
dropmissing(df_missing, :name)
```

And now multiple columns with a vector of `Symbol`s:

```julia
dropmissing(df_missing, [:name, :age])
```

> **_NOTE:_**
> You can use any of the _column selectors_ described in @sec:select for the second positional argument of `dropmissing`.

The `ismissing` function tests whether a value is of type `Missing`, returning `true` or `false`.

You can use negation `!` to use it both ways:

- `ismissing` to just keep the `missing` values.
- `!ismissing` to keep anything but the `missing` values.

```julia
filter(:name => ismissing, df_missing)
```

```julia
filter(:name => !ismissing, df_missing)
```

With `subset` (@sec:subset), we wrap the function in `ByRow`:

```julia
subset(df_missing, :name => ByRow(!ismissing))
```

### Filling or Replacing Missing Values {#sec:missing_filling}

A common data wrangling pattern is to **replace or fill missing values**.

Like SQL (and R's `dplyr`), Julia has the `coalesce` function.
We often use it in a broadcasted way over an array to fill all `missing` values with a specific value.

Here's an example of a vector containing two `missing` values:

```julia
coalesce.([missing, "some value", missing], "zero")
```

You can see that `coalesce` replaces `missing` values with `"zero"`.

We can also use it in `transform` (@sec:transform):

```julia
transform(df_missing, :name => ByRow(x -> coalesce(x, "John Doe")); renamecols=false)
```

### Skipping over Missing Values {#sec:missing_skip}

As we saw in @sec:groupby_combine, we can use `combine` to apply summarizing functions to data.
However, as explained, **`missing` values propagate through most operations in Julia**.
Suppose you want to calculate the mean of the `:grade_2020` column in `df_missing`:

```julia
combine(df_missing, :grade_2020 => mean)
```

You can skip missing values by wrapping the data in `skipmissing` before summarizing it:

```julia
combine(df_missing, :grade_2020 => mean ∘ skipmissing)
```

> **_NOTE:_**
> We are using the function composition operator `∘` (which you can type with `\circ<TAB>`) to compose two functions into one.
> It is just like the mathematical operator:
>
> $$(f \circ g)(x) = f(g(x))$$
>
> Hence, `(mean ∘ skipmissing)(x)` becomes `mean(skipmissing(x))`.
