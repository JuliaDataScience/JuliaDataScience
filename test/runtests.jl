# Tests of the chapter format (contents/.bonitobook/format.jl) and of the document around a page.
# Run with `julia --project test/runtests.jl` or `julia --project -e 'using Pkg; Pkg.test()'`.
using Test

include(joinpath(@__DIR__, "..", "contents", ".bonitobook", "format.jl"))
using .JDSFormat
using .JDSFormat: parse_info, cell_options, map_text, map_lines, slugify, Context,
    footnotes_html, caption_html, bib_sortkey

const BIB = """
@article{bezanson2017julia,
  title   = {Julia: {{A}} Fresh Approach to Numerical Computing},
  author  = {Bezanson, Jeff and Edelman, Alan and Karpinski, Stefan and Shah, Viral B},
  year    = {2017},
  volume  = {59},
  number  = {1},
  pages   = {65--98},
  journal = {SIAM review}
}
@misc{domo2018data,
  title  = "Data Never Sleeps 6.0",
  author = {Domo},
  url    = {https://example.com/x.pdf},
  month  = aug,
  year   = {2018}
}
@book{two2020,
  title     = {A Book},
  author    = {Ann Smith and Bob Jones},
  publisher = {Press},
  year      = 2020
}
"""

@testset "cell options" begin
    @test parse_info("julia") == ("julia", Dict{String,String}())
    lang, d = parse_info("""julia (output=false, caption="A, \\"quoted\\" caption", label=fig:x)""")
    @test lang == "julia"
    @test d == Dict("output" => "false", "caption" => "A, \"quoted\" caption", "label" => "fig:x")
    o = cell_options(d)
    @test o.output == :none && o.label == "fig:x" && o.caption == "A, \"quoted\" caption"
    @test cell_options(Dict("output" => "text")).output == :text
    @test cell_options(Dict{String,String}(); default_figure = :webgl).figure == :webgl
    @test cell_options(Dict("figure" => "static"); default_figure = :webgl).figure == :static
    @test_throws ErrorException cell_options(Dict("colour" => "red"))
    @test_throws ErrorException cell_options(Dict("label" => "x"))
    @test_throws ErrorException cell_options(Dict("eval" => "maybe"))
    @test_throws ErrorException parse_info("julia output=false")
end

@testset "splitting a chapter" begin
    src = """
    ---
    figure: webgl
    ---
    # Title {#sec:t}

    Text with ```` ```julia ```` inline.

    ```julia
    x = 1
    y = 2 # hide
    ```

    - a list with code that is not a cell:

      ```julia
      not_a_cell()
      ```

    ````markdown
    ```julia
    also_not_a_cell()
    ```
    ````

    ```julia (eval=false, figure=static)
    shown_only()
    ```

    ```julia-repl
    julia> 1 + 1
    ```
    """
    ch = parse_chapter(src)
    @test ch.meta["figure"] == "webgl"
    kinds = map(b -> b isa Cell ? :cell : :prose, ch.blocks)
    @test kinds == [:prose, :cell, :prose, :cell, :prose]
    c1, c2 = ch.blocks[2], ch.blocks[4]
    @test c1.code == "x = 1\ny = 2 # hide"
    @test c1.line == 8
    @test c1.options.figure == :webgl
    @test display_code(c1.code) == "x = 1"
    @test c2.options.eval == false && c2.options.figure == :static
    @test occursin("not_a_cell()", ch.blocks[3].text)
    @test occursin("also_not_a_cell()", ch.blocks[3].text)
    @test occursin("julia> 1 + 1", ch.blocks[5].text)
    @test_throws ErrorException parse_chapter("```julia\nx = 1\n")
    @test_throws ErrorException parse_chapter("```julia (colour=red)\nx\n```\n")
end

