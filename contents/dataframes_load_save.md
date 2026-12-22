## Load and Save Files {#sec:load_save}

```julia (editor=false, output=false)
using DataFrames
using CSV
using XLSX:
    eachtablerow,
    readxlsx,
    writetable
import JDS
using JDS: grades_2020
```

Having only data inside Julia programs and not being able to load or save it would be very limiting.
Therefore, we start by mentioning how to store files to and load files from disk.
We focus on CSV, see @sec:csv, and Excel, see @sec:excel, file formats since those are the most common data storage formats for tabular data.

### CSV {#sec:csv}

**C**omma-**s**eparated **v**alues (CSV) files are a very effective way to store tables.
CSV files have two advantages over other data storage files.
First, they do exactly what the name indicates they do, namely storing values by separating them using commas `,`.
This acronym is also used as the file extension.
So, be sure that you save your files using the `.csv` extension such as `myfile.csv`.
To demonstrate how a CSV file looks, we can add the [`CSV.jl`](https://csv.juliadata.org/stable/) package using the `Pkg` REPL mode (@sec:project_management_creating):

```julia-repl
julia> ]

pkg> add CSV
```

and load it via:

```julia
using CSV
```

We can now use the `grades_2020()` data from @sec:dataframes:

```julia
grades_2020()
```

and read it from a file after writing it:

```julia (output=false)
function write_grades_csv()
    path = "grades.csv"
    CSV.write(path, grades_2020())
end
```

```julia (output=text)
path = write_grades_csv()
read(path, String)
Text(read(path, String)) # hide
```

Here, we also see the second benefit of the CSV data format: the data can be read by using a simple text editor.
This differs from many alternative data formats which require proprietary software, such as Excel.

This works wonders, but what if our data **contains commas `,`** as values?
If we were to naively write data with commas, it would make the files very hard to convert back to a table.
Luckily, `CSV.jl` handles this for us automatically.
Consider the following data with commas `,`:

```julia (label="tbl:grades_with_commas", caption="Grades with commas.")
function grades_with_commas()
    df = grades_2020()
    df[3, :name] = "Alice,"
    df
end
grades_with_commas() # hide
```

If we write this, we get:

```julia (output=text)
function write_comma_csv()
    path = "grades-commas.csv"
    CSV.write(path, grades_with_commas())
end
path = write_comma_csv()
read(path, String)
Text(read(path, String)) # hide
```

So, `CSV.jl` adds quotation marks `"` around the comma-containing values.
Another common way to solve this problem is to write the data to a **t**ab-**s**eparated **v**alues (TSV) file format.
This assumes that the data doesn't contain tabs, which holds in most cases.

Note that TSV files can also be read using a simple text editor, and these files use the `.tsv` extension.

```julia (output=text)
function write_comma_tsv()
    path = "grades-comma.tsv"
    CSV.write(path, grades_with_commas(); delim='\t')
end
read(write_comma_tsv(), String)
Text(read("grades-comma.tsv", String)) # hide
```

You will also find CSV-like text files that use other delimiters, such as semicolons ";", spaces "&nbsp;", or even something as unusual as "π".

```julia (output=text)
function write_space_separated()
    path = "grades-space-separated.csv"
    CSV.write(path, grades_2020(); delim=' ')
end
read(write_space_separated(), String)
Text(read("grades-space-separated.csv", String)) # hide
```

By convention, it's still best to give files with special delimiters, such as ";", the `.csv` extension.

Loading CSV files using `CSV.jl` is done in a similar way.
You can use `CSV.read` and specify in what kind of format you want the output.
We specify a `DataFrame`.

```julia
path = write_grades_csv()
CSV.read(path, DataFrame)
```

Conveniently, `CSV.jl` will automatically infer column types for us:

```julia (output=text)
path = write_grades_csv()
df = CSV.read(path, DataFrame)
```

The `:name` column has type `DataString` instead of `String`; the table header shortens the name to `DataStri…`.
`CSV.jl` stores text in this compact string type, which comes from the [`DataStrings.jl`](https://github.com/JuliaData/DataStrings.jl) package.
A `DataString` works like any other string, and `String(x)` converts one for a function that insists on a `String`.
If you want `String` columns from the start, pass `stringtype=String` to `CSV.read`.

It works even for far more complex data:

```julia (output=text)
my_data = """
    a,b,c,d,e
    Kim,2018-02-03,3,4.0,2018-02-03T10:00:00
    """
path = "my_data.csv"
write(path, my_data)
df = CSV.read(path, DataFrame)
```

Column `:e` holds a date with a time.
`CSV.jl` reads it as a `Timestamp` from the [`Durations.jl`](https://github.com/JuliaData/Durations.jl) package, and `DateTime(x)` converts one to the `DateTime` type that we saw in @sec:dates_types.

These CSV basics should cover most use cases.
For more information, see the [`CSV.jl` documentation](https://csv.juliadata.org/stable/) and especially the [`CSV.read` docstring](https://csv.juliadata.org/stable/reference/#CSV.read).

### Excel {#sec:excel}

There are multiple Julia packages to read Excel files.
In this book, we will only look at [`XLSX.jl`](https://github.com/JuliaData/XLSX.jl).
`XLSX.jl` is written in pure Julia, which makes it easy for us to inspect and understand what's going on under the hood.

Load `XLSX.jl` via:

```julia
using XLSX:
    eachtablerow,
    readxlsx,
    writetable
```

`writetable` accepts a `DataFrame`, so we can easily write the grades to an Excel file.
We pass `overwrite=true` because `writetable` refuses to replace a file that already exists:

```julia (output=false)
function write_grades_xlsx()
    path = "grades.xlsx"
    writetable(path, grades_2020(); overwrite=true)
    path
end
```

When reading it back, we will see that `XLSX.jl` puts the data in an `XLSXFile` type and we can access the desired `sheet` much like a `Dict`:

```julia
path = write_grades_xlsx()
xf = readxlsx(path)
```

```julia
xf = readxlsx(write_grades_xlsx())
sheet = xf["Sheet1"]
DataFrame(eachtablerow(sheet))
```

Notice that we cover just the basics of `XLSX.jl`, but more powerful usage and customizations are available.
For more information and options, see the [`XLSX.jl` documentation](https://juliadata.org/XLSX.jl/stable/).
