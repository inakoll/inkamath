# Changes

What changed for someone using inkamath, release by release. The reasons, and
every defect by its number, are in [`DESIGN.md`](DESIGN.md).

## 2.6.0 — 2026-12-06

### Added

- **Reverse-mode grad through loops**: under a grad by a point of several
  cells or by several names, a definition by cells and a sum of more than
  1000 terms loop as outside one, and the sweep runs each loop again
  counting down, adding each adjoint into an array in the order the
  interpreter sweeps it. The 64x64 wave tank's grad by its 4096 speeds
  compiles in 0.07 s to 6 KB, where it took 38 s to 4.6 MB, and with its
  misfit in one sum of 4096 terms, refused before, in 0.3 s to 38 KB.
  Where the interpreter merges equal nodes, the step may part from it by
  rounding. Under grad by a single value, or a derivative of a derivative,
  a sum past 1000 terms is still refused, saying so.

### Fixed

1 defect, C449: a limit whose base clause is written by its cells keeps its
shape when compiled, where it was refused.

## 2.5.0 — 2026-11-13

### Added

- **Definitions by cells and long sums compiled as loops**: `--compile`
  writes a definition by cells of more than 1000 cells, and a sum or a
  product of more than 1000 terms, counted with the sums written in its
  body, as a loop nest whose body is compiled once, each cell's value as
  written out. A place affine in the loops' indices is written in C, any
  other as a table at file scope; a constant default of more than 1000
  cells is set by one loop. Each array is a local of the step, so one of
  about 362x362 doubles fills MSVC's default 1 MB stack. A 64x64 wave
  tank's step compiles in 0.05 s to 4 KB, where it took 25 s to 1 MB, and
  its misfit in one sum of 4096 terms, refused before, in 0.3 s to 36 KB.
  Under grad nothing loops, and a sum that cannot loop past 1000 terms is
  refused, saying why.

### Fixed

1 defect, C446: grad no longer refuses a definition of another file for
reading a name like grad's own; only a read that finds the global grad's
name shadows is refused.

## 2.4.0 — 2026-11-11

### Added

- **Sequences with parameters by cells, and at an index that is not a
  constant, compiled by a walk**: `--compile` writes such a read, and one
  past 1000 terms or reaching a term by cells, as a function of the header
  that walks the terms from the lowest base clause to the index at each
  call, NaN where the interpreter has no term there: a stencil
  `u(u0, c)_k[i<=8]` at the step's index, `q(x_n)_n`, and `hurwitz`,
  `schurcohn`, `rho` and `abscissa` of a moving matrix. Its terms are the
  interpreter's operations in its order, under `grad` by forward mode; an
  index that is a parameter of the model is read at each step; and a limit
  of a sequence by cells compiles too.
  Compiled `rho` and `abscissa` bisect in doubles, where the interpreter
  bisects exactly, so they may part where eigenvalues repeat.
  `hinf` and `dhinf` of a moving system stay refused (C445).

### Fixed

2 defects, C443 and C444: a call of constants is folded as the interpreter
answers it before its body is compiled, so `rho`, `schurcohn`, `hurwitz`,
`abscissa`, `hinf` and `roots` of constants compile where they were
refused; and a guarded recursion whose argument's size falls below 1 where
the interpreter never takes it, as `abscissa`'s, is NaN there rather than
refused.

## 2.3.0 — 2026-11-10

### Added

- **`grad` through `lim` and a sum without an upper bound, compiled**:
  `--compile` walks each moving argument's part beside it and answers the
  limit's part beside its value, both stopping by the interpreter's rule, by
  one name or several, of a single value or a matrix, each within 0 of the
  interpreter where its values are doubles, save where C401's rule, C353's
  step within two ulps taken for 0, closes a walk a term apart: Newton's root
  under `grad`, its part alternating by an ulp, is 1.1e-16 off at some
  points. A limit whose terms step with the name at a comparison or a floor
  is refused in the interpreter's words, and a second derivative through a
  limit for now.
  Under `--float`, a part whose value settles exactly may never close, NaN
  there (C442).

### Fixed

2 defects, C439 and C440: under `grad`, a limit whose terms call `exp`, or
another of the prelude's functions the header implements, is no longer
refused as a staircase, and a sum without an upper bound whose terms step is
refused as `lim` is, where it answered 0. So sums it answered before are
refused now, as `lim` already refused them: `grad_(t = 1/3) sum_(q=1)
atan2(t, q)/3^q`, atan2 stepping at its cut.

## 2.2.0 — 2026-11-08

### Added

- **`clamp(x, lo, hi)`** in the prelude, `max(lo, min(hi, x))`: exact of
  exact arguments, under `grad` the slope of the clause taken, compiled where
  it is called; lo where lo is above hi.
- **`-I dir`**, where `use` looks for a file after the directory of the file
  naming it, given again for another, in every mode; from Python, `path=`, a
  list of directories, for `load`, `Model`, `check`, `eval`, `describe` and
  `tex`.
- **Slicing by cells, documented**: a part of a stacked vector read at an
  offset, `rates(v[j<=6])[k<=3] = v[k+3]`, by a function's parameter or a
  model's input (`docs/language.md`, sections 3 and 5).

### Changed

