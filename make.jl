# Build the Julia Data Science website.
#
#     julia --project make.jl                  build the site into build/ and exit
#     julia --project make.jl --serve          serve build/ at http://127.0.0.1:8000/
#
# See contents/.bonitobook/README.md for the options and the chapter format.

const USAGE = """
usage: julia --project make.jl [options]

Build:
  --book FILE      the book's configuration (default: contents/book.toml)
  --out DIR        where to write the site (default: build)
  --only A,B       build only these chapters (and the home and references pages)

Serve a site that is already built (nothing is built):
  --serve          serve the output directory
  --port N         port to listen on (default: 8000)
  --prefix PATH    serve under this path, as GitHub Pages does (e.g. /JuliaDataScience/)
"""

const ROOT = @__DIR__

function parse_args(args)
    opts = Dict{String,Any}(
        "book" => joinpath(ROOT, "contents", "book.toml"),
        "out" => joinpath(ROOT, "build"),
        "only" => nothing,
        "serve" => false,
        "port" => 8000,
        "prefix" => "/",
    )
    i = 1
    while i <= length(args)
        a = args[i]
        if a in ("-h", "--help")
            print(USAGE)
            exit(0)
        elseif a == "--serve"
            opts["serve"] = true
        elseif a in ("--book", "--out", "--only", "--port", "--prefix")
            i < length(args) || (println(stderr, "$a needs a value\n\n", USAGE); exit(2))
            v = args[i + 1]
            key = a[3:end]
            opts[key] = key == "port" ? parse(Int, v) :
                        key == "only" ? split(v, ',') :
                        key in ("book", "out") ? abspath(v) : v
            i += 1
        else
            println(stderr, "unknown argument $a\n\n", USAGE)
            exit(2)
        end
        i += 1
    end
    p = opts["prefix"]
    opts["prefix"] = "/" * strip(p, '/') * (strip(p, '/') == "" ? "" : "/")
    return opts
end

const OPTS = parse_args(ARGS)

# ---------------------------------------------------------------------------
# Serving
# ---------------------------------------------------------------------------

using HTTP

const MIME_TYPES = Dict(
    ".html" => "text/html; charset=utf-8", ".js" => "text/javascript", ".mjs" => "text/javascript",
    ".css" => "text/css", ".json" => "application/json", ".png" => "image/png", ".jpg" => "image/jpeg",
    ".jpeg" => "image/jpeg", ".gif" => "image/gif", ".svg" => "image/svg+xml", ".ico" => "image/x-icon",
    ".mp4" => "video/mp4", ".woff2" => "font/woff2", ".wasm" => "application/wasm", ".bin" => "application/octet-stream",
)

"Serve the built site in `dir` under the path `prefix` (a request for `/` redirects there)."
function serve_site(dir, prefix, port)
    isfile(joinpath(dir, "index.html")) || error("$dir has no index.html; build the site first")
    root = realpath(dir)
    handler = function (req)
        path = HTTP.URIs.unescapeuri(first(split(req.target, '?')))
        path == "/" && prefix != "/" && return HTTP.Response(302, ["Location" => prefix], "")
        startswith(path, prefix) || return HTTP.Response(404, "not found")
        file = normpath(joinpath(root, path[(length(prefix) + 1):end]))
        (file == root || startswith(file, root * "/")) || return HTTP.Response(404, "not found")
        if isdir(file)
            endswith(path, "/") || return HTTP.Response(301, ["Location" => path * "/"], "")
            file = joinpath(file, "index.html")
        end
        isfile(file) || return HTTP.Response(404, "not found")
        mime = get(MIME_TYPES, lowercase(splitext(file)[2]), "application/octet-stream")
        return HTTP.Response(200, ["Content-Type" => mime], read(file))
    end
    println("Serving $dir at http://127.0.0.1:$port$prefix (Ctrl-C to stop)")
    HTTP.serve(handler, "127.0.0.1", port)
