"""
    JDSBook

The Julia Data Science plugin for BonitoBook: it loads a chapter written in the book's
format (`format.jl`) into a `BonitoBook.Book`, runs every cell in a fresh module, and
renders the chapter as a static page with the book's navigation and no editing chrome.

`make.jl` drives it; see `contents/.bonitobook/README.md`.
"""
module JDSBook

using BonitoBook
using BonitoBook: Bonito
using Bonito: DOM, App, DontEscape
using Markdown
using CommonMark
using JuliaSyntaxHighlighting
using StyledStrings
using Makie
using CairoMakie
using WGLMakie

include(joinpath(@__DIR__, "format.jl"))
using .JDSFormat
using .JDSFormat: Context, footnotes_html, caption_html, render_inline, bib_sortkey

# ---------------------------------------------------------------------------
# Site-wide information
# ---------------------------------------------------------------------------

"""
One line of the table of contents: a heading of level 1 or 2. `first` marks the heading
that opens its page; the other entries of a page link to an anchor on it.
"""
struct TocEntry
    name::String
    title::String     # inline HTML of the heading
    number::String
    level::Int
    route::String
    id::String
    first::Bool
end

"Everything a page needs to know about the rest of the book."
struct Site
    title::String
    subtitle::String
    repo::String
    license_html::String
    index::BookIndex
    bib::Dict{String,BibEntry}
    toc::Vector{TocEntry}
    outdir::String
    bibliography_chapter::String
end

function Site(; title, subtitle, repo, license_html, index, bib, outdir, bibliography_chapter = "references")
    toc = TocEntry[]
    for name in filter(in(index.built), index.chapters)
        hs = index.headings[name]
        isempty(hs) && error("chapter $name has no heading")
        for (i, h) in enumerate(hs)
            (i == 1 || h.level <= 2) || continue
            push!(toc, TocEntry(name, render_inline(h.text), h.number, h.level, index.routes[name], h.id, i == 1))
        end
    end
    return Site(title, subtitle, repo, license_html, index, bib, toc, outdir, bibliography_chapter)
end

relroot(site::Site, name) = isempty(site.index.routes[name]) ? "" : "../"

# ---------------------------------------------------------------------------
# A chapter
# ---------------------------------------------------------------------------

"Outcome of running one cell."
mutable struct CellResult
    status::Symbol            # :ok, :expected_error, :not_run, :failed
    value::Any
    stdout::String
    error::Any
    message::String           # error text shown to the reader or the build log
    figure::Union{Nothing,NamedTuple}   # static image written for a Makie figure
    seconds::Float64
    output::Any               # the reader's view of the value, made right after the cell ran
end
CellResult(status, value, stdout, error, message, figure, seconds) =
    CellResult(status, value, stdout, error, message, figure, seconds, nothing)
CellResult(status) = CellResult(status, nothing, "", nothing, "", nothing, 0.0)

"A chapter: the BonitoBook `Book` plus what the book format adds to each cell."
mutable struct ChapterBook <: BonitoBook.AbstractBook
    name::String
    source::String                 # path of the tracked chapter (for messages)
    book::BonitoBook.Book
    chapter::Chapter
    ctx::Context
    blocks::Vector{Any}            # per BonitoBook cell: the Cell or the resolved prose
    results::Dict{Int,CellResult}
    mod::Module
end

"""
    fence(content, lang, opts) -> String

A fenced block that cannot be closed early by backticks inside `content`.
"""
function fence(content::AbstractString, info::AbstractString)
    longest = maximum((length(m.match) for m in eachmatch(r"`+", content)); init = 0)
    f = "`"^max(3, longest + 1)
    return string(f, info, "\n", content, "\n", f, "\n")
end

