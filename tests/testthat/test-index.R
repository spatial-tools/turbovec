test_that("an index stores every vector", {
    x <- fixture_vectors(n = 200, dim = 16)
    index <- turbovec_index(x, bit_width = 4)

    expect_s3_class(index, "turbovec_index")
    expect_identical(length(index), 200L)
})

test_that("an index prints its size", {
    index <- turbovec_index(fixture_vectors(n = 1200, dim = 16), bit_width = 2)

    expect_output(print(index), "1,200 vectors, dim 16, 2-bit", fixed = TRUE)
})

test_that("a data frame is indexed as a matrix", {
    x <- fixture_vectors(n = 20, dim = 8)
    index <- turbovec_index(as.data.frame(x))

    expect_identical(length(index), 20L)
})

test_that("a matrix without rows gives an empty index", {
    index <- turbovec_index(matrix(numeric(), nrow = 0, ncol = 8))

    expect_identical(length(index), 0L)
})