end

if OPTS["serve"]
    serve_site(OPTS["out"], OPTS["prefix"], OPTS["port"])
    exit(0)
end

# ---------------------------------------------------------------------------
# Building
# ---------------------------------------------------------------------------

using TOML
using Logging

const T0 = time()
elapsed() = round(time() - T0; digits = 1)

include(joinpath(ROOT, "contents", ".bonitobook", "book.jl"))
using .JDSBook
using .JDSBook: JDSFormat, Bonito, BonitoBook
using .JDSBook.JDSFormat: parse_chapter, parse_bibtex, build_index, Chapter
println("[$(elapsed())s] loaded the build packages"); flush(stdout)

"A logger that passes everything on and remembers every error message."
struct RecordingLogger <: AbstractLogger
    inner::AbstractLogger
    errors::Vector{String}
end
Logging.min_enabled_level(l::RecordingLogger) = Logging.min_enabled_level(l.inner)
Logging.shouldlog(l::RecordingLogger, args...) = Logging.shouldlog(l.inner, args...)
Logging.catch_exceptions(::RecordingLogger) = false
function Logging.handle_message(l::RecordingLogger, level, msg, args...; kw...)
    if level >= Logging.Error
        ex = get(kw, :exception, nothing)
        detail = ex isa Tuple ? sprint(showerror, ex[1]) : ex === nothing ? "" : sprint(showerror, ex)
        push!(l.errors, isempty(detail) ? string(msg) : "$msg: $(first(split(detail, '\n')))")
    end
    Logging.handle_message(l.inner, level, msg, args...; kw...)
end

plain_title(md) = strip(replace(md, r"[`*_]" => "", r"\[([^\]]*)\]\([^)]*\)" => s"\1"))

"""
Write one page: a Bonito app exported with its assets in `outdir/bonito/`, linked by
relative paths so the site works under any path prefix.
"""
function export_page(dom, title, description, outdir, route, favicon)
    dir = joinpath(outdir, route)
    mkpath(dir)
    file = joinpath(dir, "index.html")
    app = Bonito.App(dom; title, favicon = Bonito.Asset(favicon))
    session = Bonito.Session(Bonito.NoConnection(); asset_server = Bonito.AssetFolder(outdir, dir))
    errors = String[]
    logger = RecordingLogger(current_logger(), errors)
    try
        with_logger(logger) do
            Bonito.export_static(file, app; session)
        end
        err = session.init_error[]
        err === nothing || push!(errors, sprint(showerror, err))
    finally
        close(session)
    end
    html = read(file, String)
    occursin("<html", html) || push!(errors, "the page has no <html> element")
    # Bonito writes a bare <html> and <head>; give the page its language, a description and
    # the script that applies the reader's choice of theme before the page is drawn.
    html = replace(html, r"<html(?![^>]*\blang=)" => "<html lang=\"en\""; count = 1)
    esc = replace(description, "&" => "&amp;", "\"" => "&quot;", "<" => "&lt;")
    html = replace(html, "<head>" => "<head><meta name=\"description\" content=\"$esc\"><meta name=\"color-scheme\" content=\"light dark\">$(JDSBook.THEME_HEAD)"; count = 1)
    write(file, html)
    return errors
end

# Bonito ships KaTeX's stylesheet but not its fonts; load them from the same release.
const KATEX_VERSION = only(eachmatch(r"\bversion: \"([0-9.]+)\"", read(Bonito.dependency_path("katex.mjs"), String)))[1]
const KATEX_FONTS = "https://cdn.jsdelivr.net/npm/katex@$KATEX_VERSION/dist/fonts/"

function katex_fonts(outdir)
    dir = joinpath(outdir, "bonito", "css")
    isdir(dir) || return
    for f in readdir(dir; join = true)
        startswith(basename(f), "katex") && endswith(f, ".css") || continue
        css = replace(read(f, String), "url(fonts/" => "url($KATEX_FONTS")
        chmod(f, 0o644)   # copied from the read-only package directory
        write(f, css)
    end
