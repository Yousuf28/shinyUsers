#!/usr/bin/env Rscript

# This code is for creating
# -----------------------------------------------------------------------------
# Date                     Programmer
#----------   --------------------------------------------------------------
# May-20-2025    Md Yousuf Ali (MdYousuf.Ali@fda.hhs.gov)



#' @title get all publisher name
#' @description  get all publisher name
#' @param client mandatory, connection\cr
#' server and api key need to provied. see example
#' @return data.table
#' @examples
#' \dontrun{
#' get_all_publisher_name(client)
#' }
#' @export
#
#' @import tidyr
#' @import dplyr
#' @import data.table
#' @import connectapi
#' @import gt
#' @import plotly
#' @import ggplot2
#' @import shiny

get_all_publisher_name <- function(client){
users <- connectapi::get_users(client)
users <- data.table::as.data.table(users)
pub_name <- users[user_role=='publisher'][,.(username,guid)]
pub_name <- pub_name[!duplicated(pub_name)][,username]
pub_name <- sort(pub_name)
pub_name
}

#' @title get all you app
#' @description  get all your app
#' @param owner mandatory, character \cr
#' username on rsconnect MDYousuf_Ali
#' @param client mandatory, connection\cr
#' server and api key need to provied. see example
#' @return df
#' @examples
#' \dontrun{
#' get_your_apps('MDYousuf_Ali', client)
#' }
#' @export


get_your_apps <- function(owner,client){
content_info <- connectapi::get_content(client) |>
  tidyr::hoist(owner, owner_username = "username") |>
  dplyr::select(guid, name, title, owner_username, dashboard_url)
data.table::setDT(content_info)
my_apps <- content_info[owner_username==owner,]
# if title empty, then fill that with name
my_apps <- my_apps[, title:=dplyr::coalesce(title,name)]
my_apps <- my_apps[,.(title,guid,owner_username)][order(tolower(title))]
my_apps
}




get_usage <- function(client, content_guid){
as_of_date <- lubridate::today()
days_back <- 1000
top_n <- Inf

report_from <- as_of_date - lubridate::ddays(days_back)


content_info <- connectapi::get_content(client, guid = content_guid)

# Determine type from the `app_mode`
type <- content_info$app_mode

### Query appropriate telemetry endpoint for usage data
if (type == "shiny" || type == "python-shiny"){
  usage <- connectapi::get_usage_shiny(client,
                                       content_guid = content_guid,
                                       from = report_from,
                                       to = as_of_date,
                                       limit = Inf) |>
            dplyr::mutate(day = lubridate::floor_date(started, "day"))
} else {
  usage <- connectapi::get_usage_static(client,
                                        content_guid = content_guid,
                                        from = report_from,
                                        to = as_of_date,
                                        limit = Inf) |>
            dplyr::mutate(day = lubridate::floor_date(time, "day"))

}

usage

}



## usage_table <- function(dt, client=client){

## all_users <- connectapi::get_users(client, limit = Inf)
## top_n <- Inf
## usage <- dt
## usage  <- usage |>
##   select(user_guid, day) |>
##   group_by(user_guid) |>
##   mutate(tot_usage = n()) |>
##   mutate(first_visit = min(day)) |>
##   mutate(last_visit = max(day)) |>
##   ungroup() |>
##   group_by(user_guid, day) |>
##   mutate(daily_usage = n()) |>
##   ungroup() |>
##   left_join(all_users, by = c(user_guid = "guid")) |>
##   mutate(username = coalesce(username, "anonymous")) |>
##   select(username, day, tot_usage, first_visit, last_visit, daily_usage) |>
##   distinct() |>
##   arrange(desc(tot_usage)) |>
##   pivot_wider(names_from = day, values_from = daily_usage) |>
##   head(top_n)
## usage |>
##   gt(rowname_col = "username") |>
##     tab_header(
##   title = if(top_n == Inf){
##     paste("Content usage by user")
##     }else{
##     paste("Top", top_n, "content users")})  |>
##   tab_stubhead(label = "username") |>
##   cols_label(tot_usage = "total usage", first_visit ="first visit", last_visit="last visit") |>
##   ## tab_footnote(footnote=glue::glue("First and last usage in the period {report_from} to {as_of_date}"), locations=cells_column_labels(columns=c("first_visit", last_visit)) ) |>
##   cols_nanoplot(
##       columns = -c(tot_usage, first_visit, last_visit),
##       new_col_name = "daily usage",
##       missing_vals = "zero",
##       autoscale = FALSE,
##       options = nanoplot_options(
##         show_data_points = FALSE,
##         data_area_fill_color = "#CFD9C7",
##         data_line_stroke_color = "#546A7B"
##         )
##   )

## }
