# scales each row to unit length, so inner products are cosine similarities
normalise_rows <- function(m) {
    m / sqrt(rowSums(m^2))
}

# random unit vectors, one per row, the same on every run
fixture_vectors <- function(n, dim, seed = 1L) {
    set.seed(seed)

    normalise_rows(matrix(rnorm(n * dim), nrow = n, ncol = dim))
}

