# Getting started with turbovec

## Overview

`turbovec` searches large sets of numeric vectors, such as embeddings.
It compresses each vector to 2, 3 or 4 bits per dimension with
[TurboQuant](https://crates.io/crates/turbovec) and searches the
compressed form directly.

The package has two functions:

- [`turbovec_index()`](https://spatial-tools.github.io/turbovec/reference/turbovec_index.md)
  compresses a matrix of vectors into an index.
- [`turbovec_search()`](https://spatial-tools.github.io/turbovec/reference/turbovec_search.md)
  finds the nearest vectors of each query.

## 1. Prepare the vectors

The vectors are the rows of a numeric matrix. The number of columns must
be a multiple of 8.

Search scores are inner products. To get cosine similarities, scale
every row to unit length first:

``` r

library(turbovec)

set.seed(1)

x <- matrix(rnorm(10000 * 64), nrow = 10000, ncol = 64)
x <- x / sqrt(rowSums(x^2))
```

## 2. Build an index

[`turbovec_index()`](https://spatial-tools.github.io/turbovec/reference/turbovec_index.md)
compresses the matrix. The `bit_width` argument sets the bits per
dimension: more bits give more accurate scores and a larger index.

``` r

index <- turbovec_index(x, bit_width = 4)
index
#> <turbovec_index> 10,000 vectors, dim 64, 4-bit

length(index)
#> [1] 10000
```

## 3. Search it

[`turbovec_search()`](https://spatial-tools.github.io/turbovec/reference/turbovec_search.md)
takes one query per row and returns the `k` best matches of each one,
best match first:

``` r

result <- turbovec_search(index, x[1:3, ], k = 5)
```

In the result object, the `result$indices` holds the row numbers of the
matches in `x`:

``` r

result$indices
#>      [,1] [,2] [,3] [,4] [,5]
#> [1,]    1 3898  392 1843 9850
#> [2,]    2 2990  793  272 2193
#> [3,]    3 4581 1114 1781  824
```

Also, the `result$scores` holds their scores. Each query finds itself
first, with a score close to 1:

``` r

round(result$scores, 3)
#>       [,1]  [,2]  [,3]  [,4]  [,5]
#> [1,] 0.997 0.432 0.425 0.410 0.402
#> [2,] 0.998 0.429 0.421 0.401 0.385
#> [3,] 0.994 0.457 0.427 0.417 0.399
```

## Next steps

See [Finding water in satellite
embeddings](https://spatial-tools.github.io/turbovec/articles/alphaearth.md)
for a real use case.
