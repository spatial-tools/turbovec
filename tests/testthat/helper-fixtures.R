# scales each row to unit length, so inner products are cosine similarities
normalise_rows <- function(m) {
    m / sqrt(rowSums(m^2))
}

# random unit vectors, one per row, the same on every run
fixture_vectors <- function(n, dim, seed = 1L) {
    set.seed(seed)

    normalise_rows(matrix(rnorm(n * dim), nrow = n, ncol = dim))
}

# exact top-k row numbers of each query, computed without compression
brute_force_top_k <- function(x, queries, k) {
    scores <- queries %*% t(x)

    t(apply(scores, 1L, function(s) order(s, decreasing = TRUE)[seq_len(k)]))
}
