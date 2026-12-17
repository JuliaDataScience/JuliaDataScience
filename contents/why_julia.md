# Why Julia? {#sec:why_julia}

The world of data science is filled with different open source programming languages.

Industry has, mostly, adopted Python and academia R.
**Why bother learning another language?**
To answer this question, we will address two common backgrounds:

1. **Did not program before** -- see @sec:non-programmers.

1. **Did program before** -- see @sec:programmers.

## For Non-Programmers {#sec:non-programmers}

In the first background, we expect the common underlying story to be the following.

Data science has captivated you, making you interested in learning what it is all about and how you can use it to build your career in academia or industry.
Then, you try to find resources to learn this new craft and you stumble into a world of intricate acronyms:
`pandas`, `dplyr`, `data.table`, `numpy`, `matplotlib`, `ggplot2`, `bokeh`, and the list goes on and on.

Out of the blue you hear a name: "Julia".
What is this?
How is it any different from other tools that people tell you to use for data science?

Why should you dedicate your precious time to learning a language that is almost never mentioned in any job listing, lab position, postdoc offer, or academic job description?
The answer is that **Julia is a fresh approach** to both programming and data science.
Everything that you do in Python or in R, you can do in Julia with the advantage of being able to write readable[^readable], fast, and powerful code.
Therefore, the Julia language is gaining traction, and for good reasons.

So, **if you don't have any programming background knowledge, we highly encourage you to take up Julia** as a first programming language and data science framework.

## For Programmers {#sec:programmers}

In the second background, the common underlying story changes a little bit.
You are someone who knows how to program and probably does this for a living.
You are familiar with one or more languages and can easily switch between them.
You've heard about this new flashy thing called "data science" and you want to jump on the bandwagon.
You begin to learn how to do stuff in `numpy`, how to manipulate `DataFrames` in `pandas` and how to plot things in `matplotlib`.
Or maybe you've learned all that in R by using the tidyverse and `tibbles`, `data.frames`, `%>%` (pipes) and `geom_*`...

Then, from someone or somewhere you become aware of this new language called "Julia".
Why bother?
You are already proficient in Python or R and you can do everything that you need.
Well, let us contemplate some plausible scenarios.

**Have you ever in Python or R:**

1. Done something and been unable to achieve the performance that you needed?
Well, **in Julia, Python or R minutes can be translated to seconds**^[and sometimes milliseconds.].
We reserved @sec:julia_wild for displaying successful Julia use cases in both academia and industry.

1. Tried to do something different from `numpy`/`dplyr` conventions and discovered that your code is slow and you'll probably have to learn dark magic^[`numba`, or even `Rcpp` or `cython`?] to make it faster?
**In Julia you can do your custom different stuff without loss of performance**.

