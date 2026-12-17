module JDS

import Pkg
import Makie

using Reexport: @reexport

@reexport begin
    using AlgebraOfGraphics:
        data,
        density,
        draw,
        draw!,
        expectation,
        frequency,
        legend!,
        linear,
        mapping,
        nonnumeric,
        renamer,
        smooth,
        sorter,
        subvisual,
        visual
    using CSV
    using CairoMakie
    using CategoricalArrays
    using ColorSchemes
    using Colors
    using DataFrames:
        ByRow,
        DataFrame,
        DataFrameRow,
        Not,
        antijoin,
        combine,
        crossjoin,
        dropmissing,
        filter,
        groupby,
        innerjoin,
        leftjoin,
        outerjoin,
        rightjoin,
        select!,
        select,
        semijoin,
        subset,
        transform,
        transform!
    using DataFramesMeta:
        DataFramesMeta,
        @select,
        @rselect,
        @transform,
        @rtransform,
        @rtransform!,
        @subset,
        @rsubset,
        @orderby,
        @chain,
        @combine
    using Dates
    using Distributions
    using Downloads
    using FileIO
    using GeometryBasics
    using InteractiveUtils
    using LaTeXStrings
    using LinearAlgebra
    using Random: rand, randn, seed!
    using Statistics
    using TestImages
    using XLSX:
        eachtablerow,
        readxlsx,
        writetable
    using SparseArrays
end # @reexport

include("df.jl")
include("environment.jl")
include("makie.jl")
include("cheatSheet_cairo.jl")
include("cheatSheet_glmakie.jl")
include("front-cover.jl")

# Makie.
export publication_theme, plot_with_legend_and_colorbar
export LaTeX_Strings, demo_themes, new_cycle_theme, scatters_and_lines
export nested_sub_plot!, add_box_inset, add_axis_inset, peaks

# DataFrames.
export grades_2020, grades_2021, all_grades, grades_array, grade_2020
export equals_alice, write_grades_csv, grades_with_commas
export write_grades_xlsx, write_xlsx, salaries, responses, wrong_types
export only_pass, correct_types, fix_age_column, fix_date_column

# Book cover.
export front_cover

end # module
