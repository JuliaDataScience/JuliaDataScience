# The book's style sheet. BonitoBook evaluates this file in each chapter's book and puts
# the value of its last expression on the page; here that is one <style> element.
#
# Light and dark colors follow the reader's system setting (prefers-color-scheme), unless
# the reader chose the other theme with the button on the page: then <html> carries
# data-theme="light" or data-theme="dark" (see THEME_HEAD and THEME_BUTTON in book.jl).
# The dark colors are written once here and put under both conditions.
#
# The --bonito-widget-* values and accent-color are Bonito's own, for its widgets. Bonito
# sets them on every page from the system setting alone, so they are repeated here to
# follow the button. No chapter has a widget today; this keeps one right if it is added.
let dark = raw"""
  color-scheme: dark;
  accent-color: #6ea8e0;
  --bg: #17181b;
  --bg-side: #1d1f23;
  --fg: #e3e1dc;
  --muted: #9ba1aa;
  --rule: #34373d;
  --accent: #c792ea;
  --accent-soft: rgba(199, 146, 234, 0.10);
  --link: #8ab4f8;
  --code-bg: #212328;
  --code-fg: #dcdfe4;
  --out-rule: #4a4e56;
  --note-bg: #1f1d26;
  --hl-kw: #c678dd; --hl-fd: #61afef; --hl-fc: #61afef; --hl-ty: #e5c07b;
  --hl-cm: #7f848e; --hl-ma: #e06c9f; --hl-st: #98c379; --hl-sy: #d19a66;
  --hl-nu: #d19a66; --hl-op: #a8b0bc; --hl-bi: #56b6c2; --hl-er: #e06c75;
  --bonito-widget-bg: #2a2a2e; --bonito-widget-fg: #e8e8ea; --bonito-widget-border: #52525b;
  --bonito-widget-hover-bg: #3a3a40; --bonito-widget-muted-bg: #36363c; --bonito-widget-accent: #6ea8e0;
  --plot-filter: brightness(0.92);
  --show-moon: none; --show-sun: block;
"""
    DOM.style(raw"""
:root {
  color-scheme: light dark;
  --font-text: Charter, "Bitstream Charter", "Sitka Text", Cambria, "Iowan Old Style", Georgia, "DejaVu Serif", serif;
  --font-ui: system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
  --font-code: ui-monospace, "JetBrains Mono", "SF Mono", Menlo, Consolas, "DejaVu Sans Mono", monospace;
  --side-width: 17.5rem;
}
:root, :root[data-theme="light"] {
  accent-color: #3182bb;
  --bg: #fdfcfa;
  --bg-side: #f5f3ef;
  --fg: #1f2328;
  --muted: #5f6670;
  --rule: #dcd8d0;
  --accent: #8a3fa8;
  --accent-soft: rgba(138, 63, 168, 0.08);
  --link: #2f5e9e;
  --code-bg: #f3f1ec;
  --code-fg: #24292f;
  --out-rule: #c9c3b8;
  --note-bg: #f4f1fa;
  --hl-kw: #a626a4; --hl-fd: #4078f2; --hl-fc: #4078f2; --hl-ty: #b35c00;
  --hl-cm: #7c8189; --hl-ma: #b8418c; --hl-st: #3a7d2a; --hl-sy: #986801;
  --hl-nu: #986801; --hl-op: #56606b; --hl-bi: #0e7c86; --hl-er: #c0392b;
  --bonito-widget-bg: #ffffff; --bonito-widget-fg: #1a1a1a; --bonito-widget-border: #9ca3af;
  --bonito-widget-hover-bg: #f3f4f6; --bonito-widget-muted-bg: #f3f4f6; --bonito-widget-accent: #3182bb;
  --plot-filter: none;
  --show-moon: block; --show-sun: none;
}
:root[data-theme="light"] { color-scheme: light; }
@media (prefers-color-scheme: dark) {
  :root:not([data-theme="light"]) {
""" * dark * raw"""  }
}
:root[data-theme="dark"] {
""" * dark * raw"""}

html { background: var(--bg); -webkit-text-size-adjust: 100%; }
body {
  margin: 0; background: var(--bg); color: var(--fg);
  font-family: var(--font-text); font-size: 1.0625rem; line-height: 1.62;
  text-rendering: optimizeLegibility; font-kerning: normal;
}
a { color: var(--link); text-decoration-thickness: 0.06em; text-underline-offset: 0.15em; }
a:hover { text-decoration-thickness: 0.12em; }

/* ---------- layout ---------- */
.jds-book { min-height: 100vh; }
.jds-nav-toggle { position: absolute; opacity: 0; pointer-events: none; }
.jds-sidebar {
  position: fixed; top: 0; bottom: 0; left: 0; width: var(--side-width);
  overflow-y: auto; overscroll-behavior: contain;
  background: var(--bg-side); border-right: 1px solid var(--rule);
  padding: 0 1.25rem 3rem; box-sizing: border-box;
  font-family: var(--font-ui); font-size: 0.9rem; line-height: 1.4;
}
.jds-main { margin-left: var(--side-width); padding: 0 2.5rem; }
.jds-chapter, .jds-prevnext, .jds-footer { max-width: 44rem; margin: 0 auto; }
.jds-chapter { padding: 2.5rem 0 1rem; overflow-wrap: break-word; }
.jds-topbar { display: none; }
.jds-sidebar-head {
  display: flex; align-items: flex-start; justify-content: space-between; gap: 0.5rem;
  /* The table of contents opens scrolled to the current chapter; the title and the theme
     button stay in view above it. The sidebar has no padding at the top, this row has it,
     so nothing shows above the row once it is pinned. */
  position: sticky; top: 0; z-index: 1;
  margin: 0 -1.25rem; padding: 1.75rem 1.25rem 0.4rem; background: var(--bg-side);
}
.jds-theme-button {
  display: inline-flex; align-items: center; justify-content: center; flex: none;
  width: 2.25rem; height: 2.25rem; margin: -0.4rem -0.4rem 0 0; padding: 0;
  border: none; border-radius: 0.4rem; background: none; color: var(--muted); cursor: pointer;
}
/* shown by the script that makes it work, so a reader without scripts sees no dead button */
.jds-theme-button[hidden] { display: none; }
/* a touch screen keeps :hover on the button after a tap, so only a pointer gets it */
@media (hover: hover) {
  .jds-theme-button:hover { background: var(--accent-soft); color: var(--fg); }
}
.jds-theme-button:focus-visible { outline: 2px solid var(--accent); outline-offset: -2px; }
.jds-theme-button svg { width: 1.2rem; height: 1.2rem; }
/* the icon names the theme a click switches to */
.jds-theme-button .jds-moon { display: var(--show-moon); }
.jds-theme-button .jds-sun { display: var(--show-sun); }
.jds-scrim { display: none; }

@media (max-width: 1023px) {
  .jds-main { margin-left: 0; padding: 0 1.1rem; }
  .jds-chapter { padding-top: 1.25rem; }
  .jds-topbar {
    display: flex; align-items: center; gap: 0.75rem;
    position: sticky; top: 0; z-index: 30; height: 3rem; padding: 0 0.75rem;
    background: var(--bg); border-bottom: 1px solid var(--rule);
    font-family: var(--font-ui);
  }
  .jds-brand { color: var(--fg); text-decoration: none; font-weight: 600; font-size: 1rem; }
  .jds-topbar .jds-theme-button { margin: 0 0 0 auto; }
  /* the top bar has the button on a narrow screen */
  .jds-sidebar .jds-theme-button { display: none; }
  .jds-menu-button {
    display: inline-flex; flex-direction: column; justify-content: center; gap: 4px;
    width: 2.5rem; height: 2.5rem; cursor: pointer; padding: 0 0.55rem; box-sizing: border-box;
  }
  .jds-menu-button span { display: block; height: 2px; background: var(--fg); border-radius: 1px; }
  .jds-sidebar {
    z-index: 50; width: min(85vw, 20rem); transform: translateX(-102%);
    /* hidden once it has slid out, so the keyboard does not reach its links */
    visibility: hidden; transition: transform 0.2s ease-out, visibility 0s 0.2s;
  }
  /* The shadow belongs to the open drawer only; on the closed one it shows at the screen edge. */
  .jds-nav-toggle:checked ~ .jds-sidebar {
    transform: none; box-shadow: 0 0 2rem rgba(0, 0, 0, 0.25);
    visibility: visible; transition: transform 0.2s ease-out;
  }
  .jds-nav-toggle:checked ~ .jds-scrim {
    display: block; position: fixed; inset: 0; z-index: 40; background: rgba(0, 0, 0, 0.35);
  }
  .jds-nav-toggle:focus-visible ~ .jds-topbar .jds-menu-button { outline: 2px solid var(--accent); }
}

/* ---------- table of contents ---------- */
.jds-sidebar-title { display: block; color: var(--fg); font-weight: 700; font-size: 1.15rem; text-decoration: none; }
.jds-sidebar-subtitle { margin: 0.15rem 0 1.5rem; color: var(--muted); font-size: 0.85rem; }
.jds-toc, .jds-toc ul { list-style: none; margin: 0; padding: 0; }
.jds-toc li { margin: 0; }
.jds-toc a {
  display: block; padding: 0.3rem 0.6rem; border-radius: 0.3rem; color: var(--fg);
  text-decoration: none; border-left: 2px solid transparent;
}
.jds-toc a:hover { background: var(--accent-soft); }
.jds-toc-l1 > a { font-weight: 600; margin-top: 0.6rem; }
.jds-toc-l2 > a { padding-left: 1.4rem; }
.jds-toc-l3 > a { padding-left: 2.2rem; }
.jds-toc .jds-current > a { background: var(--accent-soft); border-left-color: var(--accent); color: var(--accent); }
.jds-toc .jds-here > a { border-left-color: var(--accent); }
.jds-toc-sections a { padding-left: 2.2rem; font-size: 0.85rem; color: var(--muted); }
.jds-toc-l1 .jds-toc-sections a { padding-left: 1.4rem; }
.jds-toc .secnum, .jds-navtitle .secnum { color: var(--muted); font-variant-numeric: tabular-nums; margin-right: 0.15rem; }
.jds-toc code { font-size: 0.85em; }

/* ---------- prose ---------- */
.jds-chapter h1, .jds-chapter h2, .jds-chapter h3, .jds-chapter h4 {
  font-family: var(--font-ui); line-height: 1.25; letter-spacing: -0.01em; position: relative;
}
.jds-chapter h1 { font-size: 2.1rem; margin: 0.5rem 0 1.5rem; }
.jds-chapter h2 { font-size: 1.6rem; margin: 2.75rem 0 1rem; }
.jds-chapter h3 { font-size: 1.25rem; margin: 2.25rem 0 0.75rem; }
.jds-chapter h4 { font-size: 1.05rem; margin: 1.75rem 0 0.5rem; }
.jds-chapter .secnum { color: var(--muted); font-weight: 500; margin-right: 0.35rem; font-variant-numeric: tabular-nums; }
.jds-chapter .anchor {
  margin-left: 0.45rem; color: var(--muted); text-decoration: none; opacity: 0; font-weight: 400;
}
.jds-chapter :is(h1, h2, h3, h4):hover .anchor, .jds-chapter .anchor:focus { opacity: 1; }
.jds-chapter p, .jds-chapter ul, .jds-chapter ol { margin: 0 0 1.1rem; }
.jds-chapter li { margin: 0.2rem 0; }
.jds-chapter li > p { margin: 0.3rem 0; }
.markdown-body { display: contents; }
.jds-chapter blockquote {
  margin: 1.5rem 0; padding: 0.85rem 1.1rem; border-left: 3px solid var(--accent);
  background: var(--note-bg); border-radius: 0 0.4rem 0.4rem 0;
}
.jds-chapter blockquote > :last-child { margin-bottom: 0; }
.jds-chapter hr { border: none; border-top: 1px solid var(--rule); margin: 2rem 0; }
.jds-chapter img { max-width: 100%; height: auto; }
.jds-chapter :not(pre) > code {
  font-family: var(--font-code); font-size: 0.86em; background: var(--code-bg);
  padding: 0.1em 0.3em; border-radius: 0.25rem; overflow-wrap: anywhere;
}
.jds-chapter sup.fn-ref { font-size: 0.75em; line-height: 0; margin-left: 0.05em; }
.jds-chapter sup.fn-ref a { text-decoration: none; padding: 0 0.1em; }
.footnotes { font-size: 0.9rem; color: var(--muted); margin-top: 3rem; }
.footnotes ol { padding-left: 1.4rem; }
.fn-back { text-decoration: none; }
.jds-references { list-style: none; padding: 0; }
.jds-references li { padding-left: 1.5rem; text-indent: -1.5rem; margin-bottom: 0.7rem; overflow-wrap: anywhere; }
.jds-muted { color: var(--muted); }
.katex-display { overflow-x: auto; overflow-y: hidden; }

/* ---------- code, outputs, figures, tables ---------- */
.jds-cell { margin: 1.25rem 0 1.5rem; }
pre.jds-code, pre.jds-output, pre.jds-stdout {
  font-family: var(--font-code); font-size: 0.84rem; line-height: 1.5;
  margin: 0; padding: 0.8rem 1rem; overflow-x: auto; tab-size: 4;
  -webkit-overflow-scrolling: touch;
}
pre.jds-code { background: var(--code-bg); color: var(--code-fg); border-radius: 0.45rem; }
.jds-chapter > .markdown-body pre.jds-code, .jds-chapter li pre.jds-code { margin: 1rem 0; }
pre.jds-output, pre.jds-stdout {
  color: var(--fg); background: transparent; border-left: 2px solid var(--out-rule);
  border-radius: 0; margin-top: 0.5rem; padding: 0.4rem 0.9rem;
}
pre.jds-stdout { color: var(--muted); }
.jds-cell-error pre.jds-output { border-left-color: var(--hl-er); color: var(--hl-er); }
.jds-code .kw { color: var(--hl-kw); } .jds-code .fd { color: var(--hl-fd); }
.jds-code .fc { color: var(--hl-fc); } .jds-code .ty { color: var(--hl-ty); }
.jds-code .cm { color: var(--hl-cm); font-style: italic; } .jds-code .ma { color: var(--hl-ma); }
.jds-code .st { color: var(--hl-st); } .jds-code .sy { color: var(--hl-sy); }
.jds-code .nu { color: var(--hl-nu); } .jds-code .op { color: var(--hl-op); }
.jds-code .bi { color: var(--hl-bi); } .jds-code .er { color: var(--hl-er); }

.jds-scroll { overflow-x: auto; -webkit-overflow-scrolling: touch; max-width: 100%; }
.jds-result { margin-top: 0.6rem; }
.jds-figure, .jds-table { margin: 1rem 0 0; }
.jds-figure { text-align: center; }
.jds-figure figcaption, .jds-table figcaption {
  font-family: var(--font-ui); font-size: 0.88rem; color: var(--muted); line-height: 1.45;
}
.jds-figure figcaption { margin-top: 0.6rem; text-align: center; }
.jds-table figcaption { margin-bottom: 0.4rem; }
.fignum { font-weight: 600; color: var(--fg); }
img.jds-plot, .jds-figure img { max-width: 100%; height: auto; border-radius: 0.3rem; vertical-align: middle; }
.jds-webgl { display: inline-block; max-width: 100%; border-radius: 0.3rem; overflow: hidden; }
/* WGLMakie sizes its canvas in pixels; let it shrink on a phone, keeping its shape. */
.jds-chapter canvas { max-width: 100%; height: auto !important; }
/* plots keep their white background; the dark theme dims them a little */
img.jds-plot, .jds-figure img, .jds-webgl { filter: var(--plot-filter); }

/* tables, including the HTML that DataFrames.jl prints */
.jds-chapter table {
  border-collapse: collapse; font-family: var(--font-ui); font-size: 0.86rem;
  font-variant-numeric: tabular-nums; margin: 0.25rem 0 1rem; min-width: 12rem;
}
.jds-chapter th, .jds-chapter td { padding: 0.3rem 0.75rem; text-align: left; border: none; white-space: nowrap; }
.jds-chapter thead tr:first-child th { border-top: 1.5px solid var(--fg); }
.jds-chapter thead tr:last-child th { border-bottom: 1px solid var(--fg); }
.jds-chapter tbody tr:last-child td { border-bottom: 1.5px solid var(--fg); }
.jds-chapter table.data-frame thead tr.subheader th { font-weight: 400; color: var(--muted); font-size: 0.8rem; padding-top: 0; }
.jds-chapter table.data-frame thead tr:first-child th:first-child,
.jds-chapter table.data-frame tbody td:first-child { color: var(--muted); }
.jds-html > div > div[style*="float"] { float: none !important; font-family: var(--font-ui); font-size: 0.8rem; color: var(--muted); }
.jds-doc { border-left: 2px solid var(--out-rule); padding-left: 1rem; font-size: 0.95rem; margin-top: 0.5rem; }
.jds-doc pre { background: var(--code-bg); padding: 0.6rem 0.8rem; border-radius: 0.4rem; overflow-x: auto; font-size: 0.82rem; }

/* ---------- navigation ---------- */
.jds-prevnext { display: flex; justify-content: space-between; gap: 1rem; padding: 2rem 0 1rem; border-top: 1px solid var(--rule); margin-top: 3rem; }
.jds-prevnext a {
  flex: 1 1 0; display: flex; flex-direction: column; gap: 0.15rem; max-width: 48%;
  padding: 0.75rem 1rem; border: 1px solid var(--rule); border-radius: 0.5rem;
  text-decoration: none; font-family: var(--font-ui);
}
.jds-prevnext a:hover { border-color: var(--accent); }
.jds-prevnext .jds-next { margin-left: auto; text-align: right; }
.jds-dir { font-size: 0.78rem; color: var(--muted); text-transform: uppercase; letter-spacing: 0.05em; }
.jds-navtitle { color: var(--fg); font-weight: 600; }
.jds-footer { padding: 1rem 0 3rem; font-family: var(--font-ui); font-size: 0.82rem; color: var(--muted); }
@media (max-width: 599px) {
  body { font-size: 1rem; }
  .jds-chapter h1 { font-size: 1.75rem; }
  .jds-chapter h2 { font-size: 1.4rem; }
  .jds-prevnext { flex-direction: column; }
  .jds-prevnext a { max-width: none; }
  pre.jds-code, pre.jds-output, pre.jds-stdout { font-size: 0.8rem; }
  /* A figure's `width` option is meant for a wide page; a phone gives it the full column. */
  img.jds-plot, .jds-figure img { width: auto !important; }
}
@media print {
  .jds-sidebar, .jds-topbar, .jds-prevnext, .jds-theme-button { display: none; }
  .jds-main { margin: 0; }
}
""")
end
