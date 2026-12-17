"""
    pkg_deps()

List the direct dependencies of the book's environment with their versions.
"""
function pkg_deps()
    deps = [pair.second for pair in Pkg.dependencies()]
    deps = filter(p -> p.is_direct_dep, deps)
    deps = filter(p -> !isnothing(p.version), deps)
    list = ["$(p.name) $(p.version)" for p in deps]
    sort!(list)
    return Base.Text(join(list, '\n'))
end
