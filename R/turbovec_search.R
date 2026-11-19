#' @title Find the nearest vectors in an index
#' @name turbovec_search
#'
#' @description Scores every query against the compressed vectors of an
#' index and returns the `k` best matches of each query.
#'
#' @param index A `turbovec_index` from [turbovec_index()].
#' @param queries Numeric matrix with one query per row, with as many
#'   columns as the indexed vectors. A plain vector is read as one query.
#' @param k Number of neighbours to return per query.
#'
#' @details
#' Scores are inner products. For cosine similarity, scale the rows of both
#' the indexed vectors and the queries to unit length first.
#'
#' When `k` is larger than the number of indexed vectors, every vector is
#' returned, so the result has fewer than `k` columns.
#'
#' Invalid arguments raise an error of class `turbovec_error_argument`,
#' which inherits from `turbovec_error`.
#'
#' @return A list with two matrices of one row per query and one column per
#'   neighbour, best match first:
#'   \describe{
#'     \item{`scores`}{Double matrix of inner products.}
#'     \item{`indices`}{Integer matrix of the row numbers of the matches in
#'       the matrix given to [turbovec_index()], starting at 1.}
#'   }
#'
#' @examples
#' set.seed(1)
#' x <- matrix(rnorm(100 * 16), nrow = 100, ncol = 16)
#'
#' index <- turbovec_index(x)
#'
#' # the three nearest vectors of the first two rows
#' result <- turbovec_search(index, x[1:2, ], k = 3)
#' result$indices
#'
#' @seealso [turbovec_index()] to build the index.
#' @export
turbovec_search <- function(index, queries, k = 10L) {
    # pre-conditions: index, queries and k must be valid
    k <- .check_k(k)
    index <- .check_index(index)
    queries <- .check_vectors(queries, "queries")
    queries <- .check_queries_dim(queries, .index_info(index)$dim)

    # search!
    turbovec_search_(index$ptr, queries, k)
}