@testset "cells inside list items" begin
    src = """
    1. First item:

       ```julia (list=true, output=text)
       a = 1
       a + 1
       ```

    1. Second item:
        - nested:

           ```julia (list=true)
           b = 2
           ```

           ```julia (list=true)
           b
           ```

        - shown only:

           ```julia
           not_a_cell()
           ```

    After the list.
    """
    ch = parse_chapter(src)
    kinds = map(b -> b isa Cell ? :cell : :prose, ch.blocks)
    @test kinds == [:prose, :cell, :prose, :cell, :cell, :prose]
    c1, c2, c3 = ch.blocks[2], ch.blocks[4], ch.blocks[5]
    @test c1.code == "a = 1\na + 1" && c1.indent == "   " && c1.line == 3
    @test c1.options.list && c1.options.output == :text
    @test c2.code == "b = 2" && c2.indent == "       "
    @test c3.code == "b"
    @test occursin("not_a_cell()", ch.blocks[6].text)
    @test cell_options(Dict("list" => "true")).list
    @test !cell_options(Dict{String,String}()).list

    # put back together, the placeholders sit inside their list items
    parts = Any[ch.blocks[1].text, "c1" => c1, ch.blocks[3].text, "c2" => c2, "c3" => c3, ch.blocks[6].text]
    md = list_markdown(parts)
    @test occursin("1. First item:\n\n   ```c1\n   ```\n\n1. Second item:", md)
    @test occursin("       ```c2\n       ```\n\n       ```c3\n       ```\n", md)
    html = JDSFormat.CommonMark.html(JDSFormat.CommonMark.Parser()(md))
    @test occursin(r"<li>\s*<p>First item:</p>\s*<pre><code class=\"language-c1\">"s, html)
    @test occursin(r"<li>\s*<p>nested:</p>\s*<pre><code class=\"language-c2\"></code></pre>\s*<pre><code class=\"language-c3\">"s, html)
    @test count("<ol>", html) == 1
end

@testset "code spans and fences are left alone" begin
    @test map_text(uppercase, "a `b` c ``d ` e`` f") == "A `b` C ``d ` e`` F"
    @test map_text(uppercase, "unclosed `x") == "UNCLOSED `X"
    @test map_text(uppercase, "a `my_matrix_π` b") == "A `my_matrix_π` B"
    @test map_text(uppercase, "a `∘` b") == "A `∘` B"
    @test map_lines(uppercase, "a\n```\nb\n```\nc") == "A\n```\nb\n```\nC"
    @test map_lines(uppercase, "a\n````\n```\nb\n````\nc") == "A\n````\n```\nb\n````\nC"
end

function two_chapter_book()
    a = parse_chapter("""
    # First {#sec:first}

    See @sec:second, -@sec:second, @fig:plot and @tbl:data.

    ## Sub section

    ```julia (label="tbl:data", caption="Some data, see @sec:first.")
    1
    ```

    ![A *figure*.](images/x.png){#fig:img width=50%}

    ### Deeper {-}
    """)
    b = parse_chapter("""
    ## Second {#sec:second}

    ```julia (label="fig:plot")
    2
    ```

    Back to @sec:first and @fig:img; also [@fig:plot]. Unknown @sec:nope.
    A citation [@bezanson2017julia], two [see @domo2018data, p. 3; @two2020] and
    narrative @bezanson2017julia, but not `@bezanson2017julia` or me@example.com or @time.
    A note^[With `code]` and @sec:first.] and a named one[^n]. One before a colon[^c]:

    [^c]: Before a colon.

    [^n]: The named note,
        with a second line.

    [Root link](/images/x.png) <img src="/images/y.png"> [external](https://julialang.org)
    """)
    bib = parse_bibtex(BIB)
    chapters = ["index" => a, "second" => b]
    idx = build_index(chapters; bib_keys = Set(keys(bib)))
    return idx, chapters, bib
end

@testset "numbering" begin
    idx, chapters, bib = two_chapter_book()
    hs = idx.headings["index"]
    @test [(h.level, h.number, h.id) for h in hs] ==
          [(1, "1", "sec:first"), (2, "1.1", "sub-section"), (3, "", "deeper")]
    @test idx.headings["second"][1].number == "1.2"
    deep = build_index(["x" => parse_chapter("# A\n\n## B\n\n### C\n\n#### D\n\n##### E\n")]).headings["x"]
    @test [h.number for h in deep] == ["1", "1.1", "1.1.1", "1.1.1.1", ""]
    @test idx.labels["tbl:data"].number == "1"
    @test idx.labels["fig:img"].number == "1"
    @test idx.labels["fig:plot"].number == "2"
    @test idx.labels["fig:plot"].chapter == "second"
    @test idx.routes == Dict("index" => "", "second" => "second/")
    @test idx.citations == ["bezanson2017julia", "domo2018data", "two2020"]
    @test slugify("Nested `Axis` (_subplots_)") == "nested-axis-subplots"
    dup = parse_chapter("## A\n\n## A\n")
    @test [h.id for h in build_index(["x" => dup]).headings["x"]] == ["a", "a-1"]
    @test_throws ErrorException build_index(["x" => parse_chapter("# A {#sec:a}\n\n# B {#sec:a}\n")])
