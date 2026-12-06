library(shiny)
library(tidyverse)

ui <- fluidPage(
  fluidRow(
    column(
      2,
      numericInput("mu1", label = withMathJax("$$\\mu_1$$"), value = -1, width = "80px")
    ),
    column(
      2,
      numericInput("mu2", label = withMathJax("$$\\mu_2$$"), value = 1, width = "80px")
    ),
    actionButton("button", "Press button to resample")
  ),
  plotOutput("plot"),
  textOutput("means"),
  tableOutput("table")
)

server <- function(input, output, session) {
  samples <- reactiveVal(NULL)
  
  observeEvent(input$button, {samples(tibble(
    x1 = rnorm(10, 0, 1),
    x2 = rnorm(10, 0, 1)
  ))
  })
  
  output$plot <- renderPlot({
    req(samples())
      ggplot(samples(), aes(x = input$mu1 + x1, y = input$mu2 + x2)) +
        geom_point() +
        coord_cartesian(xlim = c(-5, 5), ylim = c(-5, 5))
    },
    res = 96
  )
  
  output$means <- renderText({
    req(samples())
    df <- samples()
    paste(
      "Sample means:",
      round(mean(df$x1 + input$mu1), 2), "and",
      round(mean(df$x2 + input$mu2), 2)
    )
  })
  
  output$table <- renderTable({
    req(samples())
    df <- samples()
    df$x1 <- df$x1 + input$mu1
    df$x2 <- df$x2 + input$mu2
    df
    })
}

shinyApp(ui, server)
