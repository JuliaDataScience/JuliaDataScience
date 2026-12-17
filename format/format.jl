# Format the Julia code with JuliaFormatter, using the options in
# .JuliaFormatter.toml, and remove trailing whitespace from the sources.
# Files are changed in place. From the repository root:
#
#     julia --project=format -e 'using Pkg; Pkg.instantiate()'
#     julia --project=format format/format.jl
#
# CI runs this and fails if it changed any file.

using JuliaFormatter: format

const ROOT = dirname(@__DIR__)

# Formatted by JuliaFormatter, recursively.
const JULIA_PATHS = ["src", "format"]

# Checked for trailing whitespace, not recursively. Directories that do not
# exist are skipped.
const TEXT_DIRS = ["contents", "pandoc", "src"]
const TEXT_EXTENSIONS = [".jl", ".md", ".bib"]

function text_files()
    files = String[]
    for dir in joinpath.(ROOT, TEXT_DIRS)
        isdir(dir) || continue
        for file in readdir(dir; join=true)
            isfile(file) && last(splitext(file)) in TEXT_EXTENSIONS && push!(files, file)
        end
    end
    return files
end

function remove_trailing_whitespace(path)
    text = read(path, String)
    stripped = join(rstrip.(split(text, '\n'), Ref((' ', '\t'))), '\n')
    stripped == text && return true
    write(path, stripped)
    return false
end

function main()
    formatted = format(joinpath.(ROOT, JULIA_PATHS); throw_on_error=true)
    # Run after JuliaFormatter, which can leave trailing whitespace behind.
    for file in text_files()
        remove_trailing_whitespace(file) ||
            println("Removed trailing whitespace from ", relpath(file, ROOT))
    end
    formatted || println("JuliaFormatter changed files in: ", join(JULIA_PATHS, ", "))
    return nothing
end

main()