end

@testset "resolving prose" begin
    idx, chapters, bib = two_chapter_book()
    # first chapter is the index page: relroot ""
    ctx = Context("index", idx, ""; bib)
    out = resolve_prose(ctx, chapters[1][2].blocks[1])
    @test occursin("<h1 id=\"sec:first\"><span class=\"secnum\">1</span> First<a class=\"anchor\" href=\"#sec:first\"", out)
    @test occursin("See [Section 1.2](second/#sec:second), [1.2](second/#sec:second), [Figure 2](second/#fig:plot) and [Table 1](#tbl:data).", out)
    @test occursin("<h2 id=\"sub-section\"><span class=\"secnum\">1.1</span> Sub section", out)
    @test caption_html(ctx, chapters[1][2].blocks[2].options) ==
          "<span class=\"fignum\">Table 1:</span> Some data, see <a href=\"#sec:first\">Chapter 1</a>."
    out = resolve_prose(ctx, chapters[1][2].blocks[3])
    @test occursin("<figure class=\"jds-figure\" id=\"fig:img\"><img src=\"images/x.png\" alt=\"A figure.\" loading=\"lazy\" style=\"width: 50%\">", out)
    @test occursin("<figcaption><span class=\"fignum\">Figure 1:</span> A <em>figure</em>.</figcaption>", out)
    @test occursin("<h3 id=\"deeper\">Deeper<a", out)

    ctx = Context("second", idx, "../"; bib)
    out = resolve_prose(ctx, chapters[2][2].blocks[3])
    @test occursin("Back to [Chapter 1](../#sec:first) and [Figure 1](../#fig:img); also [Figure 2](#fig:plot).", out)
    @test occursin("Unknown **??**.", out)
    @test ctx.unresolved == ["sec:nope"]
    @test occursin("A citation ([Bezanson et al. 2017](../references/#ref-bezanson2017julia))", out)
    @test occursin("two (see [Domo 2018](../references/#ref-domo2018data), p. 3; [Smith and Jones 2020](../references/#ref-two2020))", out)
    @test occursin("narrative [Bezanson et al. (2017)](../references/#ref-bezanson2017julia), but not `@bezanson2017julia` or me@example.com or @time.", out)
    @test occursin("A note<sup class=\"fn-ref\" id=\"fnref-1\"><a href=\"#fn-1\">1</a></sup> and a named one<sup class=\"fn-ref\" id=\"fnref-2\"><a href=\"#fn-2\">2</a></sup>.", out)
    @test !occursin("[^n]:", out)
    @test occursin("One before a colon<sup class=\"fn-ref\" id=\"fnref-3\"><a href=\"#fn-3\">3</a></sup>:", out)
    @test ctx.footnotes[3] == "<p>Before a colon.</p>"
    @test ctx.footnotes[1] == "With <code>code]</code> and <a href=\"../#sec:first\">Chapter 1</a>."
    @test occursin("The named note,\nwith a second line.", ctx.footnotes[2])
    fn = footnotes_html(ctx)
    @test occursin("<li id=\"fn-1\">With <code>code]</code>", fn)
    @test occursin("<a class=\"fn-back\" href=\"#fnref-2\"", fn)
    @test !occursin(r"\n\s*\n", fn)
    @test occursin("[Root link](../images/x.png) <img src=\"../images/y.png\"> [external](https://julialang.org)", out)

    # a chapter without a page keeps its numbers, but is not linked and its citations are not listed
    idx = build_index(chapters; bib_keys = Set(keys(bib)), built = Set(["index"]))
    @test isempty(idx.citations)
    ctx = Context("index", idx, ""; bib)
    out = resolve_prose(ctx, chapters[1][2].blocks[1])
    @test occursin("See Section 1.2, 1.2, Figure 2 and [Table 1](#tbl:data).", out)
    @test ctx.unbuilt == ["sec:second (in second)", "sec:second (in second)", "fig:plot (in second)"]

    # a named note followed by a colon is a reference; its definition is on a line of its own
    ctx = Context("index", idx, ""; bib)
    out = resolve_prose(ctx, Prose("At the second position[^m]:\n\n[^m]: The note.", 1))
    @test occursin("position<sup class=\"fn-ref\" id=\"fnref-1\"><a href=\"#fn-1\">1</a></sup>:", out)
    @test ctx.footnotes == ["<p>The note.</p>"]

    # footnotes are numbered in the order they appear, whichever way they are written,
    # and a named one may be defined in a later block of the chapter
    ctx = Context("index", idx, ""; bib)
    later = Prose("[^late]: Defined later.", 9)
    JDSFormat.collect_footnote_defs!(ctx, later.text)
    out = resolve_prose(ctx, Prose("Named[^late] first, then inline^[Inline.], then `[^code]`.", 1))
    @test occursin("Named<sup class=\"fn-ref\" id=\"fnref-1\">", out)
    @test occursin("inline<sup class=\"fn-ref\" id=\"fnref-2\">", out)
    @test occursin("`[^code]`", out)
    @test ctx.footnotes == ["<p>Defined later.</p>", "Inline."]
    @test strip(resolve_prose(ctx, later)) == ""
