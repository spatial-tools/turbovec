#' @title Build a compressed vector index
#' @name turbovec_index
#'
#' @description Compresses a set of vectors with TurboQuant, storing each
#' dimension in 2, 3 or 4 bits, so they can be searched with
#' [turbovec_search()].
#'
#' @param x Numeric matrix with one vector per row. The number of columns
#'   must be a positive multiple of 8.
#' @param bit_width Bits per dimension: 2, 3 or 4. More bits give more
#'   accurate scores and a larger index.
#'
#' @details
#' Values must be finite. They are stored as single precision (`float`)
#' numbers before they are compressed.
#'
#' The index lives in native memory and cannot be saved with `saveRDS()` or
#' `save()`: an index loaded back is invalid. Build it again from `x`
#' instead.
#'
#' Invalid arguments raise an error of class `turbovec_error_argument`,
#' which inherits from `turbovec_error`.
#'
#' @return A `turbovec_index` object. `length()` gives its number of vectors.
#'
#' @examples
#' set.seed(1)
#' x <- matrix(rnorm(100 * 16), nrow = 100, ncol = 16)
#'
#' index <- turbovec_index(x, bit_width = 4)
#' index
#'
#' length(index)
#'
#' @seealso [turbovec_search()] to find the nearest vectors of a query.
#' @export
turbovec_index <- function(x, bit_width = 4L) {
    # pre-conditions: vectors and bit width must be valid
    x <- .check_vectors(x, "x")
    x <- .check_dim(x)
    bit_width <- .check_bit_width(bit_width)

    # build the index in native memory
    ptr <- turbovec_index_(x, bit_width)

    # return!
    structure(list(ptr = ptr), class = "turbovec_index")
}

#' @export
print.turbovec_index <- function(x, ...) {
    # get index information object
    info <- .index_info(x)
    # show index details
    cat(sprintf(
        "<turbovec_index> %s vectors, dim %d, %d-bit\n",
        format(info$n, big.mark = ","), info$dim, info$bit_width
    ))
    # return!
    invisible(x)
}

#' @export
length.turbovec_index <- function(x) {
    as.integer(.index_info(x)$n)
}

#' @title Describe an index
#' @name .index_info
#'
#' @description Reads the size of an index from native memory.
#'
#' @param index A `turbovec_index`.
#'
#' @return A list with `n` (number of vectors), `dim` and `bit_width`.
#' @noRd
.index_info <- function(index) {
    index <- .check_index(index)
    turbovec_info_(index$ptr)
}
