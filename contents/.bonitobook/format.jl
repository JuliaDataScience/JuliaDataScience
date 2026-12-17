"""
    JDSFormat

The chapter format of Julia Data Science and the preprocessing step that turns it into
BonitoBook's markdown. Nothing in here runs code or touches the file system: it takes
strings and returns strings, so it can be tested on its own (`test/runtests.jl`).

A chapter is plain markdown. Every top-level fenced block whose info string starts with
`julia` is a cell; options follow the language in BonitoBook's `(key=value, ...)` form.
Everything else is prose. See `contents/.bonitobook/README.md` for the full description.
"""
module JDSFormat

using CommonMark

export CellOptions, Cell, Prose, Chapter, parse_chapter, display_code, list_markdown
export BookIndex, Heading, Label, build_index, resolve_prose, render_inline
export BibEntry, parse_bibtex, cite_text, bib_html

# ---------------------------------------------------------------------------
# Cells and their options
# ---------------------------------------------------------------------------

"""
Options of a Julia cell, written after the language: ```` ```julia (output=false) ````.

- `eval`: run the cell (default `true`). `eval=false` shows code that is not run.
- `editor`: show the code (default `true`). BonitoBook's name for it.
- `output`: `true` (rich output, default), `false` (hidden) or `text` (plain text).
- `error`: the cell is expected to throw; the error message is the output.
- `label`, `caption`: number the output as a figure (`fig:...`) or table (`tbl:...`).
- `figure`: `static` (CairoMakie image, default) or `webgl` (WGLMakie canvas).
- `width`: CSS width of a figure, e.g. `"60%"`.
- `list`: the cell is inside a list item, indented like the item's text; its code and
  output are shown inside the item. Without it, a `julia` block inside a list is not run.
"""
Base.@kwdef struct CellOptions
    eval::Bool = true
    editor::Bool = true
    output::Symbol = :rich
    error::Bool = false
    label::String = ""
    caption::String = ""
    figure::Symbol = :default
    width::String = ""
    list::Bool = false
end

struct Cell
    code::String
    options::CellOptions
    line::Int
    indent::String    # the indentation of a cell inside a list item (`list=true`)
end
Cell(code, options, line) = Cell(code, options, line, "")

struct Prose
    text::String
    line::Int
end

struct Chapter
    blocks::Vector{Union{Cell,Prose}}
    meta::Dict{String,String}
end

const FENCE = r"^( *)(`{3,}|~{3,})(.*)$"
# A line that opens an HTML comment block, as CommonMark reads it. The block ends with
# the first line that contains `-->`, which may be the same line.
const COMMENT_START = r"^ {0,3}<!--"

"""
    parse_info(info) -> (language, Dict{String,String})

Split a fence info string such as `julia (output=false, caption="A, b")` into the
language and its options. Values may be bare words or double-quoted strings.
"""
function parse_info(info::AbstractString)
    info = strip(info)
    m = match(r"^([^\s(]*)\s*(.*)$"s, info)
    lang = String(m.captures[1])
    rest = strip(m.captures[2])
    opts = Dict{String,String}()
    isempty(rest) && return lang, opts
    (startswith(rest, "(") && endswith(rest, ")")) ||
        error("cell options must be written as (key=value, ...), got `$rest`")
    s = rest[2:prevind(rest, lastindex(rest))]
    i = firstindex(s)
    n = lastindex(s)
    while i <= n
        while i <= n && (isspace(s[i]) || s[i] == ',')
            i = nextind(s, i)
        end
        i > n && break
        j = i
        while j <= n && (isletter(s[j]) || isdigit(s[j]) || s[j] == '_')
            j = nextind(s, j)
        end
        key = s[i:prevind(s, j)]
        isempty(key) && error("cannot parse cell options `$rest`")
        while j <= n && isspace(s[j])
            j = nextind(s, j)
        end
        (j <= n && s[j] == '=') || error("missing `=` after `$key` in cell options `$rest`")
        j = nextind(s, j)
        while j <= n && isspace(s[j])
            j = nextind(s, j)
        end
        if j <= n && s[j] == '"'
            buf = IOBuffer()
            j = nextind(s, j)
            while true
                j > n && error("unterminated string in cell options `$rest`")
                c = s[j]
                if c == '\\' && nextind(s, j) <= n
                    j = nextind(s, j)
                    write(buf, s[j])
                elseif c == '"'
                    j = nextind(s, j)
                    break
                else
                    write(buf, c)
                end
                j = nextind(s, j)
            end
            opts[key] = String(take!(buf))
        else
            k = j
            while k <= n && s[k] != ','
                k = nextind(s, k)
            end
            opts[key] = String(strip(s[j:prevind(s, k)]))
            j = k
        end
        i = j
    end
    return lang, opts
end

function parse_bool(key, v)
    v in ("true", "false") || error("cell option `$key` must be true or false, got `$v`")
    return v == "true"
end

