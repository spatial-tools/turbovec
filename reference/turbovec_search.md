# Find the nearest vectors in an index

Scores every query against the compressed vectors of an index and
returns the `k` best matches of each query.

## Usage

``` r
turbovec_search(index, queries, k = 10L)
```

## Arguments

- index:

  A `turbovec_index` from
  [`turbovec_index()`](https://spatial-tools.github.io/turbovec/reference/turbovec_index.md).

- queries:

  Numeric matrix with one query per row, with as many columns as the
  indexed vectors. A plain vector is read as one query.

- k:

  Number of neighbours to return per query.

## Value

A list with two matrices of one row per query and one column per
neighbour, best match first:

- `scores`:

  Double matrix of inner products.

- `indices`:

  Integer matrix of the row numbers of the matches in the matrix given
  to
  [`turbovec_index()`](https://spatial-tools.github.io/turbovec/reference/turbovec_index.md),
  starting at 1.

## Details

Scores are inner products. For cosine similarity, scale the rows of both
the indexed vectors and the queries to unit length first.

When `k` is larger than the number of indexed vectors, every vector is
returned, so the result has fewer than `k` columns.

Invalid arguments raise an error of class `turbovec_error_argument`,
which inherits from `turbovec_error`.

## See also

[`turbovec_index()`](https://spatial-tools.github.io/turbovec/reference/turbovec_index.md)
to build the index.

## Examples

``` r
set.seed(1)
x <- matrix(rnorm(100 * 16), nrow = 100, ncol = 16)

index <- turbovec_index(x)

# the three nearest vectors of the first two rows
result <- turbovec_search(index, x[1:2, ], k = 3)
result$indices
#>      [,1] [,2] [,3]
#> [1,]    1   34   63
#> [2,]    2   95   75
```
