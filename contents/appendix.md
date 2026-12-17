# Appendix {#sec:appendix}

```julia (editor=false, output=false)
using Dates
import JDS
```

## Packages Versions {#sec:appendix_pkg}

```julia (editor=false)
HTML("<p>This book is built with Julia $(string(VERSION)) and the following packages:</p>")
```

```julia (editor=false)
JDS.pkg_deps()
```

```julia (editor=false)
let
    date = today()
    hour = Dates.hour(now())
    min = Dates.minute(now())

    HTML("<p>Build: $date $hour:$min UTC</p>")
end
```