- In Python, the first parameter of `load`, `Model` and `check` is `file`,
  positional-only: `load(path="x.ink")` is a `TypeError`, `path=` being the
  directories. So `Model(..., path=...)` and `check(..., path=...)` no
  longer set a model parameter named `path`, and a loaded module's models
  refuse `path=`, keeping the module's own; `m.set(path=...)` or
  `m["path"]` does.
- `--names` takes a file and `-I` directories, and given anything else says
  `--names takes a file and -I directories, nothing else`.

### Fixed

1 defect, C437: a directory named as the file `use` reads is refused,
`cannot read`, on every system, no longer read as an empty file. C438 is
open.

## 2.1.0 — 2026-11-06

### Added

- **A matrix inverse and power under `grad`, compiled**: `--compile`
  differentiates `A^-1` and a whole `A^k`, nested two deep, by several names
  and in reverse mode, each within 0 of the interpreter where its values are
  doubles.

### Fixed

6 defects, from C429 to C434: a matrix power starts from its first factor, not
the identity, and a compiled grad no longer depends on the C++ compiler that
built inkamath, multiplies in an exact 0 the interpreter leaves out, or loses
exactness at a constant point. C435 and C436 are open.

## 2.0.0 — 2026-10-26

### Added

- **A compiler to C**, `--compile file [model] [-o header.h]`: a model's
  sequences become a header over doubles, a struct, an init and a step, with
  `--float` for floats. Without `-o` it lists what would not compile, or says
  that it all compiles. `-D<NAME>_SHARED` builds the header as a shared
  library whose tables describe it: its size in `<name>_size_`, its number of
  members in `<name>_count_`, each one's name, offset and type in
  `<name>_members_`, `<name>_offsets_` and `<name>_types_`, and the step's
  inputs in `<name>_inputs_`. See [`docs/compile.md`](docs/compile.md).
- **An oracle**, `--check file [instance or model] -o check.c`: a C program
  that steps the compiled instance, a model that needs no argument, or the
  file's own sequences, and holds each term to the interpreter's exact one,
  with `--steps n`. `--check transcript.ink` replays a transcript and reports
  each answer that is not the one recorded.
- **Python**, [`tools/inkamath.py`](tools/inkamath.py), installed by
  `pip install -e .` through [`pyproject.toml`](pyproject.toml), standard
  library only. The interpreter: `eval`, exact results as `int` or
  `Fraction`, `describe` (`?name`), `tex` and the prelude as functions.
  Compiled models: `Model`, built as a shared library and cached, stepped
  and read by name, `check`, and `load` or `import` of an `.ink` file as a
  module of its models, functions and values. `--names file` lists what a
  file defines, and what each is.
- **Models and files**: a model's signature is its interface, its instances
  are read after a point (`fast.v_3`), and `use filters` reads `filters.ink`
  into a scope of its own.
- **Exact integers of any size**: `2^63` and `!21` are exact; a result past a
  thousand digits is approximated and says so.
- **Derivatives**, `grad_(x = a) e`, by several names at once, of any order
  with `grad_(x = a)^n`, through definitions by cells, forward or in reverse.
- **Tensors of rank 3**, definitions by cells with inferred sizes, `a[1]` as
  a row, a negative matrix power as the inverse, `A^-1*b` as a solve, `==` and
  `<>` on whole matrices, and the limit of a sequence of matrices.
- **In sequences**: several rates, optional inputs `z_n?`, the forward form
  `x_(t+1) = f(x_t)`, `max_`, `min_` and `argmax_` over an index, a clause for
  a limit that does not converge, and a `lim` tolerance relative to the term.
- **In guards**: `and` and `or`. **At the prompt**: `clear`, and `tex` to
  write a definition as LaTeX.
- **A prelude**: `floor`, `ceil`, `mod`, `exp`, `log`, `tanh`, `sin`, `cos`,
  `atan`, `atan2`, `asin`, `acos`, `acosh`, `abs`, `max`, `min`, `chol`,
  `eig`, `rho`, `abscissa`, `hinf`, `charpoly`, `conv`, `polyval`, `roots` and
  their kin. The elementary functions are accurate to under 3.6 units in the
  last place and compile to the same C.

### Changed

Replayed on 2.0.0, 80 of the 649 answers recorded by 1.0.0's transcripts
differ. Those that a 1.0.0 session may meet:

- A complex number is a double, and prints with its `~`: `i*i` is `~-1`.
  Every approximated value prints its `~`, as `half(~1)` is `~0.5`.
- A name is a sequence or it is not; turning one into the other takes
  `clear`. A parameter and an index cannot share a name.
- A local takes no index nor parameters, and cannot bind a parameter again.
- `a[1]` is the first row of `a`; it was refused. A block in a matrix literal
  must fill its band. Inside a literal, a sign after a space begins a cell:
  `[sum_(k=1)^3 k -1]` is `[6, -1]`.
- A guard that meets NaN is refused rather than taken.
- A recurrence is no longer cut off at 256 references deep.
- `?u` lists a definition's cases before its general clause.
- Many errors now name the remedy, such as `write 'clear pick' first`.

### Fixed

306 defects, from C65 to C428, each in [`DESIGN.md`](DESIGN.md#defects) with
its test. Four are kept as documented limits, and C394 and C416 are open.

## 1.0.0 — 2026-09-27

The 2014 interpreter rebuilt in standard C++20 without Boost: exact rational
arithmetic, failure reported instead of printed, locals, memoised sequences,
series, and the golden transcripts that define its behaviour.