end

@testset "values that belong to Bonito are read from it" begin
    # A copy goes stale without an error when Bonito is updated.
    copied(file, pattern, fix) = ["$file: $fix instead of `$(m.match)`" for m in
        eachmatch(pattern, read(joinpath(@__DIR__, "..", file), String))]
    @test copied("contents/.bonitobook/style.jl", r"--bonito-widget-[a-z-]+\s*:[^;]*", "use widget_colors") == String[]
    @test copied("make.jl", r"katex@\d[\d.]*", "use KATEX_VERSION") == String[]
end

@testset "comments, examples and odd input" begin
    bib = parse_bibtex(BIB)
    # a cell inside an HTML comment does not run, and a comment that never ends is an error
    ch = parse_chapter("Text.\n\n<!--\n```julia\nerror(\"hidden\")\n```\n-->\n\n```julia\n1 + 1\n```\n")
    @test [b.code for b in ch.blocks if b isa Cell] == ["1 + 1"]
    ch = parse_chapter("<!-- a note -->\n\n```julia\n1\n```\n")
    @test count(b -> b isa Cell, ch.blocks) == 1
    @test_throws ErrorException parse_chapter("<!-- never closed\n\n```julia\n1\n```\n")

    # a heading may end in a character of more than one byte
    @test JDSFormat.parse_heading("# Café {#sec:cafe}") == (; level = 1, text = "Café", id = "sec:cafe", numbered = true)
    h = JDSFormat.parse_heading("# Δ {-}")
    @test (h.text, h.numbered) == ("Δ", false)

    # what is written in code blocks, comments and code spans is an example
    ch = parse_chapter("""
    # One {#sec:one}

    ```markdown
    ![An example.](x.png){#fig:example}
    [^n]: An example note.
    ```

    <!--
    # Not a heading
    See @sec:nowhere and [@two2020].
    -->

    Write `![Caption.](x.png){#fig:inline}` or `[@bezanson2017julia]` for these[^n].

    ![A `code` caption with "quotes", see @sec:one.](images/x.png){#fig:real width=30%}

    [^n]: The real note.

    ```julia (label="fig:cell", caption="Cited in a caption [@domo2018data], see @fig:missing.")
    1
    ```
    """)
    idx = build_index(["x" => ch]; bib_keys = Set(keys(bib)))
    @test sort(collect(keys(idx.labels))) == ["fig:cell", "fig:real", "sec:one"]
    @test idx.labels["fig:real"].number == "1"
    @test length(idx.headings["x"]) == 1
    @test idx.citations == ["domo2018data"]
    ctx = Context("x", idx, "../"; bib)
    out = resolve_prose(ctx, ch.blocks[1])
    @test occursin("[^n]: An example note.", out)
    @test occursin("See @sec:nowhere and [@two2020].", out)
    @test occursin("`![Caption.](x.png){#fig:inline}` or `[@bezanson2017julia]`", out)
    @test ctx.footnotes == ["<p>The real note.</p>"]
    @test occursin("<figure class=\"jds-figure\" id=\"fig:real\"><img src=\"../images/x.png\" alt=\"A code caption with &quot;quotes&quot;, see @sec:one.\" loading=\"lazy\" style=\"width: 30%\">", out)
    @test occursin("Figure 1:</span> A <code>code</code> caption with", out)
    @test occursin("see <a href=\"#sec:one\">Chapter 1</a>.</figcaption>", out)
    @test isempty(ctx.unresolved)
    # a reference in a cell's caption is checked when the caption is made
    @test occursin("Cited in a caption (<a href=\"../references/#ref-domo2018data\">", caption_html(ctx, ch.blocks[2].options))
    @test ctx.unresolved == ["fig:missing"]