"""
    load_chapter(name, source, workdir, site) -> ChapterBook

Read the tracked chapter at `source`, resolve its prose, write BonitoBook's markdown for
it to `workdir/<name>.md` (BonitoBook rewrites that file when it loads it, which is why
it is a scratch copy) and load it as a `BonitoBook.Book` that uses `workdir/.bonitobook`
for its style.
"""
function load_chapter(name::String, source::String, workdir::String, site::Site)
    chapter = parse_chapter(read(source, String))
    ctx = Context(name, site.index, relroot(site, name); bib = site.bib)
    # a footnote may be defined anywhere in the chapter, also after a later cell
    for b in chapter.blocks
        b isa Prose && JDSFormat.collect_footnote_defs!(ctx, b.text)
    end
    blocks = Any[]
    io = IOBuffer()
    for b in chapter.blocks
        id = length(blocks) + 1
        if b isa Prose
            md = JDSFormat.resolve_prose(ctx, b)
            push!(blocks, md)
            write(io, fence(md, "markdown (editor=false, logging=false, output=true, id=$id)"), "\n")
        else
            push!(blocks, b)
            write(io, fence(b.code, "julia (editor=$(b.options.editor), logging=false, output=$(b.options.output != :none), id=$id)"), "\n")
        end
    end
    if name == site.bibliography_chapter
        push!(blocks, bibliography_html(site))
        write(io, fence(blocks[end], "markdown (editor=false, logging=false, output=true, id=$(length(blocks)))"), "\n")
    end
    notes = footnotes_html(ctx)
    if !isempty(notes)
        push!(blocks, notes)
        write(io, fence(notes, "markdown (editor=false, logging=false, output=true, id=$(length(blocks)))"), "\n")
    end
    path = joinpath(workdir, name * ".md")
    write(path, take!(io))
    book = BonitoBook.Book(path; folder = joinpath(workdir, ".bonitobook"))
    length(book.cells) == length(blocks) ||
        error("$name: BonitoBook read $(length(book.cells)) cells, expected $(length(blocks))")
    for (cell, b) in zip(book.cells, blocks)
        lang = cell.editor.language
        (lang == "julia") == (b isa Cell) || error("$name: cell kinds out of step ($lang)")
    end
    style = book.style_eval.current_output[]
    style isa Exception && error("contents/.bonitobook/style.jl failed: $(sprint(showerror, style))")
    return ChapterBook(name, source, book, chapter, ctx, blocks, Dict{Int,CellResult}(), Module())
end

"Stop the file watchers and the runner BonitoBook started for the chapter."
function close_chapter(cb::ChapterBook)
    watchers = filter(!isnothing, [cb.book.style_eval, cb.book.file_watcher])
    for w in watchers
        w.close[] = true
    end
    for w in watchers
        isassigned(w.watcher_task) && wait(w.watcher_task[])
    end
    try
        close(cb.book.runner)
    catch
    end
    return nothing
end

function bibliography_html(site::Site)
    cited = [site.bib[k] for k in site.index.citations]
    isempty(cited) && return "<p class=\"jds-muted\">No work is cited in the chapters built so far.</p>"
    items = join(JDSFormat.bib_html.(sort(cited; by = bib_sortkey)), "\n")
    return "<ol class=\"jds-references\">\n$items\n</ol>"
end

# ---------------------------------------------------------------------------
# Running cells
# ---------------------------------------------------------------------------

"A fresh module for a chapter, with `eval` and `include` like a top-level module."
function chapter_module(name)
    mod = Module(Symbol("Chapter_", name))
    Core.eval(mod, :(eval(x) = Core.eval($mod, x)))
    Core.eval(mod, :(include(path) = Base.include($mod, path)))
    return mod
end

"Run `f()` with stdout sent to a string; returns `(value, output)` and rethrows errors after restoring stdout."
function capture_stdout(f)
    old = stdout
    pipe = Pipe()
    Base.link_pipe!(pipe; reader_supports_async = true, writer_supports_async = true)
    reader = @async read(pipe.out, String)
    redirect_stdout(pipe.in)
    value = nothing
    err = nothing
    try
        value = f()
    catch e
        err = (e, catch_backtrace())
    finally
        redirect_stdout(old)
        close(pipe.in)
    end
    out = fetch(reader)
    err === nothing || throw(CapturedError(err..., out))
    return value, out
end

struct CapturedError <: Exception
    error::Any
    backtrace::Any
    stdout::String
end

# AlgebraOfGraphics' `draw` returns a FigureGrid, which holds its Figure in `figure`.
is_figure(x) = x isa Union{Makie.Figure,Makie.FigureAxisPlot,Makie.Scene} ||
               (nameof(typeof(x)) == :FigureGrid && getfield(x, :figure) isa Makie.Figure)
as_figure(x::Makie.FigureAxisPlot) = x.figure
as_figure(x::Union{Makie.Figure,Makie.Scene}) = x
as_figure(x) = x.figure

