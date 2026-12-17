## Macros {#sec:dataframesmeta_macros}

You might have noticed that all `DataFramesMeta.jl` commands start with an "at" `@` symbol.
These commands have a special category in the Julia language:
they are called **macros**.

> **_NOTE:_**
> Macros are a way to perform [metaprogramming](https://en.wikipedia.org/wiki/Metaprogramming) in Julia.
> We won't cover the basics of macros here.
> However, if you want to find out more,
> please check the [Julia documentation section on metaprogramming](https://docs.julialang.org/en/v1/manual/metaprogramming/)
> and [Julius Krumbiegel's blog post on Julia macros](https://jkrumbiegel.com/pages/2021-06-07-macros-for-beginners/).

`DataFramesMeta.jl` macros behave **similarly** to `DataFrames.jl` functions:

- they both take a `DataFrame` as a first positional argument
- they have in-place _mutating_ functions
  (as discussed in @sec:df_performance_inplace: the bang `!` functions)

Nevertheless, there are some **differences** between using `DataFrames.jl` functions versus `DataFramesMeta.jl` macros.

First, parentheses in macro calls are _optional_: you can use _spaces_ instead.
For example:

```julia (eval=false)
@select(df, :col)
```

is the same as:

```julia (eval=false)
@select df :col
```

We will be using the space syntax in this chapter.

Second, a macro works on the code that you write, before that code runs.
`DataFramesMeta.jl` reads a symbol such as `:col` inside the macro as a column name.
For example:

```julia (eval=false)
@select df :col
```

will always work because `:col` refers to the same column every time the code runs.

Now suppose that the name of the column is stored in a variable `col`.
Writing `@select df col` does not work, because the macro sees only the name `col`.
The column name stored in `col` is only known at _runtime_ (the time that Julia is executing code).
In `DataFramesMeta.jl`, this is solved by wrapping the parts of the command that need to be evaluated as ordinary Julia code with `$()`:

```julia (eval=false)
col = :col
@select df $(col)
```

This tells `DataFramesMeta.jl` to evaluate `col` and to select the column whose name it holds.
The column selectors `Not`, `Between`, `Cols` and `All` from @sec:select work in `@select` without `$()`, for example `@select df Not(:col)`.
Other selectors, such as regular expressions, need it: `@select df $(r"^col")`.

Third, most `DataFramesMeta.jl` macros have **two different versions**:
a **_column-wise_** and a **_row-wise_** form.
The column-wise form is the default form and passes each column to your code as a whole vector.
So your code must be vectorized itself, for example with the dot operator `.` (@sec:broadcasting).
The row-wise form has an `r` prefix (as in **r**ows).
There, your code works on the values of a single row, and `DataFramesMeta.jl` applies it to every row.
This has the same effect as adding the dot operator `.` to every operator and function call,
or as wrapping the function in `ByRow` from `DataFrames.jl`, which we saw in @sec:subset.

These 3 operations are equivalent:

```julia (eval=false)
# DataFrames.jl
transform(df, :col => ByRow(exp) => :col_exp)
```

```julia (eval=false)
# DataFramesMeta.jl column-wise (default)
@transform df :col_exp = exp.(:col)
```

```julia (eval=false)
# DataFramesMeta.jl row-wise with r prefix
@rtransform df :col_exp = exp(:col)
```

> **_NOTE:_**
> For most of the `DataFramesMeta.jl` macros we have four variants:
>
> - `@macro`: column-wise
> - `@rmacro`: row-wise
> - `@macro!`: column-wise in-place
> - `@rmacro!`: row-wise in-place
