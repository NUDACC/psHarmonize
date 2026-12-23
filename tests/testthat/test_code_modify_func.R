library(psHarmonize)


# Creating some test data --------

test_func <- data.frame(test_num = 1:10)


expected_data <- test_func[['test_num']] ** 2


test_that('Testing modify function (numeric variables)', {

  expect_equal(code_modify_func(data = test_func, instruction = 'x**2', old_var = 'test_num'), expected_data)

})




set.seed(123)
test_func <- data.frame(test_num = rnorm(n = 300))


expected_data <- (test_func[['test_num']] * 8) + 5


test_that('Testing modify function (numeric variables)', {

  expect_equal(code_modify_func(data = test_func, instruction = '(x * 8) + 5', old_var = 'test_num'), expected_data)

})


test_that('Testing multi-variable modify function preserves function names with x', {

  expected_pmax <- pmax(cohort_a[['height_1']], cohort_a[['height_2']])
  expect_equal(
    code_modify_func_multi(
      data = cohort_a,
      instruction = 'pmax(x1, x2)',
      old_var = 'height_1; height_2',
      user_args = c('height_1', 'height_2'),
      sourcedataset = 'cohort_a',
      subdomain = 'max_height',
      visit = 1,
      cohort = 'Cohort A'
    ),
    expected_pmax
  )

  expect_equal(
    code_modify_func_multi(
      data = cohort_a,
      instruction = 'pmax(X1, X2)',
      old_var = 'height_1; height_2',
      user_args = c('height_1', 'height_2'),
      sourcedataset = 'cohort_a',
      subdomain = 'max_height',
      visit = 1,
      cohort = 'Cohort A'
    ),
    expected_pmax
  )

  expected_exp <- exp(cohort_a[['height_1']] / 100) + max(cohort_a[['height_2']], na.rm = TRUE)
  expect_equal(
    code_modify_func_multi(
      data = cohort_a,
      instruction = 'exp(x1 / 100) + max(x2, na.rm = TRUE)',
      old_var = 'height_1; height_2',
      user_args = c('height_1', 'height_2'),
      sourcedataset = 'cohort_a',
      subdomain = 'exp_height',
      visit = 1,
      cohort = 'Cohort A'
    ),
    expected_exp
  )

  expected_str <- ifelse(cohort_a[['height_1']] > cohort_a[['height_2']], 'x1', 'x2')
  expect_equal(
    code_modify_func_multi(
      data = cohort_a,
      instruction = 'ifelse(x1 > x2, "x1", "x2")',
      old_var = 'height_1; height_2',
      user_args = c('height_1', 'height_2'),
      sourcedataset = 'cohort_a',
      subdomain = 'label_height',
      visit = 1,
      cohort = 'Cohort A'
    ),
    expected_str
  )

})


test_that('Testing harmonization() with pmax(x1, x2) in harmonization sheet', {

  sheet <- harmonization_sheet_example[1, ]
  sheet$id_var <- 'idvar'
  sheet$item <- 'max_height'
  sheet$source_item <- 'height_1; height_2'
  sheet$source_dataset <- 'cohort_a'
  sheet$subdomain <- 'max_height'
  sheet$code1 <- 'pmax(x1, x2)'
  sheet$code_type <- 'function'
  sheet$coding_notes <- 'max of two heights'
  sheet$possible_range <- ''

  res <- harmonization(
    harmonization_sheet = sheet,
    long_dataset = TRUE,
    wide_dataset = FALSE,
    error_log = TRUE,
    source_variables = FALSE,
    verbose = FALSE
  )

  expect_equal(res$error_log$completed_status, 'Completed')
  expect_equal(res$long_dataset$max_height, pmax(cohort_a$height_1, cohort_a$height_2))

})



