## Performance {#sec:df_performance}

```julia (editor=false, output=false)
using DataFrames
using CSV
using CategoricalArrays
import JDS
using JDS: responses
```

So far, we haven't thought about making our `DataFrames.jl` code **fast**.
Like everything in Julia, `DataFrames.jl` can be really fast.
In this section, we will give some performance tips and tricks.

### In-place Operations {#sec:df_performance_inplace}

Like we explained in @sec:function_bang, functions that end with a bang `!` are a common pattern to denote functions that modify one or more of their arguments.
In the context of high performance Julia code, this *means* that **functions** with `!` will just change in-place the objects that we have supplied as arguments.

Almost all the `DataFrames.jl` functions that we've seen have a \"`!` twin\".
For example, `filter` has an *in-place* `filter!`, `select` has `select!`, `subset` has `subset!`, `dropmissing` has `dropmissing!`, and so on.
Notice that these functions **do not** return a new `DataFrame`, but instead they **update** the `DataFrame` that they act upon.
Additionally, `DataFrames.jl` (version 1.3 onwards) supports in-place `leftjoin` with the function `leftjoin!`.
This function updates the left `DataFrame` with the joined columns from the right `DataFrame`.
There is a caveat: each row of the left table must match *at most* one row in the right table.

If you want the highest speed and performance in your code and you no longer need the original `DataFrame`, you should use the `!` functions instead of regular `DataFrames.jl` functions.

Let's go back to the example of the `select` function at the beginning of @sec:select.
Here is the responses `DataFrame`:

```julia
responses()
```

Now, let's perform the selection with the `select` function, like we did before:

```julia
select(responses(), :id, :q1)
```

And here is the _in-place_ function:

```julia
select!(responses(), :id, :q1)
```

The `@allocated` macro tells us how much memory was allocated.
In other words, **how much new information the computer had to store in its memory while running the code**.
The first time a function runs, Julia compiles it, and `@allocated` would count the memory used for compiling too.
So we run each function once before we measure it.
Let's see how they will perform:

```julia (output=text)
select(responses(), :id, :q1)
df = responses()
@allocated select(df, :id, :q1)
```

```julia (output=text)
select!(responses(), :id, :q1)
df = responses()
@allocated select!(df, :id, :q1)
```

As we can see, `select!` allocates less than `select`.
So, it should be faster, while consuming less memory.

### Copying Versus Not Copying Columns {#sec:df_performance_df_copy}

There are **two ways to access a DataFrame column**.
They differ in what they return: one returns the column itself without copying it and the other creates a whole new column by copying the original column.

The first way uses the regular dot `.` operator followed by the column name, like in `df.col`.
This kind of access **does not copy** the column `col`.
Instead, `df.col` returns the original column itself, without performing any allocation.
Additionally, the syntax `df.col` is the same as `df[!, :col]` with the bang `!` as the row selector.

The second way to access a `DataFrame` column is the `df[:, :col]` with the colon `:` as the row selector.
This kind of access **does copy** the column `col`, so beware that it may produce unwanted allocations.

As before, let's try out these two ways to access a column in the responses `DataFrame`, running each once before we measure it:

```julia (output=text)
df = responses()
df[:, :id]
@allocated col = df[:, :id]
```

```julia (output=text)
df = responses()
df[!, :id]
@allocated col = df[!, :id]
```

When we access a column without copying it we are making zero allocations and our code should be faster.
So, if you don't need a copy, always access your `DataFrame`'s columns with `df.col` or `df[!, :col]` instead of `df[:, :col]`.

### CSV.read Versus CSV.File {#sec:df_performance_csv_read_file}

If you take a look at the help output for `CSV.read`, you will see that `CSV.read` is a convenience function that accepts the same keyword arguments as `CSV.File`.
Both `CSV.read` and `CSV.File` will read the contents of a CSV file, but they differ in the default behavior.
**`CSV.read`, by default, will not make copies** of the incoming data.
Instead, `CSV.read` will pass all the data to the second argument (known as the "sink").

So, something like this:

```julia (eval=false)
df = CSV.read("file.csv", DataFrame)
```

will pass all the incoming data from `file.csv` to the `DataFrame` sink, thus returning a `DataFrame` type that we store in the `df` variable.

For the case of **`CSV.File`**, the syntax is slightly different.
We need to wrap anything that `CSV.File` returns in a `DataFrame` constructor function:

```julia (eval=false)
df = DataFrame(CSV.File("file.csv"))
```