"Turn the option dictionary of a cell into `CellOptions`, rejecting unknown keys."
function cell_options(d::Dict{String,String}; default_figure::Symbol = :static)
    kw = Dict{Symbol,Any}()
    for (k, v) in d
        if k in ("eval", "editor", "error", "list")
            kw[Symbol(k)] = parse_bool(k, v)
        elseif k == "output"
            v in ("true", "false", "text") || error("cell option `output` must be true, false or text, got `$v`")
            kw[:output] = v == "true" ? :rich : v == "false" ? :none : :text
        elseif k in ("label", "caption", "width")
            kw[Symbol(k)] = v
        elseif k == "figure"
            v in ("static", "webgl") || error("cell option `figure` must be static or webgl, got `$v`")
            kw[:figure] = Symbol(v)
        elseif k in ("logging", "id")
            # BonitoBook's own options; accepted so BonitoBook files parse, otherwise unused.
        else
            error("unknown cell option `$k`")
        end
    end
    get(kw, :figure, :default) == :default && (kw[:figure] = default_figure)
    if haskey(kw, :label)
        occursin(r"^(fig|tbl):[A-Za-z0-9_\-]+$", kw[:label]) ||
            error("cell label must look like fig:name or tbl:name, got `$(kw[:label])`")
    end
    return CellOptions(; kw...)
end

"""
    parse_front_matter(src) -> (meta, rest, lines_consumed)

An optional block of `key: value` lines between `---` lines at the very top.
"""
function parse_front_matter(src::AbstractString)
    meta = Dict{String,String}()
    lines = split(src, '\n')
    (isempty(lines) || rstrip(lines[1]) != "---") && return meta, String(src), 0
    for i in 2:length(lines)
        l = rstrip(lines[i])
        if l == "---"
            return meta, join(lines[(i + 1):end], '\n'), i
        end
        m = match(r"^([A-Za-z_][A-Za-z0-9_]*)\s*:\s*(.*)$", l)
        m === nothing && error("front matter line $i is not `key: value`: `$l`")
        meta[m.captures[1]] = strip(m.captures[2], ['"', ' '])
    end
    error("front matter is not closed by `---`")
end

"""
    parse_chapter(src) -> Chapter

Split a chapter into prose and Julia cells. A cell is a fenced block at the top level
(not indented, not inside a list or quote) whose language is `julia`, or an indented one
inside a list item with the option `list=true`.
"""
function parse_chapter(src::AbstractString)
    src = replace(src, "\r\n" => "\n")
    meta, body, offset = parse_front_matter(src)
    default_figure = Symbol(get(meta, "figure", "static"))
    default_figure in (:static, :webgl) || error("front matter `figure` must be static or webgl")
    lines = split(body, '\n')
    blocks = Union{Cell,Prose}[]
    prose = String[]
    prose_start = 1 + offset
    comment_start = 0   # the line where the HTML comment we are inside began, or 0
    i = 1
    while i <= length(lines)
        line = lines[i]
        # an HTML comment hides everything up to its end, cells included
        if comment_start > 0 || occursin(COMMENT_START, line)
            comment_start = occursin("-->", line) ? 0 : (comment_start > 0 ? comment_start : i)
            push!(prose, line)
            i += 1
            continue
        end
        m = match(FENCE, line)
        # indented by four spaces or more, only a `julia` block inside a list is a fence
        if m === nothing || (length(m.captures[1]) > 3 && !startswith(lstrip(m.captures[3]), "julia"))
            push!(prose, line)
            i += 1
            continue
        end
        indent = m.captures[1]
        fence = m.captures[2]
        lang, opts = try
            parse_info(m.captures[3])
        catch e
            error("line $(i + offset): $(sprint(showerror, e))")
        end
        # find the closing fence
        j = i + 1
        maxindent = length(indent) <= 3 ? 3 : length(indent) + 3
        close = Regex("^ {0,$maxindent}" * (fence[1] == '`' ? "`" : "~") * "{$(length(fence)),}\\s*\$")
        while j <= length(lines) && !occursin(close, lines[j])
            j += 1
        end
        j > length(lines) && error("line $(i + offset): code block is never closed")
        if lang == "julia" && (isempty(indent) || get(opts, "list", "false") == "true")
            if !isempty(prose)
                text = join(prose, '\n')
                isempty(strip(text)) || push!(blocks, Prose(text, prose_start))
            end
            options = try
                cell_options(opts; default_figure)
            catch e
                error("line $(i + offset): $(sprint(showerror, e))")
            end
            code = [replace(l, Regex("^ {0,$(length(indent))}") => "") for l in lines[(i + 1):(j - 1)]]
            push!(blocks, Cell(join(code, '\n'), options, i + offset, indent))
            prose = String[]
            prose_start = j + 1 + offset
        else
            append!(prose, lines[i:j])
        end
        i = j + 1
    end
    comment_start > 0 && error("line $(comment_start + offset): HTML comment is never closed")
    text = join(prose, '\n')
    isempty(strip(text)) || push!(blocks, Prose(text, prose_start))
    return Chapter(blocks, meta)
end

const HIDE = r"#\s*hide\s*$"

"The code a reader sees: the cell without lines that end in `# hide`."
function display_code(code::AbstractString)
    lines = filter(l -> !occursin(HIDE, l), split(code, '\n'))
    return strip(join(lines, '\n'), '\n')
end

