#' @title Stop with a turbovec error object
#' @name .stop_turbovec
#'
#' @description Raises an error without a call, so users see only the
#' message, and with a class, so callers can catch it by kind. Every class
#' also inherits from `turbovec_error`.
#'
#' @param message Error message.
#' @param class The error kind. `"turbovec_error_argument"` is used for an
#' invalid argument.
#'
#' @return Does not return.
#' @noRd
.stop_turbovec <- function(message, class) {
    # create error structure
    condition <- structure(
        class = c(class, "turbovec_error", "error", "condition"),
        list(message = message, call = NULL)
    )
    # stop with the condition defined
    stop(condition)
}