end

"""
The first edition had one page per section, named after the section's label: `sec:join`
was `join.html`. Write a small page at each of those addresses that sends the reader to
the section's new place. Returns the number of pages written.
"""
function write_redirects(outdir, index)
    n = 0
    for name in index.chapters
        name in index.built || continue
        for (i, h) in enumerate(index.headings[name])
            h.level <= 2 || continue
            old = replace(h.id, r"^sec:" => "") * ".html"
            file = joinpath(outdir, old)
            (occursin('/', old) || ispath(file)) && continue
            page = isempty(index.routes[name]) ? "./" : index.routes[name]
            anchor = i == 1 ? "" : "#" * h.id
            target = page * anchor
            # An old link to a subsection (`syntax.html#sec:struct`) keeps its anchor: the
            # subsection is on the same new page. Without a script, the section opens.
            write(file, """
                <!DOCTYPE html>
                <html lang="en"><head><meta charset="utf-8"><title>Julia Data Science</title>
                <meta name="robots" content="noindex"><link rel="canonical" href="$target">
                <script>location.replace("$page" + (location.hash || "$anchor"));</script>
                <meta http-equiv="refresh" content="0; url=$target"></head>
                <body><p>This page has moved to <a href="$target">$target</a>.</p></body></html>
                """)
            n += 1
        end
    end
    return n
end

"""
The page GitHub Pages shows for an address that does not exist. It can be served from any
depth, so it finds the site's root from its own address. It has the browser's own light or
dark colors, in the theme the reader chose in the book if they chose one.
"""
function write_404(outdir, title)
    write(joinpath(outdir, "404.html"), """
        <!DOCTYPE html>
        <html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
        <meta name="color-scheme" content="light dark"><meta name="robots" content="noindex"><title>Page not found · $title</title>
        <script>try{var t=localStorage.getItem("$(JDSBook.THEME_KEY)");if(t==="light"||t==="dark")document.documentElement.style.colorScheme=t}catch(e){}</script>
        <style>body { font-family: system-ui, sans-serif; max-width: 34rem; margin: 20vh auto; padding: 0 1.25rem; line-height: 1.6; }</style></head>
        <body><h1>Page not found</h1>
        <p>There is no page at this address. The <a id="home" href="/">table of contents</a> lists every chapter of $title.</p>
        <script>
        // on github.io the site lives under the repository's name
        var first = location.pathname.split("/")[1];
        if (location.hostname.endsWith(".github.io") && first) document.getElementById("home").href = "/" + first + "/";
        </script></body></html>
        """)
end

