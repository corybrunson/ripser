#' @title Calculate Persistent Homology via a Vietoris-Rips Filtration
#'
#' @description This "externally exported" R function gives the user access to
#'   the "internally exported" C++ function `ripser_cpp_dist()` to compute
#'   persistent homology using a Vietoris-Rips filtration.
#' 
#' @details The C++ source is compiled twice: without \code{USE_COEFFICIENTS}
#'   (yielding computations that use coefficients in \eqn{Z/2Z}) and with
#'   \code{USE_COEFFICIENTS} (\eqn{Z/}\code{p}\eqn{Z}). The R function
#'   dispatches at run time to the appropriate compiled binding based on
#'   \code{p}. The standalone C++ build remains compile-time controlled only.
#'
#' @param dataset "dist" object on which to compute persistent homology
#' @param max_dim maximum dimension
#' @param threshold maximum diameter
#' @param p positive integer modulus (>= 2). \code{p = 2} uses the Z/2Z build;
#'   any other positive integer uses the coefficient build with modulus \code{p}.
#' @returns a list of persistence pairs by dimension
#' @examples
#' 
#' # validate computation on toy data set
#' dist_vec <- c(4, 3, 5, 5, 3, 4)
#' result <- ripserq:::ripser_cpp_dist_2_binding(
#'   dist_vec,
#'   dim = 1,
#'   thresh = 6.0,
#'   ratio = 1.0,
#'   p = 2
#' )
#' result
#' 
#' # validate clustering (only 0-degree homology)
#' ripserq:::ripser_cpp_dist_2_binding(
#'   dist_vec,
#'   dim = 0,
#'   thresh = Inf,
#'   ratio = 1.0,
#'   p = 2
#' )
#' 
#' # validate use of default threshold
#' ripserq:::ripser_cpp_dist_2_binding(
#'   dist_vec,
#'   dim = 1,
#'   thresh = Inf,
#'   ratio = 1.0,
#'   p = 2
#' )
#' 
#' # test edge case
#' ripserq:::ripser_cpp_dist_2_binding(
#'   dist(matrix(c(0,0,0,1), ncol = 2)),
#'   dim = 1, thresh = 1, ratio = 1, p = 2
#' )
#' \dontrun{
#' ripserq:::ripser_cpp_dist_2_binding(
#'   dist(0),
#'   dim = 1, thresh = 1, ratio = 1, p = 2
#' )
#' }
#' 
#' # exposed R function with no explicit parameter settings
#' ripser_dist(dist_vec)
#' 
#' # validate compatibility with 'dist' class and different outputs
#' ripser_dist(
#'   UScitiesD,
#'   max_dim = 1, thresh = 1000
#' )
#' ripser_dist(
#'   UScitiesD,
#'   max_dim = 1, thresh = 930
#' )
#' ripser_dist(
#'   UScitiesD,
#'   max_dim = 1, thresh = 800
#' )
#' 
#' # FIXME: inconsistent results using an alternative data set
#' ripser_dist(
#'   eurodist,
#'   max_dim = 1, thresh = Inf
#' )
#' ripser_dist(
#'   eurodist,
#'   max_dim = 1, thresh = 600
#' )
#' 
#' # coefficient field matters: RP^2 has H1/H2 over Z/2Z but not over Z/3Z
#' rp2 <- c(
#'   1,1,1,1,1,1,1,1,2,2,2,2,
#'     2,2,2,1,2,1,2,1,2,2,2,
#'       2,2,2,1,2,1,1,2,2,2,
#'         2,1,2,2,1,2,2,2,1,
#'           2,1,1,2,2,2,2,1,
#'             2,2,2,1,1,2,1,
#'               2,2,1,1,2,1,
#'                 2,1,2,1,1,
#'                   1,2,1,1,
#'                     1,1,2,
#'                       2,1,
#'                         1
#' )
#' attr(rp2, "Size") <- 13L
#' class(rp2) <- "dist"
#' ripser_dist(rp2, max_dim = 2L, threshold = 2.5, p = 2L)  # H1, H2: [1,2)
#' ripser_dist(rp2, max_dim = 2L, threshold = 2.5, p = 3L)  # H1, H2: empty
#' 
#' @export
ripser_dist <- function(
    dataset,
    max_dim = 1L,
    threshold = Inf,
    p = 2L
) {
  
  if (length(p) != 1L || is.na(p) || !is.numeric(p) || p %% 1 != 0 || p < 2) {
    stop("`p` must be a positive integer >= 2.", call. = FALSE)
  }
  p <- as.integer(p)

  # pre-process parameters
  if (threshold == Inf) threshold <- max(dataset)
  
  # dispatch at run time to the compile-time variant
  if (p == 2L) {
    ans <- ripser_cpp_dist_2_binding(
      dataset,
      dim = max_dim, thresh = threshold, ratio = 1., p = p
    )
  } else {
    ans <- ripser_cpp_dist_p_binding(
      dataset,
      dim = max_dim, thresh = threshold, ratio = 1., p = p
    )
  }
  
  # return result
  ans
}
