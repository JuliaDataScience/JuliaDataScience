<p align="center">
  <img width="30%" src="https://user-images.githubusercontent.com/20724914/137383342-b140f99e-5588-4862-a5e0-de3c30dfd588.png">
</p>

<h1 align="center">Julia Data Science</h1>

<h3 align="center">
  Open source and open access book for data science in Julia.
</h3>

[![CI](https://github.com/JuliaDataScience/JuliaDataScience/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/JuliaDataScience/JuliaDataScience/actions/workflows/CI.yml?query=branch%3Amain)
[![CC BY-NC-SA 4.0][cc-by-nc-sa-shield]][cc-by-nc-sa]
[![Code Style: Blue](https://img.shields.io/badge/code%20style-blue-4495d1.svg)](https://github.com/invenia/BlueStyle)

You can read the full book on <https://juliadatascience.github.io/JuliaDataScience>.

This is the second edition of the book.

## Building the book

The book is built with [BonitoBook](https://github.com/SimonDanisch/BonitoBook.jl) and needs Julia 1.13.
From the repository root, run:

```sh
julia --project -e 'using Pkg; Pkg.instantiate()'
julia --project make.jl
```

This writes the site to `build/`.
To read the built site, run `julia --project make.jl --serve` and open <http://127.0.0.1:8000/>.
Serving does not rebuild, so run `make.jl` again after you edit a chapter.
The chapter format and the build options are described in [`contents/.bonitobook/README.md`](contents/.bonitobook/README.md).
The `.justfile` has the same commands as `just build` and `just serve`.

## LICENSE

This book is licensed under [Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International][cc-by-nc-sa].

[![CC BY-NC-SA 4.0][cc-by-nc-sa-image]][cc-by-nc-sa]

Also using an image from the Love pack by Freepik at [Flaticon](https://www.flaticon.com/free-icons/coffee).

[cc-by-nc-sa]: https://creativecommons.org/licenses/by-nc-sa/4.0/
[cc-by-nc-sa-image]: https://licensebuttons.net/l/by-nc-sa/4.0/88x31.png
[cc-by-nc-sa-shield]: https://img.shields.io/badge/License-CC%20BY--NC--SA%204.0-lightgrey.svg
