# Building the book

The website is built by [BonitoBook](https://github.com/SimonDanisch/BonitoBook.jl)
with a small plugin for this book. The chapters are plain markdown files in
`contents/`, with Julia cells that run when the site is built.

| File | What it is |
|---|---|
| `contents/book.toml` | Title, the chapters in reading order, and the chapters not converted yet. The only list of chapters. |
| `contents/*.md` | The chapters, in the format below. |
| `contents/references.bib` | The bibliography. |
| `contents/.bonitobook/format.jl` | Parses a chapter and resolves references, citations and footnotes. Tested by `test/runtests.jl`. |
| `contents/.bonitobook/book.jl` | Runs the cells and lays out a page: table of contents, previous and next links, figures. |
| `contents/.bonitobook/style.jl` | The style sheet. It follows the reader's light or dark system setting. |
| `make.jl` | Builds the site, or serves a built one. |
| `images/` | Images used by the chapters, and the favicon. Copied to the site. |

## Build and preview

You need Julia 1.13. From the repository root:

```sh
julia --project -e 'using Pkg; Pkg.instantiate()'   # once
julia --project make.jl                              # build the site into build/
julia --project make.jl --serve                      # serve build/ at http://127.0.0.1:8000/
julia --project make.jl --serve --prefix /JuliaDataScience/   # as GitHub Pages serves it
julia --project test/runtests.jl                     # test the format
```

Building does not serve and serving does not build. Other options:

- `--only dataframes,data_vis_makie_layouts` builds only these chapters, plus the home and
  references pages. Chapter numbers and figure numbers stay the same as in a full build.
- `--out DIR` writes somewhere else than `build/`. make.jl refuses to empty a directory that
  it did not write.
- `--book FILE` builds another book, for example a small test book.
- `--port N` sets the port for `--serve`.

make.jl copies `contents/` to a temporary directory and works on the copy, because
BonitoBook rewrites the markdown files it loads, so a build never changes your files.
Each chapter's cells run in order, in a fresh module, with a fresh Makie theme and a
temporary working directory. Pages link to each other and to their assets with
relative paths, so the site works at `/` and under any prefix.

The build fails, printing every problem and exiting with status 1, when

- a cell throws and is not marked `error=true`, or is marked `error=true` and does not throw
  (the message names the file, line and cell: `contents/dataframes.md:42 (cell 3) threw ...`);
- a reference (`@sec:...`, `@fig:...`, `@tbl:...`) points to a label that does not exist;
- a page fails to render.

A reference to a chapter that is not converted yet prints as plain text, for example
"Section 4.10", and is listed as a note at the end of the build.

A full build of the five converted pages takes about 2.5 minutes. 1.5 of them go to the
home page, which loads the packages and draws the front cover.

## The chapter format

A chapter is CommonMark markdown with the additions below. The examples are taken from
the chapters.

### Julia cells

A fenced block whose language is `julia`, not indented, is a cell. It runs, and the reader
sees its code and then its output:

````markdown
```julia
df = grades_2020()
```
````

Options go in parentheses after `julia`. Values are bare words or double-quoted strings.

| Option | Values | Effect |
|---|---|---|
| `output` | `true` (default), `false`, `text` | Show the rich output, no output, or the plain-text `show` of the value (with `text`, also a value of `nothing` when the cell prints nothing). |
| `editor` | `true` (default), `false` | Show the code. With `editor=false`, only the output is shown. |
| `eval` | `true` (default), `false` | Run the cell. `eval=false` shows code that does not run. |
| `error` | `false` (default), `true` | The cell must throw; the error message is its output. |
| `label` | `fig:name` or `tbl:name` | Number the output as a figure or a table, so `@fig:name` can refer to it. |
| `caption` | text, may contain markdown and references | The caption under a figure or above a table. |
| `figure` | `static` (default), `webgl` | How a Makie figure is drawn; see below. |
| `width` | a CSS width, e.g. `"60%"` | The width of a figure. |
| `list` | `true`, `false` (default) | The cell is inside a list item; see below. |

````markdown
```julia (output=false)
function grades_array()
    name = ["Bob", "Sally", "Alice", "Hank"]
    (; name)
end
```

```julia (output=text)
row_alice()
```

```julia (eval=false)
CSV.write("grades.csv", df)
```

```julia (error=true)
sqrt(-1)
```

```julia (editor=false, label="tbl:grades_for_2020", caption="Grades for 2020.")
JDS.grades_for_2020()
```

```julia (label="fig:bubble", caption="Bubble plot.", width="60%")
function fig_bubbles(xyz)
    fig = Figure(size=(600, 400))
    scatter(fig[1, 1], xyz[:, 1], xyz[:, 2])
    fig
end
fig_bubbles(xyz) # hide
```
````

A line that ends in `# hide` runs but is not shown, as in the last cell. A cell whose last
line ends in `;` shows no value. What a cell prints is shown above its value.

A chapter usually starts with a hidden setup cell that loads what it needs, so that each
chapter stands alone:

````markdown
```julia (editor=false, output=false)
using DataFrames
import JDS
```
````

Data shared by many chapters, such as `JDS.grades_2020()`, stays in the `JDS` module in
`src/`. When a chapter shows a function's definition, the function is defined in the
chapter, as above, and not in `src/`.

To show the documentation of a function, use `@doc` (in the REPL: `?hidespines!`):

````markdown
```julia
@doc hidespines!
```
````

Fenced blocks in any other language (` ```plaintext`, ` ```sh`, a ` ```julia` block inside a
list) are shown and never run.

A cell can sit inside a list item: indent it like the item's text and give it `list=true`.
It runs in order with the other cells, and its code and output are shown inside the item:

````markdown
1. `lowercase`:

   ```julia (list=true, output=text)
   lowercase("Julia")
   ```
````

### Headings, references, citations and footnotes

```markdown
# DataFrames.jl {#sec:dataframes}        <- a chapter, numbered 4; its label is sec:dataframes
## Layouts {#sec:makie_layouts}          <- a section, 6.8
### Citation Info {-}                    <- not numbered

See @sec:makie_layouts.                  -> "See Section 6.8." (a link)
Section -@sec:makie_layouts.             -> "Section 6.8." (the number only)
see @fig:bubble and @tbl:TV_shows        -> "see Figure 8 and Table 1"

Julia is fast [@bezanson2017julia].      -> "Julia is fast (Bezanson et al. 2017)."
[see @domo2018data, p. 3; @two2020]      -> "(see Domo 2018, p. 3; Smith and Jones 2020)"
@bezanson2017julia showed that ...       -> "Bezanson et al. (2017) showed that ..."

A note^[Written inline.] and a named one[^n].

[^n]: Written below the paragraph.
```

Headings with a level of 3 or less are numbered like the first edition: `#` starts a
chapter, `##` a section, `###` a subsection. Figures and tables are numbered through the
whole book. A citation links to the references page, which lists every cited work.

### Images, math and HTML

```markdown
![Makie's logo.](images/logoMakie.png){#fig:logo width=30%}

Inline math $x^2$ and display math:

$$
\int_0^1 x \, dx = \frac{1}{2}
$$

<!-- a comment, not shown -->
<div class="note">Raw HTML is passed through.</div>
```

An image with a `#fig:` label becomes a numbered figure. Write image paths as
`images/name.png`; they are rewritten to work from every page.

### Chapter options

A chapter may start with front matter. Today the only key is the default for `figure`:

```markdown
---
figure: webgl
---
```

## How a figure is drawn

A cell whose value is a Makie `Figure`, a `FigureAxisPlot` (`lines(...)`), a `Scene`, or an
AlgebraOfGraphics `draw(...)` result is a figure.

- **`figure=static`, the default.** The figure is saved by CairoMakie as a PNG at twice
  its size and shown as an image. It looks like the first edition, loads fast, and has no
  limit on how many a page can have. Use it for every figure that does not need WebGL.
- **`figure=webgl`.** The figure is drawn by WGLMakie on a canvas, from data saved with the
  page. Use it for what CairoMakie cannot draw, such as volumes, and for 3D figures the
  reader should turn around. A static site has no Julia behind it, and that decides what
  the mouse can do. A 3D scene in an `LScene` rotates and zooms, because WGLMakie moves
  that camera in the browser. An `Axis3` and a 2D `Axis` stay fixed, because their
  interactions run in Julia. Browsers allow about 16 WebGL canvases per page; keep it to 8.
- **Interactive figures** are cells that return a Bonito `App` whose widgets drive the
  figure, wrapped in `Bonito.record_states`. The states are recorded when the site is
  built, so the slider works without Julia:

  ````markdown
  ```julia (figure=webgl)
  import Bonito
  Bonito.App() do session
      s = Bonito.Slider(1:10)
      points = map(n -> Point2f.(1:n, (1:n) .^ 2), s.value)
      fig, ax, _ = scatter(points; axis = (; limits = (0, 11, 0, 110)))
      Bonito.record_states(session, Bonito.DOM.div(s, fig))
  end
  ```
  ````

  Each recorded state is saved in the page, so keep the number of slider positions small.

A cell picks `static` or `webgl` with its `figure` option; a chapter can change the default
for its cells with `figure:` in its front matter. Which Makie backend a cell activates does
not decide how its figure appears on the site.

In dark mode, figures keep their own background and are dimmed slightly.

## Converting a chapter from Books.jl

1. Rewrite the chapter with the table below.
2. Remove the chapter from `unconverted` in `contents/book.toml`.
3. Build it alone, `julia --project make.jl --only name`, and read the page.
4. Move the functions that the chapter shows from `src/` into its cells, and delete them from
   `src/` when no other chapter uses them (`grep -rw name contents src`).

| Books.jl | New format |
|---|---|
| ` ```jl` with `sco(s)` or `@sco f()` (code and output) | ` ```julia` with the code; for `@sco f()`, the definition of `f` followed by `f() # hide` |
| `sc(s)` or `@sc f()` (code only) | ` ```julia (output=false)` |
| `scob(s)`, `sco(s; process=string, post=output_block)` (plain-text output) | ` ```julia (output=text)` |
| ` ```jl` with only an expression, e.g. `JDS.grades_for_2020()` (output only) | ` ```julia (editor=false)` |
| `sce(s)` (expected error) | ` ```julia (error=true)` |
| `Options(x; label="name", caption="...")` | `(label="fig:name", caption="...")` or `(label="tbl:name", ...)` |
| `link_attributes = "width=60%"` | `(width="60%")` |
| `without_caption_label(x)`, `process=without_caption_label` | drop it: unlabelled output has no caption |
| `CairoMakie.activate!() # hide`, `GLMakie.activate!()` | drop it; use `figure=webgl` if WebGL is needed |
| `help(f)` (fails on Julia 1.13) | `@doc f` |
| `# hide` | the same |
| ` ```{=html}` block | the HTML, written directly |
| ` ```{=comment}` block | `<!-- ... -->` |
| a plain ` ``` ` block of Julia meant to run, e.g. `using Dates` | ` ```julia` |
| a ` ```julia` block meant only to be read | ` ```julia (eval=false)` |
| inline `` `jl expr` `` | a cell |
| a ` ```jl` block indented inside a list item | the same with `list=true`, e.g. ` ```julia (list=true)`, indented the same |
| `output_block_inside_tempdir(f)` | not needed: cells already run in a temporary directory; use `(output=text)` |
| `@sec:x`, `@fig:x`, `@tbl:x`, `[@key]`, `@key`, `^[...]`, `[^x]` | the same |
| `{#sec:x}`, `{-}`, `![..](..){#fig:x}` | the same |
