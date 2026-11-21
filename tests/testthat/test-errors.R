test_that("turbovec_index() rejects invalid vectors", {
    # values must be numbers
    expect_error(turbovec_index(matrix("a", 2, 8)), "numeric matrix")

    # values must be finite
    x <- fixture_vectors(n = 10, dim = 16)
    x[1, 1] <- NA
    expect_error(turbovec_index(x), "NA, NaN or Inf")

    # the dimension must be a multiple of 8
    expect_error(turbovec_index(matrix(1, 10, 12)), "multiple of 8, got 12")
})

test_that("turbovec_index() rejects an invalid bit width", {
    x <- fixture_vectors(n = 10, dim = 16)

    expect_error(turbovec_index(x, bit_width = 7), "2, 3 or 4")
    expect_error(turbovec_index(x, bit_width = c(2, 4)), "2, 3 or 4")
})

test_that("turbovec_search() rejects invalid arguments", {
    index <- turbovec_index(fixture_vectors(n = 10, dim = 16))

    # index
    expect_error(turbovec_search(list(), matrix(1, 1, 16)), "turbovec_index()")

    # queries must match the index dimension
    expect_error(turbovec_search(index, matrix(1, 1, 8)), "has dim 16")

    # k
    expect_error(turbovec_search(index, matrix(1, 1, 16), k = 0), "`k`")
    expect_error(turbovec_search(index, matrix(1, 1, 16), k = 1.5), "`k`")
})

test_that("an index loaded from disk is rejected", {
    index <- turbovec_index(fixture_vectors(n = 10, dim = 16))
    file <- tempfile(fileext = ".rds")

    saveRDS(index, file)
    loaded <- readRDS(file)

    expect_error(length(loaded), "no longer valid")
    expect_error(turbovec_search(loaded, matrix(1, 1, 16)), "no longer valid")
})

test_that("errors are classed and raised without a call", {
    error <- expect_error(
        turbovec_index(matrix(1, 10, 12)),
        class = "turbovec_error_argument"
    )

    expect_s3_class(error, "turbovec_error")
    expect_null(conditionCall(error))
})