"""
    list_markdown(parts) -> String

Put back together prose that holds cells inside its list items (`list=true`). `parts` are,
in order, resolved prose (strings) and `id => cell` pairs. Each cell becomes an empty
fenced block whose info string is `id`, indented like the cell, so that it stays inside
its list item; the renderer replaces that block by the cell's code and output.
"""
function list_markdown(parts)
    io = IOBuffer()
    for (k, p) in enumerate(parts)
        if k > 1
            print(io, p isa Pair && parts[k - 1] isa Pair ? "\n\n" : "\n")
        end
        if p isa Pair
            indent = p.second.indent
            print(io, indent, "```", p.first, "\n", indent, "```")
        else
            print(io, p)
        end
    end
    return String(take!(io))
end

# ---------------------------------------------------------------------------
# Walking prose without touching code
# ---------------------------------------------------------------------------

"""
    code_mask(lines) -> Vector{Bool}

For each line, whether it belongs to a fenced code block (fence lines included).
"""
function code_mask(lines)
    mask = falses(length(lines))
    fence = nothing
    comment = false
    for (k, line) in enumerate(lines)
        if comment || (fence === nothing && occursin(COMMENT_START, line))
            mask[k] = true
            comment = !occursin("-->", line)
        elseif fence === nothing
            m = match(r"^\s*(`{3,}|~{3,})", line)
            if m !== nothing
                fence = m.captures[1]
                mask[k] = true
            end
        else
            mask[k] = true
            m = match(r"^\s*(`{3,}|~{3,})\s*$", line)
            if m !== nothing && m.captures[1][1] == fence[1] && length(m.captures[1]) >= length(fence)
                fence = nothing
            end
        end
    end
    return mask
end

"""
    map_lines(f, text)

Apply `f(line)` to every line of `text` that is not inside a fenced code block.
"""
function map_lines(f, text::AbstractString)
    lines = split(text, '\n')
    mask = code_mask(lines)
    return join([mask[k] ? String(l) : f(l) for (k, l) in enumerate(lines)], '\n')
end

"The byte ranges of the inline code spans of `line`, backticks included."
function code_span_ranges(line::AbstractString)
    spans = UnitRange{Int}[]
    i = firstindex(line)
    n = ncodeunits(line)
    while i <= n
        if line[i] == '`'
            j = i
            while j <= n && line[j] == '`'
                j += 1
            end
            run = line[i:(j - 1)]
            k = findnext(run, line, j)
            # the closing run must be exactly as long as the opening one
            while k !== nothing && ((last(k) < n && line[last(k) + 1] == '`') || (first(k) > 1 && line[prevind(line, first(k))] == '`' && first(k) - 1 >= j))
                k = findnext(run, line, last(k) + 1)
            end
            if k === nothing
                i = j
                continue
            end
            push!(spans, i:last(k))
            i = last(k) + 1
        else
            i = nextind(line, i)
        end
    end
    return spans
end

"""
    map_text(f, line; code = identity)

Apply `f` to the parts of `line` that are outside inline code spans, and `code` to the
spans themselves.
"""
function map_text(f, line::AbstractString; code = identity)
    out = IOBuffer()
    seg = firstindex(line)
    for r in code_span_ranges(line)
        write(out, f(line[seg:prevind(line, first(r))]))
        write(out, code(line[r]))
        seg = last(r) + 1
    end
    seg <= ncodeunits(line) && write(out, f(line[seg:end]))
    return String(take!(out))
end

"""
    prose_lines(text) -> Vector{String}

The lines of `text` that are read as prose: those outside fenced code blocks and HTML
comments.
"""
function prose_lines(text::AbstractString)
    lines = split(text, '\n')
    mask = code_mask(lines)
    return [String(l) for (k, l) in enumerate(lines) if !mask[k]]
end

# ---------------------------------------------------------------------------
# Headings, labels and numbering
# ---------------------------------------------------------------------------

const HEADING = r"^(#{1,6})[ \t]+(.+?)[ \t]*$"
const ATTRS = r"\s*\{([^{}]*)\}\s*$"

struct Heading
    level::Int
    text::String      # markdown of the title, attributes removed
    id::String
    number::String    # "" when unnumbered
    line::Int
end

struct Label
    id::String
    kind::Symbol      # :sec, :fig, :tbl
    chapter::String
    number::String
end

"pandoc's identifier for a heading without an explicit one."
function slugify(text::AbstractString)
    s = lowercase(replace(text, r"`|\*|_(?=\w)|(?<=\w)_|\[|\]\([^)]*\)" => ""))
    s = replace(s, r"[^\p{L}\p{N}\s\-_.]" => "")
    s = replace(strip(s), r"\s+" => "-")
    return isempty(s) ? "section" : s
end

function parse_heading(line::AbstractString)
    m = match(HEADING, line)
    m === nothing && return nothing
    level = length(m.captures[1])
    text = String(m.captures[2])
    id = ""
    numbered = true
    a = match(ATTRS, text)
    if a !== nothing
        for attr in split(a.captures[1])
            if startswith(attr, "#")
                id = attr[2:end]
            elseif attr == "-" || attr == ".unnumbered"
                numbered = false
            end
        end
        text = String(rstrip(text[1:prevind(text, a.offset)]))
    end
    return (; level, text, id, numbered)
end

