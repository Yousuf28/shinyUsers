# shinyUsers

## Overview

shinyUsers is an R package that provides a Shiny application for visualizing user engagement data for Shiny apps hosted on RStudio Connect. This tool allows administrators and developers to easily track and analyze usage patterns across different applications and publishers.

## Installation


```{r}
# Install from source
# install.packages('devtools')

devtools::install_github("Yousuf28/shinyUsers")


```


## Prerequisites

Before using shinyUsers, ensure you have the following:

1.  Access to an RStudio Connect server
2.  An API key for the RStudio Connect server

## Usage

To use the shinyUsers app, follow these steps:

1.  Load the package:

``` r
library(shinyUsers)
```

2.  Set up the client connection to your RStudio Connect server:

``` r
client <- connectapi::connect(
  server = "https://your-rstudio-connect-server.com/",
  api_key = Sys.getenv("RSCONNECT_API_KEY")
)
```

3.  Run the Shiny app:

``` r
run_shiny_app(client = client)
```

Optionally, you can specify a publisher:

``` r
run_shiny_app(client = client, publisher = "YourPublisherName")
```

4. You can also use the package functions independently:

```{r}
# Get all publishers
publishers <- get_all_publisher_name(client)

# Get apps for a specific publisher
my_apps <- get_your_apps('your_username', client)

# Get usage data for a specific app
usage_data <- get_usage(client, content_guid = "app-guid-here")

```

`

## Features

-   Select publishers and applications from dropdown menus
-   View user engagement data in both tabular and graphical formats
-   Analyze total usage, first visit, and last visit dates for each user
-   Visualize daily usage patterns with nanoplot integration
-   Plot overall usage trends over time


## Contact

For questions or support, please contact [Md Yousuf Ali](Yousuf.pharma@gmail.com)
