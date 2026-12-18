# Building the book

The website is built by [BonitoBook](https://github.com/SimonDanisch/BonitoBook.jl)
with a small plugin for this book. The chapters are plain markdown files in
`contents/`, with Julia cells that run when the site is built.

| File | What it is |
|---|---|
| `contents/book.toml` | Title and the chapters in reading order. The only list of chapters. |
| `contents/*.md` | The chapters, in the format below. |
| `contents/references.bib` | The bibliography. |
| `contents/.bonitobook/format.jl` | Parses a chapter and resolves references, citations and footnotes. Tested by `test/runtests.jl`. |
| `contents/.bonitobook/book.jl` | Runs the cells and lays out a page: table of contents, previous and next links, figures. |
| `contents/.bonitobook/style.jl` | The style sheet. It follows the reader's light or dark system setting, or the theme they chose with the button on the page. |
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

The site is served at <https://juliadatascience.com>. make.jl copies the `CNAME` file from the
root of the repository into the site, and the pages link to each other with relative paths,
so the same build also works under a path such as `/JuliaDataScience/`.
Each chapter's cells run in order, in a fresh module, with a fresh Makie theme and a
temporary working directory. Pages link to each other and to their assets with
relative paths, so the site works at `/` and under any prefix.

A pull request from a branch of this repository also gets a preview of the whole site at
`https://pr-<number>.juliadatascience.pages.dev`. GitHub links to it from the pull request
as a deployment. A pull request from a fork has the built site as the `site` artifact of
its CI run instead.

The build fails, printing every problem and exiting with status 1, when

- a cell throws and is not marked `error=true`, or is marked `error=true` and does not throw
  (the message names the file, line and cell: `contents/dataframes.md:42 (cell 3) threw ...`);
- a reference (`@sec:...`, `@fig:...`, `@tbl:...`), in the text or in a caption, points to a label that does not exist;
- a page fails to render.

With `--only`, a reference to a chapter that is left out prints as plain text, for
example "Section 4.10", and is listed as a note at the end of the build.

A full build takes about 10 minutes. The first 1.5 go to the home page, which loads the
packages and draws the front cover, and 3 go to the cheat sheets.

The first edition had one page per section, named after the section's label: `sec:join`
was `join.html`. A full build writes a small page at each of those addresses that sends
the reader to the section's new place, so old links keep working.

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
| `output` | `true` (default), `false`, `text` | Show the rich output, no output, or the plain-text `show` of the value (with `text`, also a value of `nothing` when the cell prints nothing). `false` also hides what the cell prints. |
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

Headings with a level of 4 or less are numbered like the first edition: `#` starts a
chapter, `##` a section, `###` a subsection. Chapters and sections appear in the table of
contents on every page; a page's subsections appear there while the reader is on it.
Figures and tables are numbered through the whole book. A citation links to the
references page, which lists every cited work. Footnotes are numbered in the order they
appear, and a named footnote may be defined anywhere in its chapter.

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

A comment that starts a line hides everything up to its `-->`, cells included, so a cell
can be switched off by putting a comment around it. Text in a code block or a code span
is an example: its headings, labels, references, citations and footnotes are left alone.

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
  The book has no such figure yet. With Bonito 5.3 and WGLMakie 0.13 the recorded slider
  moves the figure but logs `Maximum call stack size exceeded` in the browser console at
  every step, so try one with the console open before you add it.

A cell picks `static` or `webgl` with its `figure` option; a chapter can change the default
for its cells with `figure:` in its front matter. Which Makie backend a cell activates does
not decide how its figure appears on the site.

In dark mode, figures keep their own background and are dimmed slightly.

A page follows the reader's system setting. The button with the moon or the sun shows the
other theme, and the browser remembers that choice for the whole book. A choice that is the
same as the system setting is not kept, so that reader follows the system again.
