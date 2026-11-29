
<!-- README.md is generated from README.Rmd. Please edit that file -->

# turbovec <img src="man/figures/logo.png" align="right" height="192" alt="turbovec logo" />

<!-- badges: start -->

[![R-CMD-check](https://github.com/spatial-tools/turbovec/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/spatial-tools/turbovec/actions/workflows/R-CMD-check.yaml)
[![pkgdown](https://github.com/spatial-tools/turbovec/actions/workflows/pkgdown.yaml/badge.svg)](https://github.com/spatial-tools/turbovec/actions/workflows/pkgdown.yaml)
[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
<!-- badges: end -->

R package to **search** large sets of numeric vectors, such as
embeddings, by storing them at 2 to 4 bits per dimension with
[TurboQuant](https://crates.io/crates/turbovec). The search runs on the
compressed form with SIMD kernels.

## Installation

`turbovec` is written in Rust, so make sure Cargo and rustc are
installed. Then install the package from source:

``` r
# install.packages("remotes")
remotes::install_local("spatial-tools/turbovec")
```

## Usage

The typical workflow of `turbovec` has two steps.

### 1. Build an index

`turbovec_index()` compresses a matrix with one vector per row. The
number of columns must be a multiple of 8:

``` r
library(turbovec)

set.seed(1)

# generate data and scale rows to unit length, so scores are cosine similarities
x <- matrix(rnorm(10000 * 64), nrow = 10000, ncol = 64)
x <- x / sqrt(rowSums(x^2))

index <- turbovec_index(x, bit_width = 4)
index
#> <turbovec_index> 10,000 vectors, dim 64, 4-bit
```

### 2. Search it

`turbovec_search()` returns the `k` best matches of each query, with
their scores and their row numbers in `x`:

``` r
result <- turbovec_search(index, x[1:3, ], k = 5)

result$indices
#>      [,1] [,2] [,3] [,4] [,5]
#> [1,]    1 3898  392 1843 9850
#> [2,]    2 2990  793  272 2193
#> [3,]    3 4581 1114 1781  824
round(result$scores, 3)
#>       [,1]  [,2]  [,3]  [,4]  [,5]
#> [1,] 0.997 0.439 0.427 0.413 0.403
#> [2,] 0.996 0.422 0.410 0.397 0.380
#> [3,] 0.997 0.455 0.423 0.413 0.392
```

## Functions

| Function            | Purpose                                    |
|---------------------|--------------------------------------------|
| `turbovec_index()`  | Compress a matrix of vectors into an index |
| `turbovec_search()` | Find the nearest vectors of each query     |

## Learn more

Full documentation and articles live on the package website:

- [Getting
  started](https://spatial-tools.github.io/turbovec/articles/turbovec.html)
- [Finding water in satellite
  embeddings](https://spatial-tools.github.io/turbovec/articles/alphaearth.html)

## License

Code is MIT licensed. See [LICENSE](LICENSE).