"Save a figure with CairoMakie as a PNG at twice its size; returns its file and size in CSS pixels."
function save_static_figure(cb::ChapterBook, site::Site, k::Int, fig)
    dir = joinpath(site.outdir, "figures", cb.name)
    mkpath(dir)
    file = joinpath(dir, "cell-$k.png")
    scene = Makie.get_scene(fig)
    w, h = size(scene)
    Makie.save(file, fig; backend = CairoMakie, px_per_unit = 2)
    return (; file, url = relroot(site, cb.name) * "figures/$(cb.name)/cell-$k.png", width = round(Int, w), height = round(Int, h))
end

"""
    run!(cb, site) -> Vector{String}

Run every cell of the chapter, in order, in a fresh module, with the working directory
set to a scratch directory. Returns a description of every failure: a cell that threw
without `error=true`, or one with `error=true` that did not throw.
"""
function run!(cb::ChapterBook, site::Site; workdir = mktempdir())
    cb.mod = chapter_module(cb.name)
    Makie.set_theme!()   # a chapter must not inherit another chapter's theme
    failures = String[]
    for (k, b) in enumerate(cb.blocks)
        b isa Cell || continue
        editor = cb.book.cells[k].editor
        if !b.options.eval
            cb.results[k] = CellResult(:not_run)
            continue
        end
        code = b.code
        t0 = time()
        res = try
            value, out = cd(workdir) do
                capture_stdout() do
                    v = Base.include_string(cb.mod, "\n"^b.line * code, cb.source)
                    endswith(rstrip(JDSFormat.display_code(code)), ';') ? nothing : v
                end
            end
            CellResult(:ok, value, out, nothing, "", nothing, 0.0)
        catch e
            e isa CapturedError || rethrow()
            inner = e.error isa LoadError ? e.error.error : e.error
            CellResult(:failed, nothing, e.stdout, inner, sprint(showerror, inner), nothing, 0.0)
        end
        res.seconds = time() - t0
        where = "$(cb.source):$(b.line + 1) (cell $(count(x -> x isa Cell, cb.blocks[1:k])))"
        if b.options.error
            if res.status == :failed
                res.status = :expected_error
            else
                push!(failures, "$where: expected an error (error=true) but the cell ran without one")
            end
        elseif res.status == :failed
            first_line = first(split(res.message, '\n'))
            push!(failures, "$where threw $first_line")
        end
        if res.status == :ok && b.options.output != :none && is_figure(res.value)
            fig = as_figure(res.value)
            if b.options.figure == :static
                try
                    res.figure = Base.invokelatest(save_static_figure, cb, site, k, fig)
                catch e
                    res.status = :failed
                    res.error = e
                    res.message = sprint(showerror, e)
                    push!(failures, "$where: CairoMakie could not save the figure: $(first(split(res.message, '\n'))) (figure=webgl draws it with WGLMakie instead)")
                end
            end
        end
        # show the value as it is now: later cells may change it, or define how it is shown
        res.output = Base.invokelatest(result_dom, cb, k, b, res)
        editor.output[] = res.status in (:failed, :expected_error) ?
            BonitoBook.InteractiveError(res.error, [], cb.book) : BonitoBook.book_display(res.value)
        cb.results[k] = res
    end
    return failures
end

# ---------------------------------------------------------------------------
# Rendering
# ---------------------------------------------------------------------------

const FACE_CLASS = Dict(
    :julia_keyword => "kw", :julia_funcdef => "fd", :julia_funcall => "fc", :julia_type => "ty",
    :julia_typedec => "op", :julia_comment => "cm", :julia_macro => "ma", :julia_string => "st",
    :julia_string_delim => "st", :julia_char => "st", :julia_char_delim => "st", :julia_regex => "st",
    :julia_backslash_literal => "st", :julia_cmdstring => "st", :julia_symbol => "sy", :julia_number => "nu",
    :julia_bool => "nu", :julia_operator => "op", :julia_comparator => "op", :julia_assignment => "op",
    :julia_broadcast => "op", :julia_builtin => "bi", :julia_error => "er", :julia_nothing => "nu",
)

htmlesc(s) = replace(s, "&" => "&amp;", "<" => "&lt;", ">" => "&gt;")
"Escape text for a double-quoted HTML attribute."
attresc(s) = replace(htmlesc(s), "\"" => "&quot;")