Or, with the pipe `|>` operator:

```julia (eval=false)
df = CSV.File("file.csv") |> DataFrame
```

Here, the default behavior is the opposite: **the `DataFrame` constructor makes a copy of every column** that `CSV.File` has read, unless you pass `copycols=false`.
So, if you want the most performance, you would definitely use `CSV.read` instead of `CSV.File`.
That's why we only covered `CSV.read` in @sec:csv.

### CSV.jl Multiple Files {#sec:df_performance_csv_multiple}

Now let's turn our attention to `CSV.jl`.
Specifically, the case when we have multiple CSV files to read into a single `DataFrame`.
`CSV.read` accepts a vector of strings representing filenames.
Without it, we would need to read each file and then concatenate the results vertically into a single `DataFrame`.
To exemplify, the code below reads from multiple CSV files and then concatenates them vertically using `vcat` into a single `DataFrame` with the `reduce` function:

```julia (eval=false)
files = filter(endswith(".csv"), readdir())
df = reduce(vcat, CSV.read(file, DataFrame) for file in files)
```

One additional trait is that `reduce` will not parallelize because it needs to keep the order of `vcat` which follows the same ordering of the `files` vector.

With this functionality in `CSV.jl` we simply pass the `files` vector into the `CSV.read` function:

```julia (eval=false)
files = filter(endswith(".csv"), readdir())
df = CSV.read(files, DataFrame)
```

When Julia is started with more than one thread, `CSV.jl` spreads the work over them: many files are parsed several at a time, and a few big files are each split into chunks that are parsed at the same time.
The results are then concatenated into a single `DataFrame`.
So, with many files, we have the **additional benefit of reading several of them at the same time**, which we don't have with the `reduce` option.

### CategoricalArrays.jl Compression {#sec:df_performance_categorical_compression}

If you are handling data with a lot of categorical values, that is, a lot of columns with textual data that represent categories, you would probably benefit from using `CategoricalArrays.jl` compression.

By default, **`CategoricalArrays.jl` will use an unsigned integer of size 32 bits `UInt32` to represent the underlying categories**:

```julia (output=text)
typeof(categorical(["A", "B", "C"]))
```

This means that `CategoricalArrays.jl` can represent up to $2^{32}$ different categories in a given vector or column, which is a huge value (close to 4.3 billion).
You probably would never need to have this sort of capacity in dealing with regular data[^bigdata].
That's why `categorical` has a `compress` argument that accepts either `true` or `false` to determine whether or not the underlying categorical data is compressed.
If you pass **`compress=true`, `CategoricalArrays.jl` will try to compress the underlying categorical data to the smallest possible representation in `UInt`**.
For example, the previous `categorical` vector would be represented as an unsigned integer of size 8 bits `UInt8` (mostly because this is the smallest unsigned integer available in Julia):

[^bigdata]: also notice that `compress=true` picks the smallest type that fits the categories the data has now. `UInt8` can hold at most 255 categories, so adding more categories later throws an error.

```julia (output=text)
typeof(categorical(["A", "B", "C"]; compress=true))
```

What does this all mean?
Suppose you have a big vector.
For example, a vector with one million entries, but only 4 underlying categories: A, B, C, or D.
If you do not compress the resulting categorical vector, you will have one million entries stored as `UInt32`.
On the other hand, if you do compress it, you will have one million entries stored instead as `UInt8`.
By using the `Base.summarysize` function we can get the underlying size, in bytes, of a given object.
So let's quantify how much more memory we would need to have if we did not compress our one-million-element categorical vector:

```julia
using Random
```

```julia (output=text)
one_mi_vec = rand(["A", "B", "C", "D"], 1_000_000)
Base.summarysize(categorical(one_mi_vec))
```

About 4 million bytes, or 4 MB.
Don't get us wrong, this is a good improvement over the raw string size:

```julia (output=text)
Base.summarysize(one_mi_vec)
```

We reduced 50% of the raw data size by using the default `CategoricalArrays.jl` underlying representation as `UInt32`.

Now let's see how we would fare with compression:

```julia (output=text)
Base.summarysize(categorical(one_mi_vec; compress=true))
```

We reduced the size to 25% (one quarter) of the uncompressed categorical vector, and to one eighth of the raw strings, without losing information.
Our compressed categorical vector now has about 1 million bytes, or 1 MB.

So whenever possible, in the interest of performance, consider using `compress=true` in your categorical data.
