library(shiny)
library(tidyverse)

# Read the data once, when the app starts (not inside the server).
penguins <- read_csv("data/penguins.csv")

ui <- fluidPage(
  titlePanel("Penguin explorer"),
  sidebarLayout(
    sidebarPanel(
      selectInput(
        "x_axis",
        "Choose an x axis:",
        choices = c("Bill length" = "bill_length_mm", 
                    "bill depth" = "bill_depth_mm",
                    "Flipper length" = "flipper_length_mm",
                    "Body Mass" = "body_mass_g", "year")),
      selectInput(
        "y_axis",
        "Choose a y axis:",
        choices = c("bill depth" = "bill_depth_mm",
                    "Bill length" = "bill_length_mm",
                    "Flipper length" = "flipper_length_mm",
                    "Body Mass" = "body_mass_g", "year")),
      selectInput(
        "colour",
        "Choose a category:",
        choices = c("island","sex")),
      textInput("plot_title", label  = "Title of your graph:"),
      textInput("plot_x", label = "What is the x axis:"),
      textInput("plot_y", label = "What is the y axis:"),
      selectInput("species", 
                  label = "Choose a species", 
                  choices = c("Adelie", "Gentoo", "Chinstrap"))
    ),
    mainPanel(
      plotOutput("plot")
    )
  )
)

server <- function(input, output, session) {
  chosen_penguins <- reactive({
    penguins |>
      filter(species == input$species)
  })
  chosen_x_axis <- reactive({
    case_when(input$x_axis == "bill_length_mm" ~ c(32, 60), 
              input$x_axis == "bill_depth_mm" ~ c(12,22),
              input$x_axis == "flipper_length_mm" ~ c(170, 240),
              input$x_axis == "body_mass_g" ~ c(2500, 6500), 
              TRUE ~ c(2007, 2009))
  })
  chosen_y_axis <- reactive({
    case_when(input$y_axis == "bill_length_mm" ~ c(32, 60), 
              input$y_axis == "bill_depth_mm" ~ c(12,22),
              input$y_axis == "flipper_length_mm" ~ c(170, 240),
              input$y_axis == "body_mass_g" ~ c(2500, 6500), 
              TRUE ~ c(2007, 2009))
  })
  
  output$plot <- renderPlot({
    plot <- ggplot(chosen_penguins(), aes(x = .data[[input$x_axis]], y = .data[[input$y_axis]], colour = .data[[input$colour]])) +
      geom_point() +
      coord_cartesian(xlim = chosen_x_axis(), ylim = chosen_y_axis())+
      labs(
        title = paste(input$plot_title),
        x = input$plot_x,
        y = input$plot_y
      )
    plot
  })
  
}

shinyApp(ui, server)