"HTML for Julia code, highlighted at build time with the JuliaSyntaxHighlighting stdlib."
function highlight_julia(code::AbstractString)
    code = String(code)
    classes = fill("", ncodeunits(code))
    try
        for a in StyledStrings.annotations(JuliaSyntaxHighlighting.highlight(code))
            a.label == :face || continue
            cls = get(FACE_CLASS, a.value, "")
            isempty(cls) && continue
            classes[a.region] .= cls
        end
    catch
        return htmlesc(code)
    end
    out = IOBuffer()
    i = 1
    n = ncodeunits(code)
    while i <= n
        cls = classes[i]
        j = i
        while j < n && classes[j + 1] == cls
            j += 1
        end
        # keep runs on character boundaries
        while j < n && !isvalid(code, j + 1)
            j += 1
        end
        text = htmlesc(code[i:prevind(code, j + 1)])
        print(out, isempty(cls) ? text : "<span class=\"$cls\">$text</span>")
        i = j + 1
    end
    return String(take!(out))
end

function code_block(code::AbstractString, lang::AbstractString)
    body = lang in ("julia", "jl") ? highlight_julia(code) : htmlesc(code)
    langclass = isempty(lang) ? "" : " class=\"language-$(htmlesc(lang))\""
    return DontEscape("<pre class=\"jds-code\"><code$langclass>$body</code></pre>")
end

const MARKDOWN_REPLACEMENTS = Dict{Any,Function}(
    CommonMark.CodeBlock => node -> begin
        info = strip(node.t.info)
        lang = isempty(info) ? "" : first(split(info))
        lang == "math" && return Bonito.KaTeX(node.literal; display = true)
        code_block(rstrip(node.literal, '\n'), lang)
    end,
)

"""
Render resolved prose through Bonito's CommonMark renderer (footnotes, tables, math, raw HTML).
`cells` maps the info string of a placeholder block (see `JDSFormat.list_markdown`) to the
DOM of a cell that sits inside a list item.
"""
function render_prose(md::AbstractString, cells = Dict{String,Any}())
    isempty(cells) && return Bonito.string_to_markdown(String(md), MARKDOWN_REPLACEMENTS)
    replacements = copy(MARKDOWN_REPLACEMENTS)
    code = replacements[CommonMark.CodeBlock]
    replacements[CommonMark.CodeBlock] = node -> get(() -> code(node), cells, strip(node.t.info))
    return Bonito.string_to_markdown(String(md), replacements)
end

"""
Paths of the machine that built the site, shortened as a reader would see them at home:
the package depot becomes `~/.julia` and the Julia installation `julia`.
"""
function tidy_paths(s::AbstractString)
    s = replace(s, rstrip(first(DEPOT_PATH), '/') => "~/.julia")
    s = replace(s, dirname(Sys.BINDIR) => "julia")
    return replace(s, rstrip(homedir(), '/') => "~")
end

text_output(s) = DontEscape("<pre class=\"jds-output\">$(htmlesc(tidy_paths(s)))</pre>")

# `mod` is the chapter's module, so that its types print without the module's name
function plain(value, mod = Main)
    io = IOBuffer()
    ctx = IOContext(io, :limit => true, :displaysize => (40, 88), :color => false, :module => mod)
    show(ctx, MIME"text/plain"(), value)
    return String(take!(io))
end

"The reader's view of a cell's result."
function result_dom(cb::ChapterBook, k::Int, b::Cell, res::CellResult)
    v = res.value
    o = b.options
    if res.status in (:expected_error, :failed)
        # output=false hides an expected error too; a failure is always shown
        res.status == :expected_error && o.output == :none && return nothing
        return text_output("ERROR: " * res.message)
    end
    # with output=text, a cell that returns `nothing` and prints nothing shows it, as Books.jl did
    if o.output == :text && v === nothing && isempty(res.stdout) && !endswith(rstrip(JDSFormat.display_code(b.code)), ';')
        return text_output("nothing")
    end
    (o.output == :none || v === nothing) && return nothing
    o.output == :text && return text_output(plain(v, cb.mod))
    if res.figure !== nothing
        f = res.figure
        style = isempty(o.width) ? "" : " style=\"width: $(attresc(o.width))\""
        alt = isempty(o.caption) ? "Figure" : attresc(replace(o.caption, r"[`*_]|@\w+:" => ""))
        return DontEscape("<img class=\"jds-plot\" src=\"$(f.url)\" width=\"$(f.width)\" height=\"$(f.height)\" alt=\"$alt\" loading=\"lazy\" decoding=\"async\"$style>")
    end
    if is_figure(v)
        # figure=webgl: WGLMakie draws it on a canvas
        return DOM.div(as_figure(v); class = "jds-webgl")
    end
    v isa Union{Bonito.Hyperscript.Node,App,Bonito.Styles} && return v
    if v isa Markdown.MD
        # docstrings link to each other with Documenter's `[name](@ref)`, which leads nowhere here
        html = replace(Markdown.html(v), r"<a href=\"@ref[^\"]*\">(.*?)</a>"s => s"\1")
        # and with `[name]`, which Julia's markdown prints with its brackets
        html = replace(html, r"&#91;(<code>[^<]*</code>)&#93;" => s"\1")
        return DOM.div(DontEscape(html); class = "jds-doc")
    end
    if showable(MIME"text/html"(), v)
        return DOM.div(DontEscape(repr(MIME"text/html"(), v)); class = "jds-html")
    end
    # images and anything else Bonito knows how to show
    (showable(MIME"image/svg+xml"(), v) || showable(MIME"image/png"(), v)) && return v
    return text_output(plain(v, cb.mod))