end

@testset "bibliography" begin
    bib = parse_bibtex(BIB)
    @test sort(collect(keys(bib))) == ["bezanson2017julia", "domo2018data", "two2020"]
    b = bib["bezanson2017julia"]
    @test b.fields["title"] == "Julia: A Fresh Approach to Numerical Computing"
    @test b.fields["pages"] == "65–98"
    @test cite_text(b) == "Bezanson et al. 2017"
    @test cite_text(bib["two2020"]; narrative = true) == "Smith and Jones (2020)"
    @test bib["domo2018data"].fields["month"] == "aug"
    @test bib_html(b) == "<li id=\"ref-bezanson2017julia\">Bezanson, Jeff, Alan Edelman, Stefan Karpinski, and Viral B Shah. 2017. “Julia: A Fresh Approach to Numerical Computing.” <em>SIAM review</em> 59 (1): 65–98.</li>"
    @test occursin("<em>A Book</em>. Press.", bib_html(bib["two2020"]))
    @test occursin("<a href=\"https://example.com/x.pdf\">", bib_html(bib["domo2018data"]))
    @test sort(collect(values(bib)); by = bib_sortkey)[1].key == "bezanson2017julia"
    tex = parse_bibtex(raw"@misc{k, author = {{TEDx Talks} and Kami{\'n}ski, Bogumi{\l}}, year = 2020}")["k"]
    @test JDSFormat.authors(tex) == [("TEDx\u00a0Talks", ""), ("Kamiński", "Bogumił")]
    @test cite_text(tex) == "TEDx\u00a0Talks and Kamiński 2020"
    # a work without an author is listed and cited by its title
    anon = parse_bibtex(raw"@misc{g, title = {A Guide\textemdash{{Second}} Part}, year = 2021, url = {https://example.com/g}}")["g"]
    @test bib_html(anon) == "<li id=\"ref-g\">“A Guide—Second Part.” 2021. <a href=\"https://example.com/g\">https://example.com/g</a>.</li>"
    @test cite_text(anon) == "A Guide—Second Part 2021"
    # the book's own bibliography parses
    real = parse_bibtex(read(joinpath(@__DIR__, "..", "contents", "references.bib"), String))
    @test length(real) == 20
    @test all(e -> !isempty(get(e.fields, "title", "")), values(real))
end

@testset "documentation links do not name a release" begin
    # A link to `/v0.10/` goes stale when the package is updated. Link to `/stable/` instead.
    contents = joinpath(@__DIR__, "..", "contents")
    pinned = String[]
    for file in filter(endswith(".md"), readdir(contents)), (n, line) in enumerate(eachline(joinpath(contents, file)))
        for m in eachmatch(r"https?://[^\s)>\"]*/v\d+\.\d+[^\s)>\"]*", line)
            push!(pinned, "contents/$file:$n: link to /stable/ instead of $(m.match)")
        end
    end
    @test pinned == String[]
end

include(joinpath(@__DIR__, "..", "contents", ".bonitobook", "book.jl"))
using .JDSBook: JDSBook, Bonito

@testset "the document around a page" begin
    app = JDSBook.document(Bonito.DOM.p("The text."), "A & B", "Says \"a < b\"", nothing)
    html = sprint(io -> Bonito.export_static(io, app; asset_server = Bonito.NoServer(), connection = Bonito.NoConnection()))
    html = replace(html, r"base64,[^\"]*" => "")   # Bonito's own scripts
    @test occursin(r"<html[^>]* lang=\"en\"", html)
    @test count("<head", html) == count("<body", html) == 1
    @test occursin(r"<title[^>]*>A &#38; B</title>", html)
    @test occursin("name=\"description\" content=\"Says &#34;a &#60; b&#34;\"", html)
    # the reader's theme is set before the page is drawn
    theme = findfirst(JDSBook.THEME_HEAD, html)
    @test theme !== nothing && last(theme) < first(findfirst("</head>", html))
    @test occursin("The text.", last(split(html, "<body"; limit = 2)))
end