"Headings of a block of prose, in order, with their line numbers."
function prose_headings(p::Prose)
    hs = []
    lines = split(p.text, '\n')
    mask = code_mask(lines)
    for (k, line) in enumerate(lines)
        mask[k] && continue
        h = parse_heading(line)
        h === nothing || push!(hs, (h, p.line + k - 1))
    end
    return hs
end

const FIGURE_IMAGE = r"!\[((?:[^\[\]]|\[[^\[\]]*\])*)\]\(([^()\s]+)\)\{([^{}]*#fig:[^{}]*)\}"

"The labelled images of a line of prose. One written inside a code span is an example, not a figure."
function figure_images(line::AbstractString)
    spans = code_span_ranges(line)
    return [m for m in eachmatch(FIGURE_IMAGE, line) if !any(r -> m.offset in r, spans)]
end

struct BookIndex
    chapters::Vector{String}
    built::Set{String}            # chapters that get a page; the others are only numbered
    routes::Dict{String,String}
    headings::Dict{String,Vector{Heading}}
    labels::Dict{String,Label}
    citations::Vector{String}
end

"""
    build_index(chapters; bib_keys, built) -> BookIndex

Number every heading, figure and table of the chapters (a vector of `name => Chapter`
in reading order) and record where each label lives. Headings are numbered like
pandoc does: `#` starts a chapter (4), `##` a section (4.2), `###` a subsection (4.2.1).
Figures and tables are numbered through the whole book.

`built` names the chapters that get a page (all of them by default). The others still
take their place in the numbering, but references to them are not links and their
citations are not listed.
"""
function build_index(chapters::Vector{<:Pair{String,Chapter}}; bib_keys = Set{String}(), index_name = "index",
                     built = Set(first.(chapters)))
    counters = zeros(Int, 6)
    nfig = 0
    ntbl = 0
    headings = Dict{String,Vector{Heading}}()
    labels = Dict{String,Label}()
    routes = Dict{String,String}()
    cited = String[]
    function add_label!(id, kind, chapter, number)
        haskey(labels, id) && error("label `$id` is defined twice (in $(labels[id].chapter) and $chapter)")
        labels[id] = Label(id, kind, chapter, number)
    end
    function cite!(chapter, text)
        for m in eachmatch(r"@([A-Za-z][A-Za-z0-9_\-]*[A-Za-z0-9])", text)
            key = m.captures[1]
            chapter in built && key in bib_keys && !(key in cited) && push!(cited, key)
        end
    end
    for (name, ch) in chapters
        routes[name] = name == index_name ? "" : name * "/"
        hs = Heading[]
        used_ids = Set{String}()
        for b in ch.blocks
            if b isa Prose
                for (h, line) in prose_headings(b)
                    number = ""
                    if h.numbered && h.level <= 4
                        counters[h.level] += 1
                        counters[(h.level + 1):end] .= 0
                        number = join(counters[1:h.level], '.')
                    end
                    id = isempty(h.id) ? slugify(h.text) : h.id
                    if isempty(h.id)
                        base = id
                        k = 0
                        while id in used_ids
                            k += 1
                            id = "$base-$k"
                        end
                    end
                    push!(used_ids, id)
                    push!(hs, Heading(h.level, h.text, id, number, line))
                    if !isempty(h.id)
                        add_label!(h.id, :sec, name, number)
                    end
                end
                # code blocks, HTML comments and code spans hold examples, not figures or citations
                for line in prose_lines(b.text)
                    for m in figure_images(line)
                        id = match(r"#(fig:[A-Za-z0-9_\-]+)", m.captures[3]).captures[1]
                        nfig += 1
                        add_label!(id, :fig, name, string(nfig))
                    end
                    cite!(name, map_text(identity, line; code = _ -> ""))
                end
            elseif b isa Cell && !isempty(b.options.label)
                cite!(name, map_text(identity, b.options.caption; code = _ -> ""))
                id = b.options.label
                if startswith(id, "fig:")
                    nfig += 1
                    add_label!(id, :fig, name, string(nfig))
                else
                    ntbl += 1
                    add_label!(id, :tbl, name, string(ntbl))
                end
            end
        end
        headings[name] = hs
    end
    return BookIndex(first.(chapters), Set{String}(built), routes, headings, labels, cited)
end

# ---------------------------------------------------------------------------
# Resolving references, citations, footnotes, headings and figures in prose
# ---------------------------------------------------------------------------

const PREFIX = Dict(:sec => "Section", :fig => "Figure", :tbl => "Table")

"""
State for turning one chapter's prose into BonitoBook markdown.

`relroot` is the relative path from the chapter's page to the site root ("" for the
index page, "../" for every other page), so links work under any path prefix.
"""
mutable struct Context
    chapter::String
    index::BookIndex
    relroot::String
    bib::Dict{String,Any}
    footnotes::Vector{String}            # rendered html of each footnote, in order
    footnote_ids::Dict{String,Int}       # named footnote -> number
    footnote_defs::Dict{String,String}   # named footnote -> markdown
    unresolved::Vector{String}           # references to labels that do not exist
    unbuilt::Vector{String}              # references into chapters that have no page yet
    heading_cursor::Int
end

Context(chapter, index, relroot; bib = Dict{String,Any}()) =
    Context(chapter, index, relroot, bib, String[], Dict{String,Int}(), Dict{String,String}(), String[], String[], 0)

