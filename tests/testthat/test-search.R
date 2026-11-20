test_that("each vector is its own nearest neighbour", {
    x <- fixture_vectors(n = 2000, dim = 64)
    result <- turbovec_search(turbovec_index(x), x[1:50, ], k = 5)

    # one row per query and one column per neighbour
    expect_identical(dim(result$scores), c(50L, 5L))
    expect_identical(dim(result$indices), c(50L, 5L))
    expect_type(result$indices, "integer")

    # indices start at 1 and the vector itself is the best match
    expect_identical(result$indices[, 1], 1:50)
})

test_that("scores are sorted from best to worst", {
    x <- fixture_vectors(n = 500, dim = 32)
    result <- turbovec_search(turbovec_index(x), x[1:10, ], k = 8)

    expect_true(all(diff(t(result$scores)) <= 0))
})

test_that("a plain vector is a single query", {
    x <- fixture_vectors(n = 100, dim = 16)
    result <- turbovec_search(turbovec_index(x), x[3, ], k = 2)

    expect_identical(dim(result$indices), c(1L, 2L))
})

test_that("k larger than the index returns every vector", {
    x <- fixture_vectors(n = 4, dim = 8)
    result <- turbovec_search(turbovec_index(x), x[1, ], k = 10)

    expect_identical(sort(as.vector(result$indices)), 1:4)
})
