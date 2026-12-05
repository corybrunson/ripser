# projective plane (lower-triangular distance matrix, R dist column order)
# https://github.com/Ripser/ripser/blob/master/examples/projective_plane.csv
rp2 <- c(
  1,1,1,1,1,1,1,1,2,2,2,2,
    2,2,2,1,2,1,2,1,2,2,2,
      2,2,2,1,2,1,1,2,2,2,
        2,1,2,2,1,2,2,2,1,
          2,1,1,2,2,2,2,1,
            2,2,2,1,1,2,1,
              2,2,1,1,2,1,
                2,1,2,1,1,
                  1,2,1,1,
                    1,1,2,
                      2,1,
                        1
)
# structure as a `dist` object (unnecessary but useful for direct interaction)
attr(rp2, "Size") <- 13L
class(rp2) <- "dist"

z2 <- ripser_dist(rp2, max_dim = 2L, threshold = 2.5, p = 2L)
z3 <- ripser_dist(rp2, max_dim = 2L, threshold = 2.5, p = 3L)

# direct comparison: results differ by modulus
expect_false(identical(z2, z3))

# no-USE_COEFFICIENTS build: H1 and H2 contain [1,2)
expect_true(all(z2[[2]] - c(1, 2) < 1e-8))
expect_true(all(z2[[3]] - c(1, 2) < 1e-8))

# USE_COEFFICIENTS build, p=3: H1 and H2 are empty
expect_equal(nrow(z3[[2]]), 0L)
expect_equal(nrow(z3[[3]]), 0L)

# default p=2 preserves behavior
expect_identical(ripser_dist(rp2, max_dim = 2L, threshold = 2.5), z2)

# validation (C++ level)
expect_error(ripser_dist(rp2, p = 4L), "prime")
# validation (R-level)
expect_error(ripser_dist(rp2, p = 0), "positive")
expect_error(ripser_dist(rp2, p = -1), "positive")
expect_error(ripser_dist(rp2, p = 1.5), "integer")
expect_error(ripser_dist(rp2, p = NA))
