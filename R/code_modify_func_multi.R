#' Code modify function (multiple variables). To be called by the harmonization function.
#'
#' @param data Dataframe to be modified
#' @param instruction Coding instruction from harmonization sheet
#' @param old_var Name of original variable
#' @param user_args Character vector of input variables
#' @param sourcedataset Dataframe created so far
#' @param subdomain Category of variable
#' @param visit Visit number
#' @param cohort Cohort name
#'
#' @return Vector of length equal to `old_var`
#' @importFrom rlang .data
#' @export
#'
#' @examples
#'
#' # Example calculating BMI in cohort a for visit 1
#'
#' code_modify_func_multi(data = cohort_a,
#'                      instruction = '(x1 / 2.205)/((x2 / 39.37)**2)',
#'                      old_var = 'weight_1; height_1',
#'                      user_args = c('weight_1','height_1'),
#'                      sourcedataset = 'cohort_a',
#'                      subdomain = 'clinical',
#'                      visit = 1,
#'                      cohort = 'cohort_a')
#'
code_modify_func_multi <- function(data = temp_dataset,
                                   instruction = code_instruct,
                                   old_var = source_item_long,
                                   user_args = source_item,
                                   sourcedataset = source_dataset,
                                   subdomain = subdomain,
                                   visit = visit,
                                   cohort = cohort)
{
  temp_dataset <- NULL
  code_instruct <- NULL
  source_item_long <- NULL
  source_item <- NULL
  source_dataset <- NULL

  ## Create empty function
  mod_function <- function(...){}


  user_args <- as.list(user_args)


  data_args <- list()

  if(sourcedataset == 'previous_dataset')
  {
    intermediate <- data %>%
      filter(.data$visit == visit & .data$cohort == cohort)


    # Renaming user args if previous dataset

    for(k in 1:length(user_args))
    {
      user_args[[k]] <- paste0('source_', subdomain, k)
    }


  } else {
    intermediate <- get(sourcedataset)
  }

  #intermediate <- get(sourcedataset)

  for(i in 1:length(user_args)){

    data_args[[i]] <- intermediate[[user_args[[i]] ]]

  }


  ## Replace positional placeholders (e.g., x1, x2) with ..# in the parsed AST
  ## so function names (e.g., pmax) and string literals are not modified.
  parsed_instruction <- parse(text = instruction)
  body(mod_function) <- replace_positional_vars(parsed_instruction)

  ## Call function with user args list
  return(do.call(mod_function, data_args))


}

replace_positional_vars <- function(expr)
{
  if (is.symbol(expr))
  {
    name <- as.character(expr)
    if (grepl('^[xX][1-9][0-9]*$', name))
    {
      return(as.symbol(paste0('..', substring(name, 2L))))
    }
    return(expr)
  }

  if (is.call(expr) || is.expression(expr) || is.pairlist(expr))
  {
    op <- if (is.call(expr) && is.symbol(expr[[1L]])) as.character(expr[[1L]]) else ''
    for (i in seq_along(expr))
    {
      if (op %in% c('$', '@') && i == 3L)
      {
        next
      }
      if (op %in% c('::', ':::') && i %in% c(2L, 3L))
      {
        next
      }
      if (!is.null(expr[[i]]) && !identical(expr[[i]], quote(expr = )))
      {
        expr[[i]] <- replace_positional_vars(expr[[i]])
      }
    }
  }

  return(expr)
}
