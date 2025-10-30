library(shiny)

shinyUI(
  fluidPage(
    titlePanel("Car MPG Predictor & Explorer (mtcars)"),

    sidebarLayout(
      sidebarPanel(
        h4("Inputs"),
        radioButtons("cyl", "Cylinders:",
                     choices = c("4" = 4, "6" = 6, "8" = 8),
                     selected = 4),
        sliderInput("hp", "Horsepower (hp):",
                    min = 50, max = 335, value = 110, step = 1),
        sliderInput("wt", "Weight (1000 lbs):",
                    min = 1.5, max = 5.5, value = 3.0, step = 0.01),
        checkboxInput("include_interaction", "Include cyl:hp interaction in model", value = FALSE),
        actionButton("go", "Re-train / Predict"),
        br(), br(),
        helpText("Tip: change inputs and press 'Re-train / Predict' to update the model & prediction.")
      ),

      mainPanel(
        tabsetPanel(
          tabPanel("Prediction",
                   br(),
                   h3("Predicted MPG"),
                   verbatimTextOutput("pred_text"),
                   h4("Prediction (numeric)"),
                   tableOutput("pred_table"),
                   br(),
                   plotOutput("pred_plot", height = "300px")
          ),

          tabPanel("Model & Diagnostics",
                   verbatimTextOutput("model_formula"),
                   verbatimTextOutput("model_summary"),
                   plotOutput("resid_plot", height = "300px")
          ),

          tabPanel("Data Explorer",
                   h4("Filtered mtcars (matching cylinders)"),
                   dataTableOutput("filtered_table")
          ),

          tabPanel("Help / Documentation",
                   h3("How to use this app"),
                   p("This app uses the built-in 'mtcars' dataset to build a small linear model that predicts miles-per-gallon (mpg)."),
                   tags$ol(
                     tags$li("Choose the number of cylinders (4, 6, or 8)."),
                     tags$li("Set the horsepower (hp) and weight (wt, in 1000 lbs)."),
                     tags$li("Optionally enable the cylinder:horsepower interaction term."),
                     tags$li("Click 'Re-train / Predict' — the app will:"),
                     tags$ul(
                       tags$li("Fit a linear model using mtcars (filtered by cylinders)."),
                       tags$li("Display the model formula and summary."),
                       tags$li("Show a point prediction and 95% prediction interval for mpg."),
                       tags$li("Show diagnostic residual plot and the filtered data table.")
                     )
                   ),
                   h4("Novice notes"),
                   p("No installation beyond R, RStudio (optional), and packages 'shiny' and 'DT' is required. If you want to run locally:"),
                   tags$pre('install.packages(c("shiny","DT"))
library(shiny)
runApp("path/to/app/folder")'),
                   p("Deployed app link: paste the shinyapps.io link here after deployment.")
          )
        )
      )
    )
  )
)
