"Packages that only build the website; a reader of the book does not need them."
const BUILD_ONLY = ("Bonito", "BonitoBook", "CommonMark", "FileIO", "HTTP", "Reexport")

"""
    pkg_deps()

List the packages that a reader needs to run the code in the book, with the versions that
the book was built with: the direct dependencies of the book's environment, without
Julia's standard library and without the packages in `BUILD_ONLY`.
"""
function pkg_deps()
    stdlibs = readdir(Sys.STDLIB)
    deps = [pair.second for pair in Pkg.dependencies()]
    deps = filter(p -> p.is_direct_dep, deps)
    deps = filter(p -> !isnothing(p.version), deps)
    deps = filter(p -> !(p.name in stdlibs) && !(p.name in BUILD_ONLY), deps)
    list = ["$(p.name) $(p.version)" for p in deps]
    sort!(list)
    return Base.Text(join(list, '\n'))
end
