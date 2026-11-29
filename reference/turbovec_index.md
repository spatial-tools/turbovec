# Build a compressed vector index

Compresses a set of vectors with TurboQuant, storing each dimension in
2, 3 or 4 bits, so they can be searched with
[`turbovec_search()`](https://spatial-tools.github.io/turbovec/reference/turbovec_search.md).

## Usage

``` r
turbovec_index(x, bit_width = 4L)
```

## Arguments

- x:

  Numeric matrix with one vector per row. The number of columns must be
  a positive multiple of 8.

- bit_width:

  Bits per dimension: 2, 3 or 4. More bits give more accurate scores and
  a larger index.

## Value

A `turbovec_index` object.
[`length()`](https://rdrr.io/r/base/length.html) gives its number of
vectors.

## Details

Values must be finite. They are stored as single precision (`float`)
numbers before they are compressed.

The index lives in native memory and cannot be saved with
[`saveRDS()`](https://rdrr.io/r/base/readRDS.html) or
[`save()`](https://rdrr.io/r/base/save.html): an index loaded back is
invalid. Build it again from `x` instead.

Invalid arguments raise an error of class `turbovec_error_argument`,
which inherits from `turbovec_error`.

## See also

[`turbovec_search()`](https://spatial-tools.github.io/turbovec/reference/turbovec_search.md)
to find the nearest vectors of a query.

## Examples

``` r
set.seed(1)
x <- matrix(rnorm(100 * 16), nrow = 100, ncol = 16)

index <- turbovec_index(x, bit_width = 4)
index
#> <turbovec_index> 100 vectors, dim 16, 4-bit

length(index)
#> [1] 100
```
