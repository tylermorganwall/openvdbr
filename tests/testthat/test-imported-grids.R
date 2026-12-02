test_that('imported transforms and nonscalar grids survive file I/O', {
  file = test_path('fixtures', 'upstream.vdb')
  grid = vdb_read(file, 'rotated')
  expect_equal(vdb_sample(grid, c(3, 5, 5)), 7, tolerance = 1e-6)
  expect_equal(vdb_sample(grid, c(2, 0, 0), space = 'index'), 7)
  expect_equal(vdb_info(grid)$origin, c(3, 4, 5))
  vector = vdb_read(file, 'velocity')
  expect_equal(vdb_info(vector)$active_voxels, 1)
  expect_true(is.nan(vdb_info(vector)$background))
  expect_error(vdb_sample(vector, c(0, 0, 0)), 'float or double')
  output = tempfile(fileext = '.vdb')
  on.exit(unlink(output))
  vdb_write(list(grid, vector), output)
  expect_equal(
    vdb_sample(vdb_read(output, 'rotated'), c(3, 5, 5)),
    7,
    tolerance = 1e-6
  )
  expect_equal(
    vdb_info(vdb_read(output, 'velocity'))$value_type,
    vdb_info(vector)$value_type
  )
})

test_that("half-precision VDB files retain their storage precision across a round trip", {
  grid = vdb_read(test_path("fixtures", "upstream.vdb"), "rotated")
  at = c(3, 0, 0)
  # The writer was given 1.0006. Half values near 1 are 2^-10 apart.
  expect_equal(vdb_get(grid, at)$value, 1 + 2^-10, tolerance = 0)
  vdb_set(grid, at, -1.0006)
  output = tempfile(fileext = ".vdb")
  on.exit(unlink(output))
  vdb_write(grid, output)
  expect_equal(
    vdb_get(vdb_read(output, "rotated"), at)$value,
    -(1 + 2^-10),
    tolerance = 0
  )
})
