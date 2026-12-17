alias b := build
alias s := serve

# List all actions
default:
  just --list

# Install the Julia packages from Manifest.toml
instantiate:
  julia --color=yes --project -e 'using Pkg; Pkg.instantiate()'

# Build the static site into build/
build:
  julia --color=yes --project make.jl

# Serve the built site at http://127.0.0.1:8000/ (does not rebuild)
serve:
  julia --color=yes --project make.jl --serve

# Format the Julia code and remove trailing whitespace
format:
  julia --color=yes --project=format -e 'using Pkg; Pkg.instantiate()'
  julia --color=yes --project=format format/format.jl

# Remove the built site
clean:
  rm -rf build