end

"Whether block `k` of the chapter is a cell inside a list item."
is_list_cell(cb::ChapterBook, k::Int) = k <= length(cb.chapter.blocks) && cb.blocks[k] isa Cell && cb.blocks[k].options.list

function cell_dom(cb::ChapterBook, k::Int, b::Cell)
    res = get(cb.results, k, CellResult(:not_run))
    o = b.options
    parts = Any[]
    shown = JDSFormat.display_code(b.code)
    if o.editor && !isempty(strip(shown))
        push!(parts, code_block(shown, "julia"))
    end
    # output=false hides what the cell prints as well as its value
    (isempty(res.stdout) || o.output == :none) || push!(parts, DontEscape("<pre class=\"jds-stdout\">$(htmlesc(tidy_paths(rstrip(res.stdout))))</pre>"))
    out = res.output
    if !isempty(o.label)
        cap = DontEscape(caption_html(cb.ctx, o))
        istable = startswith(o.label, "tbl:")
        body = istable ? (DOM.figcaption(cap), DOM.div(out; class = "jds-scroll")) : (DOM.div(out; class = "jds-scroll"), DOM.figcaption(cap))
        push!(parts, DOM.figure(body...; id = o.label, class = istable ? "jds-table" : "jds-figure"))
    elseif out !== nothing
        push!(parts, DOM.div(out; class = "jds-scroll jds-result"))
    end
    isempty(parts) && return nothing
    return DOM.div(parts...; class = res.status == :expected_error ? "jds-cell jds-cell-error" : "jds-cell")
end

function toc_dom(site::Site, current::String)
    rr = relroot(site, current)
    items = map(site.toc) do e
        here = e.name == current
        cls = "jds-toc-l$(e.level)" * (here && e.first ? " jds-current" : here ? " jds-here" : "")
        num = isempty(e.number) ? "" : "<span class=\"secnum\">$(e.number)</span> "
        page = rr * (isempty(e.route) ? "./" : e.route)
        href = e.first ? page : here ? "#$(e.id)" : "$page#$(e.id)"
        link = DontEscape("<a href=\"$href\"$(here && e.first ? " aria-current=\"page\"" : "")>$num$(e.title)</a>")
        sub = Any[]
        if here
            # the headings one level below this entry, up to the page's next entry
            hs = site.index.headings[current]
            i = findfirst(h -> h.id == e.id, hs)
            j = something(findnext(h -> h.level <= 2, hs, i + 1), length(hs) + 1)
            subs = filter(h -> h.level == e.level + 1 && h.level > 2, hs[(i + 1):(j - 1)])
            if !isempty(subs)
                push!(sub, DOM.ul(map(subs) do h
                    n = isempty(h.number) ? "" : "<span class=\"secnum\">$(h.number)</span> "
                    DOM.li(DontEscape("<a href=\"#$(h.id)\">$n$(render_inline(h.text))</a>"))
                end...; class = "jds-toc-sections"))
            end
        end
        DOM.li(link, sub...; class = cls)
    end
    return DOM.ul(items...; class = "jds-toc")
end