function href(ctx::Context, label::Label)
    label.chapter == ctx.chapter && return "#" * label.id
    label.chapter in ctx.index.built || return nothing
    return ctx.relroot * ctx.index.routes[label.chapter] * "#" * label.id
end

function ref_text(ctx::Context, kind::AbstractString, id::AbstractString, bare::Bool)
    full = "$kind:$id"
    label = get(ctx.index.labels, full, nothing)
    if label === nothing || isempty(label.number)
        if label === nothing
            push!(ctx.unresolved, full)
            return "**??**"
        end
        # an unnumbered heading: link with its title
        h = only(filter(h -> h.id == full, ctx.index.headings[label.chapter]))
        return link_or_text(ctx, h.text, label)
    end
    # a `#` heading is a chapter: its number has no dot
    prefix = label.kind == :sec && !occursin('.', label.number) ? "Chapter" : PREFIX[label.kind]
    text = bare ? label.number : "$prefix $(label.number)"
    return link_or_text(ctx, text, label)
end

function link_or_text(ctx::Context, text, label::Label)
    url = href(ctx, label)
    url === nothing || return "[$text]($url)"
    push!(ctx.unbuilt, "$(label.id) (in $(label.chapter))")
    return text
end

const REF = r"(-?)@(sec|fig|tbl):([A-Za-z0-9_\-:.]*[A-Za-z0-9_])"
const CITE_BRACKET = r"\[([^\[\]]*@[A-Za-z][^\[\]]*)\]"

function resolve_refs(ctx::Context, s::AbstractString)
    # [@fig:a] is the same as @fig:a
    s = replace(s, r"\[(-?@(?:sec|fig|tbl):[A-Za-z0-9_\-:.]*[A-Za-z0-9_])\]" => s"\1")
    s = replace(s, CITE_BRACKET => m -> cite_bracket(ctx, m))
    s = replace(s, REF => m -> begin
        mm = match(REF, m)
        ref_text(ctx, mm.captures[2], mm.captures[3], mm.captures[1] == "-")
    end)
    # narrative citations: @key, but only for keys in the bibliography
    s = replace(s, r"(?<![\w@./])@([A-Za-z][A-Za-z0-9_\-]*[A-Za-z0-9])" => m -> begin
        key = m[2:end]
        haskey(ctx.bib, key) ? cite_link(ctx, key, narrative = true) : m
    end)
    return s
end

function cite_link(ctx::Context, key; narrative = false, prefix = "", suffix = "")
    entry = ctx.bib[key]
    text = cite_text(entry; narrative)
    target = ctx.relroot * get(ctx.index.routes, "references", "references/") * "#ref-" * key
    return string(prefix, "[", text, "](", target, ")", suffix)
end

function cite_bracket(ctx::Context, m::AbstractString)
    inner = m[2:(end - 1)]
    parts = split(inner, ';')
    keys = [match(r"@([A-Za-z][A-Za-z0-9_\-]*[A-Za-z0-9])", p) for p in parts]
    # only a citation if every part cites a known key
    if any(k -> k === nothing || !haskey(ctx.bib, k.captures[1]), keys) || any(p -> occursin(r"@(sec|fig|tbl):", p), parts)
        return m
    end
    items = map(zip(parts, keys)) do (p, k)
        pre = strip(p[1:(k.offset - 1)])
        post = rstrip(p[(k.offset + length(k.match)):end])
        cite_link(ctx, k.captures[1]; prefix = isempty(pre) ? "" : pre * " ", suffix = post)
    end
    return "(" * join(items, "; ") * ")"
end

"""
    render_inline(md) -> String

HTML for a short piece of markdown (a heading, caption or footnote) without the
surrounding paragraph.
"""
function render_inline(md::AbstractString)
    p = Parser()
    enable!(p, DollarMathRule())
    html = CommonMark.html(p(md))
    html = strip(html)
    m = match(r"^<p>(.*)</p>$"s, html)
    return m === nothing ? String(html) : String(m.captures[1])
end

"Render a footnote body (may hold several paragraphs) to HTML."
function render_block(md::AbstractString)
    p = Parser()
    enable!(p, DollarMathRule())
    return String(strip(CommonMark.html(p(md))))
end

no_blank_lines(html) = replace(html, r"\n\s*\n" => "\n")

function footnote_ref(ctx::Context, n::Int)
    return "<sup class=\"fn-ref\" id=\"fnref-$n\"><a href=\"#fn-$n\">$n</a></sup>"
end

