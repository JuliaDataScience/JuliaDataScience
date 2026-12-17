# Appendix {#sec:appendix}

```julia (editor=false, output=false)
using Dates
import JDS
```

## Package Versions {#sec:appendix_pkg}

```julia (editor=false)
HTML("<p>This book is built with Julia $(string(VERSION)). Besides Julia's standard library, its code uses the following packages:</p>")
```

```julia (editor=false)
JDS.pkg_deps()
```

```julia (editor=false)
let
    built = Dates.format(now(UTC), "yyyy-mm-dd HH:MM")
    HTML("<p>Build: $built UTC</p>")
end
```