function prevnext_dom(site::Site, current::String)
    pages = filter(e -> e.first, site.toc)
    names = [e.name for e in pages]
    i = findfirst(==(current), names)
    rr = relroot(site, current)
    link(e, rel, label) = DontEscape("<a class=\"jds-$rel\" rel=\"$rel\" href=\"$(rr * (isempty(e.route) ? "./" : e.route))\"><span class=\"jds-dir\">$label</span><span class=\"jds-navtitle\">$(isempty(e.number) ? "" : e.number * " ")$(e.title)</span></a>")
    prev = i > 1 ? link(pages[i - 1], "prev", "Previous") : DOM.span()
    next = i < length(names) ? link(pages[i + 1], "next", "Next") : DOM.span()
    return DOM.nav(prev, next; class = "jds-prevnext", var"aria-label" = "Chapters")
end

"""
The left and right arrow keys go to the previous and next chapter, the table of contents
starts scrolled to the current chapter, and on a narrow screen it closes when the reader
picks a section of the page they are on.
"""
const ARROW_KEYS = """<script>
(function () {
  var side = document.querySelector(".jds-sidebar"), cur = side && side.querySelector(".jds-current");
  if (cur) side.scrollTop = Math.max(0, cur.offsetTop - side.clientHeight / 3);
  var toggle = document.getElementById("jds-nav-toggle");
  if (side && toggle) side.addEventListener("click", function (e) {
    if (e.target.closest && e.target.closest("a")) toggle.checked = false;
  });
})();
document.addEventListener("keydown", function (e) {
  if (e.altKey || e.ctrlKey || e.metaKey || e.shiftKey || e.defaultPrevented) return;
  var t = e.target;
  if (t && (t.isContentEditable || /^(INPUT|TEXTAREA|SELECT)\$/.test(t.tagName))) return;
  var rel = e.key === "ArrowLeft" ? "prev" : e.key === "ArrowRight" ? "next" : null;
  var a = rel && document.querySelector('.jds-prevnext a[rel="' + rel + '"]');
  if (a) window.location.href = a.href;
});
</script>"""

"""
The name under which the browser keeps a reader's choice of theme. It is kept only while
the choice differs from the system setting, so a reader who has not chosen, or who chose
what their system says, follows the system.
"""
const THEME_KEY = "jds-theme"

"""
Goes in the `<head>` of every page: it puts a stored choice on `<html>` as `data-theme`
before the page is drawn, so a page never shows in one theme and then changes to the other.
`style.jl` has the colors for each value.
"""
const THEME_HEAD = """<script>try{var t=localStorage.getItem("$THEME_KEY");if(t==="light"||t==="dark")document.documentElement.setAttribute("data-theme",t)}catch(e){}</script>"""

"""
The button that switches between the light and the dark theme. It is in the page twice,
in the top bar for a narrow screen and in the table of contents for a wide one, and
starts hidden: `THEME_SCRIPT` shows it, so a reader without scripts sees no dead button.
"""
const THEME_BUTTON = let svg = "viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='1.8' stroke-linecap='round' stroke-linejoin='round' aria-hidden='true'"
    """<button type="button" class="jds-theme-button" hidden aria-label="Switch between light and dark mode">""" *
    """<svg class="jds-moon" $svg><path d="M20 14.5A8.5 8.5 0 1 1 9.5 4a7 7 0 0 0 10.5 10.5z"/></svg>""" *
    """<svg class="jds-sun" $svg><circle cx="12" cy="12" r="4"/><path d="M12 2v2.5M12 19.5V22M2 12h2.5M19.5 12H22M4.9 4.9l1.8 1.8M17.3 17.3l1.8 1.8M4.9 19.1l1.8-1.8M17.3 6.7l1.8-1.8"/></svg>""" *
    """</button>"""
end

"""
A click on the button shows the other theme. If that is the theme of the reader's system,
the stored choice is removed and the page follows the system again; otherwise the choice
is stored. Other open pages of the book follow through the `storage` event.
"""
const THEME_SCRIPT = """<script>
(function () {
  var root = document.documentElement, key = "$THEME_KEY";
  var buttons = Array.prototype.slice.call(document.querySelectorAll(".jds-theme-button"));
  var dark = window.matchMedia ? window.matchMedia("(prefers-color-scheme: dark)") : null;
  function system() { return dark && dark.matches ? "dark" : "light"; }
  function shown() { return root.getAttribute("data-theme") || system(); }
  function label() {
    var text = "Switch to " + (shown() === "dark" ? "light" : "dark") + " mode";
    buttons.forEach(function (b) { b.setAttribute("aria-label", text); b.title = text; });
  }
  function show(theme) {
    if (theme === "light" || theme === "dark") root.setAttribute("data-theme", theme);
    else root.removeAttribute("data-theme");
    label();
  }
  buttons.forEach(function (b) {
    b.hidden = false;
    b.addEventListener("click", function () {
      var theme = shown() === "dark" ? "light" : "dark", follows = theme === system();
      try {
        if (follows) localStorage.removeItem(key); else localStorage.setItem(key, theme);
      } catch (e) {}
      show(follows ? null : theme);
    });
  });
  if (dark && dark.addEventListener) dark.addEventListener("change", label);
  window.addEventListener("storage", function (e) {
    if (e.key === key || e.key === null) show(e.newValue);
  });
  label();
})();
</script>"""