"""
Replace pandoc inline footnotes `^[...]` (which may contain brackets and code) and named
references `[^id]`. Both kinds are handled in one scan, so that footnotes are numbered in
the order the reader meets them.
"""
function inline_footnotes(ctx::Context, text::AbstractString)
    out = IOBuffer()
    i = firstindex(text)
    n = lastindex(text)
    while i <= n
        c = text[i]
        named = c == '[' ? match(r"\G\[\^([^\]\s]+)\]", text, i) : nothing
        if named !== nothing
            write(out, named_ref!(ctx, named.captures[1]))
            i += ncodeunits(named.match)
        elseif c == '`'
            # copy code spans verbatim
            j = i
            while j <= n && text[j] == '`'
                j = nextind(text, j)
            end
            run = text[i:prevind(text, j)]
            k = findnext(run, text, j)
            if k === nothing
                write(out, run)
                i = j
            else
                write(out, text[i:last(k)])
                i = nextind(text, last(k))
            end
        elseif c == '^' && i < n && text[nextind(text, i)] == '['
            j = nextind(text, nextind(text, i))
            depth = 1
            start = j
            while j <= n
                d = text[j]
                if d == '`'
                    k = j
                    while k <= n && text[k] == '`'
                        k = nextind(text, k)
                    end
                    run = text[j:prevind(text, k)]
                    e = findnext(run, text, k)
                    j = e === nothing ? k : nextind(text, last(e))
                    continue
                elseif d == '['
                    depth += 1
                elseif d == ']'
                    depth -= 1
                    depth == 0 && break
                end
                j = nextind(text, j)
            end
            j > n && error("unclosed inline footnote ^[ in $(ctx.chapter)")
            body = text[start:prevind(text, j)]
            push!(ctx.footnotes, "")
            num = length(ctx.footnotes)
            ctx.footnotes[num] = render_inline(resolve_refs(ctx, replace(body, r"\s*\n\s*" => " ")))
            write(out, footnote_ref(ctx, num))
            i = nextind(text, j)
        else
            write(out, c)
            i = nextind(text, i)
        end
    end
    return String(take!(out))
end

"Collect `[^id]: text` definitions (with indented continuation lines) and remove them."
function collect_footnote_defs!(ctx::Context, text::AbstractString)
    lines = split(text, '\n')
    mask = code_mask(lines)
    keep = String[]
    i = 1
    while i <= length(lines)
        m = mask[i] ? nothing : match(r"^\[\^([^\]\s]+)\]:\s?(.*)$", lines[i])
        if m === nothing
            push!(keep, lines[i])
            i += 1
            continue
        end
        body = [String(m.captures[2])]
        i += 1
        while i <= length(lines) && !mask[i] && (startswith(lines[i], "    ") || (isempty(strip(lines[i])) && i < length(lines) && startswith(lines[i + 1], "    ")))
            push!(body, String(strip(lines[i])))
            i += 1
        end
        ctx.footnote_defs[m.captures[1]] = join(body, '\n')
    end
    return join(keep, '\n')
end

"The reference mark of the named footnote `id`, which gets its number at its first use."
function named_ref!(ctx::Context, id::AbstractString)
    if !haskey(ctx.footnote_ids, id)
        haskey(ctx.footnote_defs, id) || error("footnote [^$id] has no definition in $(ctx.chapter)")
        push!(ctx.footnotes, "")
        n = length(ctx.footnotes)
        ctx.footnote_ids[id] = n
        ctx.footnotes[n] = render_block(resolve_refs(ctx, ctx.footnote_defs[id]))
    end
    return footnote_ref(ctx, ctx.footnote_ids[id])
end

function named_footnotes(ctx::Context, line::AbstractString)
    # definitions are already removed (`collect_footnote_defs!`), so `[^id]:` is a reference too
    return replace(line, r"\[\^([^\]\s]+)\]" => m -> named_ref!(ctx, m[3:(end - 1)]))
end

"Make a root-relative or relative local URL relative to the current page."
function local_url(ctx::Context, url::AbstractString)
    occursin(r"^[a-zA-Z][a-zA-Z0-9+.-]*:|^#|^//", url) && return String(url)
    return ctx.relroot * lstrip(url, '/')
end

function heading_html(ctx::Context, h::Heading)
    inner = render_inline(resolve_refs(ctx, h.text))
    num = isempty(h.number) ? "" : "<span class=\"secnum\">$(h.number)</span> "
    anchor = "<a class=\"anchor\" href=\"#$(h.id)\" aria-label=\"Link to this section\">#</a>"
    return "<h$(h.level) id=\"$(h.id)\">$(num)$(inner)$(anchor)</h$(h.level)>"
end

function figure_html(ctx::Context, alt, url, attrs)
    id = match(r"#(fig:[A-Za-z0-9_\-]+)", attrs).captures[1]
    w = match(r"width=([^\s}]+)", attrs)
    label = ctx.index.labels[id]
    style = w === nothing ? "" : " style=\"width: $(w.captures[1])\""
    cap = render_inline(map_text(s -> resolve_refs(ctx, s), alt))
    alt_text = replace(replace(alt, r"[`*_\[\]]" => ""), "&" => "&amp;", "<" => "&lt;", ">" => "&gt;", "\"" => "&quot;")
    return "<figure class=\"jds-figure\" id=\"$id\"><img src=\"$(local_url(ctx, url))\" alt=\"$alt_text\" loading=\"lazy\"$style>" *
           "<figcaption><span class=\"fignum\">Figure $(label.number):</span> $cap</figcaption></figure>"
end

