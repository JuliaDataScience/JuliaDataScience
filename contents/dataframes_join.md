## Join {#sec:join}

```julia (editor=false, output=false)
using DataFrames
import JDS
using JDS: grades_2020, grades_2021
```

At the start of this chapter, we showed multiple tables.
However, we haven't talked about combining tables yet, which we will do in this section.
In `DataFrames.jl`, combining multiple tables is done via _joins_.
Joins are extremely powerful, but it might take a while to wrap your head around them.
It is not necessary to know the joins below by heart, because the [`DataFrames.jl` documentation](https://DataFrames.juliadata.org/stable/man/joins/), along with this book, will list them for you.
But, it's essential to know that joins exist.
If you ever find yourself looping over rows in a `DataFrame` and comparing them with other data, then you probably need one of the joins below.

In @sec:dataframes, we introduced the grades for 2020 with `grades_2020`:

```julia
grades_2020()
```

Now, we're going to combine `grades_2020` with grades from 2021:

```julia
grades_2021()
```

Note that "Bob 2" is the same student as "Bob": his name was typed inconsistently in the 2021 file, so the joins below treat the two names as different students.

To do this, we are going to use joins.
`DataFrames.jl` lists no fewer than seven kinds of join.
This might seem daunting at first, but hang on because they are all useful and we will showcase them all.

### innerjoin {#sec:innerjoin}

The first is **`innerjoin`**.
Suppose that we have two datasets `A` and `B` with respectively columns `A_1, A_2, ..., A_n` and `B_1, B_2, ..., B_m` **and** one of the columns has the same name, say `A_1` and `B_1` are both called `:id`.
Then, the inner join on `:id` will go through all the elements in `A_1` and compare them to the elements in `B_1`.
If the elements are **the same**, then it will add all the information from `A_2, ..., A_n` and `B_2, ..., B_m` after the `:id` column.

Okay, so no worries if you didn't get this description.
The result on the grades datasets looks like this:

```julia
innerjoin(grades_2020(), grades_2021(); on=:name)
```

Note that only "Sally" and "Hank" are in both datasets.
The name _inner_ join makes sense since, in mathematics, the _set intersection_ is defined by "all elements in $A$, that are also in $B$, or all elements in $B$ that are also in $A$".

### outerjoin {#sec:outerjoin}

Maybe you're now thinking "aha, if we have an _inner_, then we probably also have an _outer_".
Yes, you've guessed right!

The **`outerjoin`** is much less strict than the `innerjoin` and just takes any row it can find which contains a name in **at least one of the datasets**:

```julia
outerjoin(grades_2020(), grades_2021(); on=:name)
```

So, this method can create `missing` data even though none of the original datasets had missing values.

### crossjoin {#sec:crossjoin}

We get even more rows if we use the **`crossjoin`**.
This gives the **Cartesian product of the rows**, which is basically multiplication of rows, that is, it combines every row of the first table with every row of the second:

```julia (error=true)
crossjoin(grades_2020(), grades_2021(); on=:id)
```

Oops.
Since `crossjoin` doesn't take the elements in the row into account, we don't need to specify the `on` argument for what we want to join:

```julia (error=true)
crossjoin(grades_2020(), grades_2021())
```

Oops again.
This is a very common error with `DataFrame`s and joins.
The tables for the 2020 and 2021 grades have a duplicate column name, namely `:name`.
Like before, the error that `DataFrames.jl` outputs shows a simple suggestion that might fix the issue.
We can just pass `makeunique=true` to solve this:

```julia
crossjoin(grades_2020(), grades_2021(); makeunique=true)
```

So, now, we have one row for each combination of a row from the 2020 table with a row from the 2021 table.
For direct queries, such as "who has the highest grade?", the Cartesian product is usually not so useful, but for "statistical" queries, it can be.

### leftjoin and rightjoin {#sec:leftjoin_rightjoin}

**More useful for scientific data projects are the `leftjoin` and `rightjoin`**.
The left join gives all the elements in the _left_ `DataFrame`:

```julia
leftjoin(grades_2020(), grades_2021(); on=:name)
```

Here, the grades 2021 table has no row for "Bob" or "Alice", so that's why there are also `missing` elements.
Note also that the rows are not in the order of the left `DataFrame`: by default, the order of the rows in the result of a join is not defined.
Pass `order=:left` to keep the order of the left `DataFrame`.
The right join does sort of the opposite:

```julia
rightjoin(grades_2020(), grades_2021(); on=:name)
```

Now, grades in 2020 are missing.

Note that **`leftjoin(A, B) != rightjoin(B, A)`**, because the order of the columns will differ.
For example, compare the output below to the previous output:

```julia
leftjoin(grades_2021(), grades_2020(); on=:name)
```

### semijoin and antijoin {#sec:semijoin_antijoin}

Lastly, we have the **`semijoin`** and **`antijoin`**.

The semi join is even more restrictive than the inner join.
It returns **only the elements from the left `DataFrame` which are in both `DataFrame`s**.
This is like a combination of the left join with the inner join.

```julia
semijoin(grades_2020(), grades_2021(); on=:name)
```

The opposite of the semi join is the anti join.
It returns **only the elements from the left `DataFrame` which are *not* in the right `DataFrame`**:

```julia
antijoin(grades_2020(), grades_2021(); on=:name)
```