"""
    page(cb, site) -> DOM

The static page of a chapter: a top bar (narrow screens), the table of contents, the
chapter and links to the previous and next chapters. The table of contents opens and
closes with a CSS-only toggle, so the navigation works without a script. The page follows
the system's light or dark setting without a script too; the button that overrides it
needs one.
"""
function page(cb::ChapterBook, site::Site)
    rr = relroot(site, cb.name)
    body = Any[]
    k = 1
    while k <= length(cb.blocks)
        b = cb.blocks[k]
        if is_list_cell(cb, k) || (b isa AbstractString && is_list_cell(cb, k + 1))
            # prose whose list items hold cells is rendered in one piece, with the cells in place
            parts = Any[]
            cells = Dict{String,Any}()
            while k <= length(cb.chapter.blocks) && (cb.blocks[k] isa AbstractString || is_list_cell(cb, k))
                if cb.blocks[k] isa Cell
                    id = "jds-cell-$k"
                    push!(parts, id => cb.blocks[k])
                    cells[id] = something(cell_dom(cb, k, cb.blocks[k]), DontEscape(""))
                else
                    push!(parts, cb.blocks[k])
                end
                k += 1
            end
            push!(body, render_prose(JDSFormat.list_markdown(parts), cells))
            continue
        elseif b isa Cell
            d = cell_dom(cb, k, b)
            d === nothing || push!(body, d)
        else
            push!(body, render_prose(b))
        end
        k += 1
    end
    style = cb.book.style_eval.last_valid_output[]
    home = rr == "" ? "./" : rr
    return DOM.div(
        style,
        DontEscape("<input type=\"checkbox\" id=\"jds-nav-toggle\" class=\"jds-nav-toggle\" aria-hidden=\"true\">"),
        DOM.header(
            DontEscape("<label for=\"jds-nav-toggle\" class=\"jds-menu-button\" aria-label=\"Table of contents\"><span></span><span></span><span></span></label>"),
            DontEscape("<a class=\"jds-brand\" href=\"$home\">$(site.title)</a>"),
            DontEscape(THEME_BUTTON);
            class = "jds-topbar"),
        DOM.nav(
            DontEscape("<div class=\"jds-sidebar-head\"><a class=\"jds-sidebar-title\" href=\"$home\">$(site.title)</a>$THEME_BUTTON</div>"),
            DOM.p(site.subtitle; class = "jds-sidebar-subtitle"),
            toc_dom(site, cb.name);
            class = "jds-sidebar", var"aria-label" = "Table of contents"),
        DontEscape("<label for=\"jds-nav-toggle\" class=\"jds-scrim\" aria-hidden=\"true\"></label>"),
        DOM.main(
            DOM.article(body...; class = "jds-chapter"),
            prevnext_dom(site, cb.name),
            DOM.footer(DontEscape(site.license_html); class = "jds-footer");
            class = "jds-main"),
        DontEscape(ARROW_KEYS),
        DontEscape(THEME_SCRIPT);
        class = "jds-book")
end

"""
    document(dom, title, description, favicon) -> App

The whole HTML document around the `dom` of a page. Bonito adds its scripts and styles to
the `<head>` given here.
"""
function document(dom, title, description, favicon)
    return App(; title, favicon) do session
        head = DOM.head(
            DOM.meta(; charset = "UTF-8"),
            DOM.meta(; name = "viewport", content = "width=device-width, initial-scale=1.0"),
            DOM.title(title),
            DOM.meta(; name = "description", content = description),
            DOM.meta(; name = "color-scheme", content = "light dark"),
            DontEscape(THEME_HEAD))
        # Bonito's script finds the page by the session's id
        return DOM.html(head, DOM.body(DOM.div(dom; id = session.id)); lang = "en")
    end
end

end # module
