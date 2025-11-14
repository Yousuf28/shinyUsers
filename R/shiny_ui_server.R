#!/usr/bin/env Rscript

# This code is for creating
# -----------------------------------------------------------------------------
# Date                     Programmer
#----------   --------------------------------------------------------------
# May-20-2025    Md Yousuf Ali (MdYousuf.Ali@fda.hhs.gov)

#' @title  run shiny app
#' @description  run shiny app
#' @param client mandatory, connection \cr
#' client connection
#' @param publisher optional, character\cr
#' if you already know the name in rsconnect,
#' otherwiese you can select from drop down menu
#' @return shiny app
#' @examples
#' \dontrun{
#' run_shiny_app(client)
#' }
#' @export



run_shiny_app <- function(client, publisher=NULL){

ui <- fluidPage(
  titlePanel("Shiny Users"),
  sidebarLayout(
    sidebarPanel(width = 2,
      selectInput('publisher', 'Select Publisher',
                  choices = NULL, selected = NULL),
      selectInput('app', 'Select App',
                  choices = NULL, selected = NULL),
      shiny::actionButton('get_usage', 'Get Usages')

    ),

    mainPanel(
      shiny::tabsetPanel(
               shiny::tabPanel('Table',

      gt::gt_output('user_name')
      ),
      shiny::tabPanel('Plot',

plotly::plotlyOutput('user_plot')
                      )
             )

      ## shinyjs::useShinyjs(),
      ## shinyjs::runcodeUI(),
      ## plotOutput("distPlot")
      ## plotly::plotlyOutput('user_name')
    )
  )
)

server <- function(input, output, session) {


  shiny::observe({
    if(!is.null(publisher)){
      main_pub <- publisher

    }else{
main_pub <- NULL
    }
    shiny::updateSelectInput(session = session,
                             inputId = 'publisher',
                             choices = get_all_publisher_name(client),
                             selected = main_pub)

  })


  shiny::observeEvent(input$publisher, {


app_choice <- get_your_apps(input$publisher, client)
app_guid <- app_choice$guid
names(app_guid) <- app_choice$title


    shiny::updateSelectInput(session = session,
                             inputId = 'app',
                             choices = app_guid)

  })

  usage_data <- shiny::eventReactive(input$get_usage,{
shiny::req(input$app)
    usage <- get_usage(client, input$app)
    usage


  })



  ## output$user_name <- plotly::renderPlotly({
  output$user_name <- gt::render_gt({

all_users <- connectapi::get_users(client, limit = Inf)
top_n <- Inf
usage <- usage_data()

usage  <- usage |>
  select(user_guid, day) |>
  group_by(user_guid) |>
  mutate(tot_usage = n()) |>
  mutate(first_visit = min(day)) |>
  mutate(last_visit = max(day)) |>
  ungroup() |>
  group_by(user_guid, day) |>
  mutate(daily_usage = n()) |>
  ungroup() |>
  left_join(all_users, by = c(user_guid = "guid")) |>
  mutate(username = coalesce(username, "anonymous")) |>
  select(username, day, tot_usage, first_visit, last_visit, daily_usage) |>
  distinct() |>
  arrange(desc(tot_usage)) |>
  pivot_wider(names_from = day, values_from = daily_usage) |>
  head(top_n)
usage |>
  gt(rowname_col = "username") |>
    tab_header(
  title = if(top_n == Inf){
    paste("Content usage by user")
    }else{
    paste("Top", top_n, "content users")})  |>
  tab_stubhead(label = "username") |>
  cols_label(tot_usage = "total usage", first_visit ="first visit", last_visit="last visit") |>
  ## tab_footnote(footnote=glue::glue("First and last usage in the period {report_from} to {as_of_date}"), locations=cells_column_labels(columns=c("first_visit", last_visit)) ) |>
  cols_nanoplot(
      columns = -c(tot_usage, first_visit, last_visit),
      new_col_name = "daily usage",
      missing_vals = "zero",
      autoscale = FALSE,
      options = nanoplot_options(
        show_data_points = FALSE,
        data_area_fill_color = "#CFD9C7",
        data_line_stroke_color = "#546A7B"
        )
  )


  })

  output$user_plot <- plotly::renderPlotly({

usage <- usage_data()
usage_plot_data <- usage |>
    group_by(day) |>
    summarise(usage = n()) |>
    arrange(desc(usage))

 # generate plot

p <- ggplot(usage_plot_data, aes(day, usage)) +
     geom_segment(aes(x = day, xend = day, y = 0, yend = usage),
                  color = "#546A7B", linewidth = 0.5) +
     ## geom_point(color = "#AE929F", size = 2) +
     geom_point(color = "orange", size = 2) +
     theme_minimal() +
     labs(y = NULL, x = NULL)

ggplotly(p) %>%
  config(displayModeBar = FALSE)

  })
  ## }, width=2500, height=1000)

  ## shinyjs::runcodeServer()
}
shinyApp(ui = ui, server = server)

}
