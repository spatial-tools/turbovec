#' @title Stop with an argument error unless a condition holds
#' @name .check_that
#'
#' @description Raises a `turbovec_error_argument` error when `condition` is
#' not `TRUE`.
#'
#' @param condition A scalar logical expression already evaluated.
#' @param message Error message used when the condition fails.
#'
#' @return `TRUE`, invisible, when the condition is confirmed.
#' @noRd
.check_that <- function(condition, message) {
    if (!isTRUE(condition)) {
        .stop_turbovec(message, "turbovec_error_argument")
    }

    invisible(TRUE)
}

#' @title Check a matrix of vectors
#' @name .check_vectors
#'
#' @description Requires numeric vectors with finite values, one per row. A
#' data frame is converted with `as.matrix()` and a plain vector becomes a
#' matrix with one row.
#'
#' @param x Candidate vectors.
#' @param name Argument name used in the error messages.
#'
#' @return `x` as a double matrix.
#' @noRd
.check_vectors <- function(x, name) {
    # data frames and plain vectors become matrices
    if (is.data.frame(x)) {
        x <- as.matrix(x)
    }
    if (is.null(dim(x))) {
        x <- matrix(x, nrow = 1L)
    }
    # values must be numbers
    .check_that(
        condition = is.numeric(x) && length(dim(x)) == 2L,
        message = sprintf("`%s` must be a numeric matrix", name)
    )
    # values must be finite
    .check_that(
        condition = all(is.finite(x)),
        message = sprintf("`%s` must not contain NA, NaN or Inf", name)
    )
    # the native code reads doubles
    storage.mode(x) <- "double"
    # return!
    x
}

#' @title Check the vector dimension
#' @name .check_dim
#'
#' @description Requires a positive number of columns that is a multiple
#' of 8, as the turbovec quantizer works on blocks of 8 values.
#'
#' @param x Matrix of vectors, already checked by `.check_vectors()`.
#'
#' @return `x`, unchanged.
#' @noRd
.check_dim <- function(x) {
    # check data dimensions
    .check_that(
        condition = ncol(x) > 0L && ncol(x) %% 8L == 0L,
        message = sprintf(
            "`ncol(x)` must be a positive multiple of 8, got %d", ncol(x)
        )
    )
    # return!
    x
}

#' @title Check the bit width
#' @name .check_bit_width
#'
#' @description Requires one of the bit widths turbovec supports.
#'
#' @param bit_width Candidate bits per dimension.
#'
#' @return `bit_width` as a single integer.
#' @noRd
.check_bit_width <- function(bit_width) {
    # check number
    .check_that(
        condition = {
            is.numeric(bit_width) && length(bit_width) == 1L && bit_width %in% 2:4
        },
        message = "`bit_width` must be 2, 3 or 4"
    )
    # return as integer
    as.integer(bit_width)
}

#' @title Check the number of neighbours
#' @name .check_k
#'
#' @description Requires one whole number of at least 1 within R's integer
#' range.
#'
#' @param k Candidate number of neighbours.
#'
#' @return `k` as a single integer.
#' @noRd
.check_k <- function(k) {
    # verify the number of neighbours
    .check_that(
        condition = {
            is.numeric(k) && length(k) == 1L && !is.na(k) &&
                k >= 1 && k <= .Machine$integer.max && k == round(k)
        },
        message = "`k` must be a single whole number >= 1"
    )
    # return as integer
    as.integer(k)
}

#' @title Check a turbovec index
#' @name .check_index
#'
#' @description Requires an index built by [turbovec_index()] in this R
#' session. An index read back with `readRDS()` has lost its native data:
#' its external pointer is null.
#'
#' @param index Candidate index.
#'
#' @return `index`, unchanged.
#' @noRd
.check_index <- function(index) {
    # object must be an index
    .check_that(
        condition = inherits(index, "turbovec_index"),
        message = "`index` must be created by turbovec_index()"
    )
    # native data must be alive
    .check_that(
        condition = !identical(index$ptr, methods::new("externalptr")),
        message = paste0(
            "`index` is no longer valid: an index cannot be saved and ",
            "loaded. Build it again with turbovec_index()"
        )
    )
    # return!
    index
}

#' @title Check that queries match the index dimension
#' @name .check_queries_dim
#'
#' @description Requires queries with as many columns as the index vectors.
#'
#' @param queries Matrix of queries, already checked by `.check_vectors()`.
#' @param dim Dimension of the index vectors.
#'
#' @return `queries`, unchanged.
#' @noRd
.check_queries_dim <- function(queries, dim) {
    .check_that(
        condition = ncol(queries) == dim,
        message = sprintf(
            "`queries` have %d columns but the index has dim %d",
            ncol(queries), dim
        )
    )
    # return!
    queries
}