1. Had to debug code and somehow you found yourself reading Fortran or C/C++ source code and having no idea what you are trying to accomplish?
**In Julia you only read Julia code, no need to learn another language to make your original language fast**.
This is called the "two-language problem" (see @sec:two_language).
It also covers the use case for when "you had an interesting idea and wanted to contribute to an open source package and gave up because almost everything is not in Python or R but in C/C++ or Fortran"^[have a look at some deep learning libraries on GitHub and you'll be surprised that Python is only 25%-33% of the codebase.].

1. Wanted to use a data structure defined in another package and found that it doesn't work and that you'll probably need to build an interface^[this is mostly a Python ecosystem problem, and while R doesn't suffer heavily from this, it's not blue skies either.].
**Julia allows users to easily share and reuse code from different packages.**
Most Julia user-defined types and functions work right out of the box^[or with little effort necessary.] and some users marveled upon discovering how their packages are being used by other libraries in ways that they could not have imagined.
We have some examples in @sec:multiple_dispatch.

1. Needed better project management, with dependencies and version control tightly controlled, manageable, and replicable?
**Julia has an amazing project management solution and a great package manager**.
We show how to use it in @sec:project_management.

If we got your attention by describing somewhat familiar or plausible situations, you might be interested to learn more about this newcomer called Julia.

Let's proceed then!

## What Does Julia Aim to Accomplish? {#sec:julia_accomplish}

> **_NOTE:_**
> In this section we will explain the details of what makes Julia shine as a programming language.
> If it becomes too technical for you, you can skip and go straight to @sec:dataframes to learn about tabular data with `DataFrames.jl`.

The Julia programming language [@bezanson2017julia] is a relatively new language, first released in 2012, and aims to be **both easy and fast**.
It "runs like C^[sometimes even faster than C.] but reads like Python" [@perkelJuliaComeSyntax2019].
It was made for scientific computing, capable of handling **large amounts of data and computation** while still being fairly **easy to manipulate, create, and prototype code**.

The creators of Julia explained why they created Julia in a [2012 blog post](https://julialang.org/blog/2012/02/why-we-created-julia/).
They said:

> We are greedy: we want more.
> We want a language that’s open source, with a liberal license.
> We want the speed of C with the dynamism of Ruby.
> We want a language that’s homoiconic, with true macros like Lisp, but with obvious, familiar mathematical notation like Matlab.
> We want something as usable for general programming as Python, as easy for statistics as R, as natural for string processing as Perl, as powerful for linear algebra as Matlab, as good at gluing programs together as the shell.
> Something that is dirt simple to learn, yet keeps the most serious hackers happy.
> We want it interactive and we want it compiled.

Most users are attracted to Julia because of the **superior speed**.
After all, Julia is a member of a prestigious and exclusive club.
The [**petaflop club**](https://www.hpcwire.com/off-the-wire/julia-joins-petaflop-club/) is comprised of languages who can exceed speeds of **one petaflop^[a petaflop is one thousand trillion, or one quadrillion, operations per second.] per second at peak performance**.
Currently only C, C++, Fortran, and Julia belong to the [petaflop club](https://www.nextplatform.com/code/2017/11/28/julia-language-delivers-petascale-hpc-performance/1635339).

But, speed is not all that Julia can deliver.
The **ease of use**, **Unicode support**, and a language that makes **code sharing effortless** are some of Julia's features.
We'll address all those features in this section, but we want to focus on the Julia code sharing feature for now.

The Julia ecosystem of packages is something unique.
It allows sharing not only code but also user-created types.
For example, Python's `pandas` uses its own `Datetime` type to handle dates.
The same with R tidyverse's `lubridate` package, which also defines its own `datetime` type to handle dates.
Julia doesn't need any of this, it has all the date stuff already baked into its standard library.
This means that other packages don't have to worry about dates.
They just have to extend Julia's `DateTime` type to new functionalities by defining new functions and do not need to define new types.
Julia's `Dates` module can do amazing stuff, but we are getting ahead of ourselves now.
Let's talk about some other features of Julia.

### Julia Versus Other Programming Languages

In [@fig:language_comparison], a highly opinionated representation is shown that divides the main open source and scientific computing languages into a 2x2 diagram with two axes:
**Slow-Fast** and **Easy-Hard**.
We've omitted closed source languages because there are many benefits to allowing other people to run your code for free as well as being able to inspect the source code in case of issues.

We've put C++ and Fortran in the hard and fast quadrant.
Being static languages that need compilation, type checking, and other professional care and attention, they are really hard to learn and slow to prototype.
The advantage is that they are **really fast** languages.

R and Python go into the easy and slow quadrant.
They are dynamic languages that are not compiled and they execute at runtime.
Because of this, they are really easy to learn and fast to prototype.
Of course, this comes with a disadvantage:
they are **really slow** languages.

Julia is the only language in the easy and fast quadrant.
We don't know of any serious language that would want to be hard and slow, so this quadrant is left empty.

![Scientific Computing Language Comparisons: logos for Fortran, C++, Python, R and Julia.](images/language_comparisons.png){#fig:language_comparison}

**Julia is fast!
Very fast!**
It was designed for speed from the beginning.
In the rest of this section, we go into details about why this is.
If you don't have (much) programming experience yet, feel free to skip to the next section and come back to this later.

Julia accomplishes its speed partially due to multiple dispatch.
Basically, the idea is to generate very efficient LLVM[^LLVM] code.
LLVM code, also known as LLVM instructions, is very low-level, that is, very close to the actual operations that your computer is executing.
So, in essence, Julia converts your handwritten, easy-to-read code into LLVM code, which is very hard for humans to read, but easy for computers to read.
For example, if you define a function taking one argument and pass an integer into the function, then Julia will create a _specialized_ `MethodInstance`.
The next time that you pass an integer to the function, Julia will look up the `MethodInstance` that was created earlier and refer execution to that.
Now, the **great** trick is that you can also do this inside a function that calls a function.
For example, if some data type is passed into function `outer` and `outer` calls function `inner` and the data types passed to `inner` are known inside the specialized `outer` instance, then the generated function `inner` can be hardcoded into function `outer`!
This means that Julia doesn't even have to look up `MethodInstance`s anymore, and the code can run very efficiently.

[^readable]: no C++ or Fortran API calls.
[^LLVM]: LLVM started out as short for **L**ow **L**evel **V**irtual **M**achine, but today it is no longer an acronym, just the name of the project. You can find more at the LLVM website (<https://llvm.org>).

Let's show this in practice.
We can define the two functions, `inner`:

```julia (output=false)
inner(x) = x + 3
```

and `outer`:

```julia (output=false)
outer(x) = inner(2 * x)
```

For example, we can now calculate `outer` for, let's say, 3:

```julia (output=text)
outer(3)
```

If you step through this calculation of `outer`, you'll see that the program needs to do quite a lot of things:

1. calculate `2 * 3`
1. pass the outcome of `2 * 3` to `inner`
1. calculate `3 + the outcome of the previous step`

But, if we ask Julia for the optimized code via `@code_llvm`, we see what instructions the computer actually gets:

```julia (output=text)
using InteractiveUtils # hide
@code_llvm debuginfo=:none outer(3)
```

This is low-level LLVM code showing that the program only does the following:

1. shift the input (3) one bit to the left, which has the same effect as multiplying by 2; and
1. add 3.

and that's it!
Julia has realized that calling `inner` can be removed, so that's not part of the calculation anymore!
Now, imagine that this function is called a thousand or even a million times.
These optimizations will reduce the running time significantly.

The trade-off, here, is that there are cases where earlier assumptions about the hardcoded `MethodInstances` are invalidated.
Then, the `MethodInstance` has to be recreated which takes time.
Also, the trade-off is that it takes time to infer what can be hardcoded and what not.
This is why Julia used to take a long time before it did the first thing:
in the background, it was compiling and optimizing your code.
Since Julia 1.9, packages store their compiled code when they are precompiled, so for most packages this first wait is now short.
In exchange, installing and precompiling a package takes a bit longer, but you only wait for that once.

So, Julia creates optimized LLVM code^[if you would like to learn more about how Julia is designed, you should definitely check out @bezanson2017julia.].
You can find [benchmarks](https://julialang.org/benchmarks/) for Julia and several other languages here.
@fig:benchmarks was taken from [Julia's website benchmarks section^[please note that the Julia results depicted above do not include compile time.]](https://julialang.org/benchmarks/).
As you can see Julia is **indeed** fast.

![Julia versus other programming languages.](images/benchmarks.png){#fig:benchmarks}

We really believe in Julia.
Otherwise, we wouldn't be writing this book.
We think that Julia is the **future of scientific computing and scientific data analysis**.
It enables the user to develop rapid and powerful code with a simple syntax.
Usually, researchers develop code by prototyping using a very easy, but slow, language.
Once the code is assured to run correctly and fulfill its goal, then begins the process of converting the code to a fast, but hard, language.
This is known as the two-language problem, which we discuss next.

### The Two-Language Problem {#sec:two_language}

The two-language problem is a very typical situation in scientific computing where a researcher devises an algorithm or a solution to tackle a desired problem or analysis at hand.
Then, the solution is prototyped in an easy-to-code language (like Python or R).
If the prototype works, the researcher would code in a fast language that would not be easy to prototype (C++ or Fortran).
Thus, we have two languages involved in the process of developing a new solution.
One which is easy to prototype but is not suited for implementation (mostly due to being slow).
And another which is not so easy to code, and consequently not easy to prototype, but suited for implementation because it is fast.
Julia avoids such situations by being the **same language that you prototype (ease of use) and implement the solution (speed)**.

Also, Julia lets you use **Unicode characters as variables or parameters**.
This means no more using `sigma` or `sigma_i`, and instead just use $σ$ or $σᵢ$ as you would in mathematical notation.
When you see code for an algorithm or for a mathematical equation, you see almost the same notation and idioms.
We call this feature **"One-To-One Code and Math Relation"** which is a powerful feature.

We think that the two-language problem and the "One-To-One Code and Math Relation" are best described by one of the creators of Julia, Alan Edelman, in a [TEDx Talk](https://youtu.be/qGW0GT1rCvs) [@tedxtalksProgrammingLanguageHeal2020].

<style>.embed-container { position: relative; padding-bottom: 56.25%; height: 0; overflow: hidden; max-width: 100%; } .embed-container iframe, .embed-container object, .embed-container embed { position: absolute; top: 0; left: 0; width: 100%; height: 100%; }</style><div class='embed-container'><iframe src='https://www.youtube.com/embed/qGW0GT1rCvs' frameborder='0' allowfullscreen></iframe></div>

### Multiple Dispatch {#sec:multiple_dispatch}

Multiple dispatch is a powerful feature that allows us to extend existing functions or to define custom and complex behavior for new types.
Suppose that you want to define two new `struct`s to denote two different animals:

```julia (output=false)
abstract type Animal end
struct Fox <: Animal
    weight::Float64
end
struct Chicken <: Animal
    weight::Float64
end
```

Basically, this says "define a fox which is an animal" and "define a chicken which is an animal".
Next, we might have one fox called Fiona and a chicken called Big Bird:

```julia (output=false)
fiona = Fox(4.2)
big_bird = Chicken(2.9)
```

Next, we want to know how much they weigh together, for which we can write a function:

```julia
combined_weight(A1::Animal, A2::Animal) = A1.weight + A2.weight
```

And we want to know whether they go well together.
One way to implement that is to use conditionals:

```julia
function naive_trouble(A::Animal, B::Animal)
    if A isa Fox && B isa Chicken
        return true
    elseif A isa Chicken && B isa Fox
        return true
    elseif A isa Chicken && B isa Chicken
        return false
    end
end
```

Now, let's see whether leaving Fiona and Big Bird together would give trouble:

```julia (output=text)
naive_trouble(fiona, big_bird)
```

Okay, so this sounds right.
Writing the `naive_trouble` function seems to be easy enough.
However, using multiple dispatch to create a new function `trouble` has its benefits.
Let's create our new function as follows:

```julia
trouble(F::Fox, C::Chicken) = true
trouble(C::Chicken, F::Fox) = true
trouble(C1::Chicken, C2::Chicken) = false
```

After defining these methods, `trouble` gives the same result as `naive_trouble`.
For example:

```julia (output=text)
trouble(fiona, big_bird)
```

And leaving Big Bird alone with another chicken called Dora is also fine:

```julia (output=text)
dora = Chicken(2.2)
trouble(dora, big_bird)
```

So, in this case, the benefit of multiple dispatch is that you can just declare types and Julia will find the correct method for your types.
Even more so, for many cases when multiple dispatch is used inside code, the Julia compiler will actually optimize the function calls away.
For example, we could write:

```julia (eval=false)
function trouble(A::Fox, B::Chicken, C::Chicken)
    return trouble(A, B) || trouble(B, C) || trouble(C, A)
end
```

Depending on the context, Julia can optimize this to:

```julia (eval=false)
function trouble(A::Fox, B::Chicken, C::Chicken)
    return true || false || true
end
```

because the compiler **knows** that `A` is a `Fox` and `B` is a `Chicken`, and so this can be replaced by the contents of the method `trouble(F::Fox, C::Chicken)`.
The same holds for `trouble(C1::Chicken, C2::Chicken)`.
Next, the compiler can optimize this to:

```julia (eval=false)
function trouble(A::Fox, B::Chicken, C::Chicken)
    return true
end
```

Another benefit of multiple dispatch is that when someone else now comes by and wants to compare the existing animals to their animal, a Zebra, then that's possible.
In their package, they can define a Zebra:

```julia (output=false)
struct Zebra <: Animal
    weight::Float64
end
```

and also how the interactions with the existing animals would go:

```julia
trouble(F::Fox, Z::Zebra) = false
trouble(Z::Zebra, F::Fox) = false
trouble(C::Chicken, Z::Zebra) = false
trouble(Z::Zebra, C::Chicken) = false
```

Now, we can see whether Marty (our zebra) is safe with Big Bird:

```julia (output=text)
marty = Zebra(412)
trouble(big_bird, marty)
```

Even better, we can also calculate **the combined weight of zebras and other animals without defining any extra function on our side**:

```julia (output=text)
combined_weight(big_bird, marty)
```

So, in summary, the code that was written with only Fox and Chicken in mind works even for types that it **has never seen before**!
In practice, this means that Julia often makes it easy to reuse code from other projects.

If you are as excited about multiple dispatch as we are, here are two more in-depth examples.
The first is a [fast and elegant implementation of a one-hot vector](https://bayesian.storopoli.com/pages/01_why_Julia/#example_one-hot_vector) by @storopoli2021bayesianjulia.
The second is an interview with [Christopher Rackauckas](https://www.chrisrackauckas.com/) on [Tanmay Bakshi's YouTube channel](https://youtu.be/moyPIhvw4Nk?t=2107) (see from time 35:07 onwards) [@tanmaybakshiBakingKnowledgeMachine2021].
Chris mentions that a user of [`DifferentialEquations.jl`](https://docs.sciml.ai/DiffEqDocs/stable/), a package that he developed and currently maintains, filed an issue saying that their GPU-based quaternion ODE solver didn't work.
Chris was quite surprised by this issue since he would never have expected that someone would combine GPU computations with quaternions and solving ODEs.
He was even more surprised to discover that, apart from a small mistake by the user, it all worked.
Most of the merit is due to multiple dispatch and high user code/type sharing.

To conclude, we think that multiple dispatch is best explained by one of the creators of Julia:
[Stefan Karpinski at JuliaCon 2019](https://youtu.be/kc9HwsxE1OY).

<style>.embed-container { position: relative; padding-bottom: 56.25%; height: 0; overflow: hidden; max-width: 100%; } .embed-container iframe, .embed-container object, .embed-container embed { position: absolute; top: 0; left: 0; width: 100%; height: 100%; }</style><div class='embed-container'><iframe src='https://www.youtube.com/embed/kc9HwsxE1OY' frameborder='0' allowfullscreen></iframe></div>

## Julia in the Wild {#sec:julia_wild}

In @sec:julia_accomplish, we explained why we think Julia is such a unique programming language.
We showed simple examples about the main features of Julia.
If you would like to take a deep dive into how Julia is being used, we have some **interesting use cases**:

1. NASA uses Julia in a supercomputer to analyze the ["Largest Batch of Earth-Sized Planets Ever Found"](https://exoplanets.nasa.gov/news/1669/seven-rocky-trappist-1-planets-may-be-made-of-similar-stuff/) and achieve a whopping **1,000x speedup** to catalog 188 million astronomical objects in 15 minutes.
1. [The Climate Modeling Alliance (CliMA)](https://clima.caltech.edu/) is using mostly Julia to **model climate in the GPU and CPU**.
Launched in 2018 in collaboration with researchers at Caltech, the NASA Jet Propulsion Laboratory, and the Naval Postgraduate School, CliMA is utilizing recent progress in computational science to develop an Earth system model that can predict droughts, heat waves, and rainfall with unprecedented precision and speed.
1. [US Federal Aviation Administration (FAA) is developing an **Airborne Collision Avoidance System (ACAS-X)** using Julia](https://youtu.be/19zm1Fn0S9M).
This is a nice example of the "Two-Language Problem" (see @sec:two_language).
Previous solutions used Matlab to develop the algorithms and C++ for a fast implementation.
Now, FAA is using one language to do all this: Julia.
1. [**175x speedup** for Pfizer's pharmacology models using GPUs in Julia](https://juliahub.com/case-studies/pfizer/).
It was presented as a [poster](https://chrisrackauckas.com/assets/Posters/ACoP11_Poster_Abstracts_2020.pdf) at the 11th American Conference of Pharmacometrics (ACoP11) and [won a quality award](https://web.archive.org/web/20210121164011/https://www.go-acop.org/abstract-awards).
1. [The Attitude and Orbit Control Subsystem (AOCS) of the Brazilian satellite Amazonia-1 is **written 100% in Julia**](https://discourse.julialang.org/t/julia-and-the-satellite-amazonia-1/57541) by Ronan Arraes Jardim Chagas (<https://ronanarraes.com/>).
1. [Brazil's national development bank (BNDES) ditched a paid solution and opted for open-source Julia modeling and gained a **10x speedup**.](https://youtu.be/NY0HcGqHj3g)

If this is not enough, there are more case studies on the [JuliaHub website](https://juliahub.com/case-studies/).