function build(opts)
    book_toml = opts["book"]
    cfg = TOML.parsefile(book_toml)
    srcdir = dirname(book_toml)
    outdir = opts["out"]

    # (a) Work on a copy: BonitoBook rewrites the markdown files it loads.
    tmp = mktempdir()
    work = joinpath(tmp, "contents")
    cp(srcdir, work)
    bbdir = joinpath(tmp, "pages")
    mkpath(bbdir)
    style_dir = isdir(joinpath(work, ".bonitobook")) ? joinpath(work, ".bonitobook") : joinpath(ROOT, "contents", ".bonitobook")
    cp(style_dir, joinpath(bbdir, ".bonitobook"))

    # (b) The chapter list lives in book.toml.
    names = String.(cfg["chapters"])
    index_name = first(names)
    bib_chapter = get(cfg, "bibliography_chapter", "references")
    built = copy(names)
    if opts["only"] !== nothing
        only = Set(String.(opts["only"]))
        for n in only
            n in names || error("--only: there is no chapter `$n` in $book_toml")
        end
        built = filter(n -> n in only || n == index_name || n == bib_chapter, built)
    end

    parsed = Pair{String,Chapter}[]
    for n in names
        file = joinpath(work, n * ".md")
        isfile(file) || error("$book_toml lists `$n`, but $(relpath(joinpath(srcdir, n * ".md"), ROOT)) does not exist")
        push!(parsed, n => parse_chapter(read(file, String)))
    end
    bibfile = joinpath(work, get(cfg, "bibliography", "references.bib"))
    bib = isfile(bibfile) ? parse_bibtex(read(bibfile, String)) : Dict{String,JDSFormat.BibEntry}()
    index = build_index(parsed; bib_keys = Set(keys(bib)), index_name, built = Set(built))

    # Start from an empty output directory, but never delete one that make.jl did not write.
    marker = joinpath(outdir, ".jds-build")
    if isdir(outdir) && !isempty(readdir(outdir))
        isfile(marker) || error("$outdir exists and was not written by make.jl; remove it or choose another --out")
        rm(outdir; recursive = true)
    end
    mkpath(outdir)
    touch(marker)

    site = JDSBook.Site(; title = cfg["title"], subtitle = get(cfg, "subtitle", ""), repo = get(cfg, "repo", ""),
        license_html = get(cfg, "license", ""), index, bib, outdir, bibliography_chapter = bib_chapter)
    favicon = joinpath(ROOT, "images", "favicon.png")

    failures = String[]
    notes = String[]
    timings = Pair{String,Float64}[]
    for name in built
        t = time()
        source = "contents/$name.md"
        # (c) every cell runs, in a fresh module per chapter
        cb = JDSBook.load_chapter(name, joinpath(work, name * ".md"), bbdir, site)
        cb.source = source
        # The cells load packages (`using JDS`), so everything that shows their values
        # must run in the newest world, or DataFrames' `show` methods are not seen.
        cellfails = Base.invokelatest(JDSBook.run!, cb, site; workdir = mktempdir(tmp))
        append!(failures, cellfails)
        heading = site.index.headings[name][1]
        title = name == index_name ? site.title : "$(plain_title(heading.text)) · $(site.title)"
        description = name == index_name ? site.subtitle : "$(plain_title(heading.text)), from $(site.title)"
        dom = Base.invokelatest(JDSBook.page, cb, site)
        # references are checked once the page is made, because captions are resolved then
        for r in unique(cb.ctx.unresolved)
            push!(failures, "$source: unknown reference @$r")
        end
        for r in unique(cb.ctx.unbuilt)
            push!(notes, "$source: @$r is not a link, because that chapter is not built yet")
        end
        for e in Base.invokelatest(export_page, dom, title, description, outdir, index.routes[name], favicon)
            push!(failures, "$source: rendering the page failed: $e")
        end
        JDSBook.close_chapter(cb)
        push!(timings, name => time() - t)
        println("[$(elapsed())s] $name ($(round(time() - t; digits = 1))s, $(count(b -> b isa JDSFormat.Cell, cb.blocks)) cells)", isempty(cellfails) ? "" : ", $(length(cellfails)) failed")
        flush(stdout)
    end

    # (f) images and the favicon
    cp(joinpath(ROOT, "images"), joinpath(outdir, "images"); force = true)
    katex_fonts(outdir)
    opts["only"] === nothing && println("Wrote $(write_redirects(outdir, index)) redirects from the first edition's addresses")
    write_404(outdir, cfg["title"])
    touch(joinpath(outdir, ".nojekyll"))
    # the site's custom domain, at the root of the site
    cp(joinpath(ROOT, "CNAME"), joinpath(outdir, "CNAME"); force = true)
    rm(tmp; recursive = true, force = true)

    println("\nBuilt $(length(built)) of $(length(names)) chapters into $outdir in $(elapsed())s")
    isempty(notes) || println("\nNotes:\n  ", join(unique(notes), "\n  "))
    if !isempty(failures)
        println(stderr, "\nThe build failed:\n  ", join(failures, "\n  "))
        return false
    end
    return true
end

ok = build(OPTS)
exit(ok ? 0 : 1)