"""
    resolve_prose(ctx, prose) -> String

Turn one block of chapter prose into the markdown BonitoBook renders: headings become
HTML with their number and anchor, references and citations become links, footnotes
are numbered (their text is collected in `ctx.footnotes`), labelled images become
numbered figures and local links are made relative to the page.
"""
function resolve_prose(ctx::Context, p::Prose)
    hs = ctx.index.headings[ctx.chapter]
    text = collect_footnote_defs!(ctx, p.text)
    text = inline_footnotes(ctx, text)
    text = map_lines(text) do line
        if parse_heading(line) !== nothing
            ctx.heading_cursor += 1
            return "\n" * heading_html(ctx, hs[ctx.heading_cursor]) * "\n"
        end
        # a labelled image is taken whole, so that code in its caption does not split it
        out = IOBuffer()
        pos = firstindex(line)
        for m in figure_images(line)
            write(out, resolve_text(ctx, line[pos:prevind(line, m.offset)]))
            write(out, "\n\n", figure_html(ctx, m.captures[1], m.captures[2], m.captures[3]), "\n\n")
            pos = m.offset + ncodeunits(m.match)
        end
        write(out, resolve_text(ctx, line[pos:end]))
        return String(take!(out))
    end
    return text
end

"References, footnote marks and local links of a piece of a line, outside its code spans."
function resolve_text(ctx::Context, piece::AbstractString)
    return map_text(piece) do s
        s = named_footnotes(ctx, s)
        s = resolve_refs(ctx, s)
        # local links and images, including those in raw HTML
        s = replace(s, r"(\]\()(/?)(?!(?:[a-zA-Z][a-zA-Z0-9+.-]*:|#|//))([^)\s]+)" => m -> begin
            mm = match(r"(\]\()(/?)([^)\s]+)", m)
            startswith(mm.captures[3], "../") ? m : mm.captures[1] * local_url(ctx, mm.captures[3])
        end)
        s = replace(s, r"((?:src|href)=\")/(?!/)" => SubstitutionString("\\1" * ctx.relroot))
        return s
    end
end

"HTML for the footnotes of a chapter, or an empty string."
function footnotes_html(ctx::Context)
    isempty(ctx.footnotes) && return ""
    items = map(enumerate(ctx.footnotes)) do (n, html)
        back = " <a class=\"fn-back\" href=\"#fnref-$n\" aria-label=\"Back to the text\">↩</a>"
        body = occursin(r"</p>\s*$", html) ? replace(html, r"</p>\s*$" => back * "</p>") : html * back
        "<li id=\"fn-$n\">$body</li>"
    end
    return no_blank_lines("<section class=\"footnotes\" aria-label=\"Footnotes\"><hr><ol>" * join(items) * "</ol></section>")
end

"Caption HTML for a cell's figure or table."
function caption_html(ctx::Context, o::CellOptions)
    isempty(o.label) && return ""
    label = ctx.index.labels[o.label]
    kind = PREFIX[label.kind]
    cap = isempty(o.caption) ? "" : " " * render_inline(resolve_refs(ctx, o.caption))
    return "<span class=\"fignum\">$kind $(label.number):</span>$cap"
end

# ---------------------------------------------------------------------------
# BibTeX
# ---------------------------------------------------------------------------

struct BibEntry
    key::String
    type::String
    fields::Dict{String,String}
end

"""
    parse_bibtex(src) -> Dict{String,BibEntry}

A small BibTeX reader: `@type{key, field = {value} | "value" | bare, ...}` with nested
braces. Comments (`%`) and `@comment`/`@string`/`@preamble` are skipped.
"""
function parse_bibtex(src::AbstractString)
    entries = Dict{String,BibEntry}()
    s = String(src)
    i = 1
    n = ncodeunits(s)
    while true
        at = findnext('@', s, i)
        at === nothing && break
        m = match(r"\G@\s*([A-Za-z]+)\s*\{", s, at)
        if m === nothing
            i = at + 1
            continue
        end
        type = lowercase(m.captures[1])
        j = at + length(m.match)
        # find the matching close brace of the entry
        depth = 1
        k = j
        while k <= n && depth > 0
            c = s[k]
            depth += c == '{' ? 1 : c == '}' ? -1 : 0
            k = nextind(s, k)
        end
        body = s[j:prevind(s, prevind(s, k))]
        i = k
        type in ("comment", "string", "preamble") && continue
        comma = findfirst(',', body)
        comma === nothing && continue
        key = strip(body[1:(comma - 1)])
        fields = Dict{String,String}()
        p = comma + 1
        bn = ncodeunits(body)
        while p <= bn
            fm = match(r"\G\s*([A-Za-z][A-Za-z0-9_\-]*)\s*=\s*", body, p)
            fm === nothing && break
            name = lowercase(fm.captures[1])
            p += length(fm.match)
            if body[p] == '{'
                d = 1
                q = nextind(body, p)
                while q <= bn && d > 0
                    d += body[q] == '{' ? 1 : body[q] == '}' ? -1 : 0
                    q = nextind(body, q)
                end
                value = body[nextind(body, p):prevind(body, prevind(body, q))]
                p = q
            elseif body[p] == '"'
                q = findnext('"', body, nextind(body, p))
                value = body[nextind(body, p):prevind(body, q)]
                p = nextind(body, q)
            else
                q = something(findnext(',', body, p), bn + 1)
                value = strip(body[p:prevind(body, q)])
                p = q
            end
            if name in ("author", "editor")
                # keep "{TEDx Talks}" together as one name
                value = replace(value, r"\{([^{}\\]*\s[^{}\\]*)\}" => m -> replace(m[2:(end - 1)], " " => "\u00a0"))
            end
            fields[name] = clean_tex(value)
            c = findnext(',', body, p)
            c === nothing && break
            p = c + 1
        end
        entries[key] = BibEntry(key, type, fields)
    end
    return entries
