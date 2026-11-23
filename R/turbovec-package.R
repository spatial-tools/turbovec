#' @title turbovec: fast compressed vector search with TurboQuant
#'
#' @description Stores numeric vectors at 2 to 4 bits per dimension and
#' searches the compressed form with SIMD kernels. [turbovec_index()] builds
#' an index from a matrix of vectors, and [turbovec_search()] finds the
#' nearest vectors of each query.
#'
#' @seealso [turbovec_index()], [turbovec_search()]
"_PACKAGE"
