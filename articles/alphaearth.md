# Finding water in satellite embeddings

## Overview

[AlphaEarth Foundations](https://source.coop/tge-labs/aef) provides
annual satellite embeddings. Each 10m pixel is described by a
64-dimensional vector (bands `A00` to `A63`). Pixels that look alike on
the ground have similar vectors.

In this article, we pick one water pixel in a small region of Brasília
in Brazil and use `turbovec` to find the pixels most similar to it.

We use [`sits`](https://e-sensing.github.io/sitsbook/) to get the data
and [`terra`](https://rspatial.github.io/terra/) to handle the rasters:

``` r

library(sits)
library(terra)
library(turbovec)
```

## 1. Get the embeddings

The region covers part of Lago Paranoá, the lake of Brasília. The
`sits_cube()` finds the AlphaEarth tile for 2021, and `sits_cube_copy()`
downloads only the pixels inside the region:

``` r

roi <- c(
  lon_min = -47.87,
  lat_min = -15.84,
  lon_max = -47.83,
  lat_max = -15.80
)

cube <- sits_cube(
  source     = "GOOGLE",
  collection = "ALPHAEARTH",
  roi        = roi,
  start_date = "2021-01-01",
  end_date   = "2021-12-31"
)

output_dir <- file.path(tempdir(), "alphaearth")
dir.create(output_dir)

cube <- sits_cube_copy(cube, roi = roi, output_dir = output_dir)
```

## 2. Turn pixels into vectors

We read the 64 bands as one raster. The function `values()` returns a
matrix with one row per pixel and one column per band:

``` r

embeddings <- terra::rast(cube$file_info[[1]]$path)

# get values
x <- terra::values(embeddings)

# see dimensions
dim(x)
```

A few pixels have no data, so we drop them and keep the cell number of
each remaining row:

``` r

# select only valid pixels
cells <- which(complete.cases(x))

# filter data
x <- x[cells, ]
```

The values are stored as 8-bit integers. We de-quantize them and scale
every row to unit length, so the search scores are cosine similarities:

``` r

x <- (x / 127.5)^2 * sign(x)
x <- x / sqrt(rowSums(x^2))
```

## 3. Build the index

``` r

index <- turbovec_index(x, bit_width = 4)
index
```

## 4. Search for water

We take a point in the middle of the lake and find its row in `x`:

``` r

water <- vect(cbind(-47.852, -15.824), crs = "EPSG:4326")
water <- project(water, embeddings)

query <- match(cellFromXY(embeddings, crds(water)), cells)
```

Then we search for the 50,000 pixels most similar to it:

``` r

result <- turbovec_search(index, x[query, ], k = 50000)
```

## 5. Map the result

There is one query, so the matches are in the first row of the result.
We write their scores back into a raster with the same grid as the
embeddings. Pixels that were not returned stay empty:

``` r

similarity <- rast(embeddings, nlyrs = 1)
similarity[cells[result$indices[1, ]]] <- result$scores[1, ]

plot(similarity, main = "Similarity to the water pixel")
points(water, col = "red", pch = 19)
```

![](figures/water-search.png)

The pixels returned follow the shape of the lake, and the search also
finds a second water body on the right edge. The empty square in the
middle of the lake is a block of pixels with no data.