end

const ACCENTS = Dict('\'' => '\u0301', '"' => '\u0308', '^' => '\u0302', '`' => '\u0300', '~' => '\u0303')
const LETTERS = Dict("l" => "ł", "L" => "Ł", "o" => "ø", "O" => "Ø", "ss" => "ß", "aa" => "å", "ae" => "æ")

function clean_tex(v::AbstractString)
    v = replace(v, r"[ \t\n]+" => " ")
    v = replace(v, "\\&" => "&", "\\%" => "%", "\\_" => "_", "---" => "—", "--" => "–")
    v = replace(v, r"\\textemdash\b\s*" => "—", r"\\textendash\b\s*" => "–")
    # accents such as {\'n} or \"o become combining characters
    v = replace(v, r"\\(['\"^`~])\{?([A-Za-z])\}?" => m -> string(m[end] == '}' ? m[end - 1] : m[end], ACCENTS[m[2]]))
    v = replace(v, r"\\(l|L|o|O|ss|aa|ae)\b\s*" => m -> LETTERS[strip(m[2:end])])
    v = replace(v, "~" => " ")
    v = replace(v, r"\\[a-zA-Z]+\s*" => "")
    v = replace(v, r"[{}]" => "")
    return Base.Unicode.normalize(String(strip(v)), :NFC)
end

"Split a BibTeX author list into (family, given) pairs."
function authors(e::BibEntry)
    raw = get(e.fields, "author", get(e.fields, "editor", ""))
    isempty(raw) && return Tuple{String,String}[]
    return map(split(raw, r"\s+and\s+")) do a
        a = strip(a)
        if occursin(',', a)
            fam, given = split(a, ','; limit = 2)
            (String(strip(fam)), String(strip(given)))
        else
            parts = split(a, ' '; keepempty = false)
            length(parts) == 1 ? (String(a), "") : (String(parts[end]), join(parts[1:(end - 1)], ' '))
        end
    end
end

year(e::BibEntry) = first(get(e.fields, "year", get(e.fields, "date", "n.d.")), 4)

"Author-year text of a citation: `Bezanson et al. 2017`, or `Bezanson et al. (2017)`."
function cite_text(e::BibEntry; narrative = false)
    as = first.(authors(e))
    who = isempty(as) ? get(e.fields, "title", e.key) :
          length(as) == 1 ? as[1] :
          length(as) == 2 ? "$(as[1]) and $(as[2])" : "$(as[1]) et al."
    return narrative ? "$who ($(year(e)))" : "$who $(year(e))"
end

esc(s) = replace(s, "&" => "&amp;", "<" => "&lt;", ">" => "&gt;", "\"" => "&quot;")

"One bibliography entry as HTML, roughly in Chicago author-date style."
function bib_html(e::BibEntry)
    as = authors(e)
    names = map(enumerate(as)) do (i, (fam, given))
        isempty(given) ? fam : i == 1 ? "$fam, $given" : "$given $fam"
    end
    who = isempty(names) ? "" : length(names) == 1 ? names[1] :
          join(names[1:(end - 1)], ", ") * (length(names) > 2 ? "," : "") * " and " * names[end]
    f = e.fields
    title = get(f, "title", "")
    parts = String[]
    # a work without an author is listed by its title, which then comes before the year
    isempty(who) || push!(parts, esc(rstrip(who, '.')) * ".", year(e) * ".")
    container = get(f, "journal", get(f, "booktitle", ""))
    if e.type in ("book",)
        push!(parts, "<em>$(esc(title))</em>.")
        isempty(who) && push!(parts, year(e) * ".")
        haskey(f, "publisher") && push!(parts, esc(f["publisher"]) * ".")
    else
        push!(parts, "“$(esc(title)).”")
        isempty(who) && push!(parts, year(e) * ".")
        if !isempty(container)
            c = "<em>$(esc(container))</em>"
            haskey(f, "volume") && (c *= " $(esc(f["volume"]))")
            haskey(f, "number") && (c *= " ($(esc(f["number"])))")
            haskey(f, "pages") && (c *= ": $(esc(f["pages"]))")
            push!(parts, c * ".")
        elseif haskey(f, "howpublished")
            push!(parts, esc(f["howpublished"]) * ".")
        elseif haskey(f, "publisher") || haskey(f, "organization") || haskey(f, "institution")
            push!(parts, esc(get(f, "publisher", get(f, "organization", get(f, "institution", "")))) * ".")
        end
    end
    if haskey(f, "doi")
        url = "https://doi.org/" * f["doi"]
        push!(parts, "<a href=\"$(esc(url))\">$(esc(url))</a>.")
    elseif haskey(f, "url")
        push!(parts, "<a href=\"$(esc(f["url"]))\">$(esc(f["url"]))</a>.")
    end
    return "<li id=\"ref-$(e.key)\">" * join(parts, " ") * "</li>"
end

"Sort key of a bibliography entry: first author's family name, then year."
bib_sortkey(e::BibEntry) = (lowercase(isempty(authors(e)) ? get(e.fields, "title", e.key) : first(first(authors(e)))), year(e))

end # module
