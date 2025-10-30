library(shiny)
library(DT)      # for data table

shinyServer(function(input, output, session) {

  # Reactive: filtered dataset by cylinder
  filtered_data <- reactive({
    cyl_val <- as.numeric(input$cyl)
    subset(mtcars, cyl == cyl_val)
  })

  # Reactive model and formula (retrained when 'go' is pressed)
  model_reactive <- eventReactive(input$go, {
    df <- filtered_data()
    # Base formula
    if (input$include_interaction) {
      form <- as.formula("mpg ~ hp * cyl + wt")
    } else {
      form <- as.formula("mpg ~ hp + cyl + wt")
    }
    # Fit the model (small dataset so OLS is fine)
    lm(formula = form, data = df)
  }, ignoreNULL = FALSE) # run once at app start

  output$model_formula <- renderText({
    mod <- model_reactive()
    paste("Model formula:", deparse(formula(mod)))
  })

  output$model_summary <- renderPrint({
    mod <- model_reactive()
    summary(mod)
  })

  # Prediction using user input
  prediction_reactive <- eventReactive(input$go, {
    mod <- model_reactive()
    newdata <- data.frame(
      hp = as.numeric(input$hp),
      cyl = as.numeric(input$cyl),
      wt = as.numeric(input$wt)
    )
    # predict with confidence & prediction intervals
    pred_conf <- predict(mod, newdata = newdata, interval = "prediction", level = 0.95)
    list(newdata = newdata, pred = pred_conf)
  }, ignoreNULL = FALSE)

  output$pred_text <- renderPrint({
    pr <- prediction_reactive()
    cat("Prediction for input:\n")
    print(pr$newdata)
    cat("\nPredicted mpg (fit) and 95% prediction interval:\n")
    print(pr$pred)
  })

  output$pred_table <- renderTable({
    pr <- prediction_reactive()
    df_out <- as.data.frame(pr$pred)
    colnames(df_out) <- c("mpg_fit","mpg_lwr_95","mpg_upr_95")
    df_out
  }, digits = 3)

  output$pred_plot <- renderPlot({
    pr <- prediction_reactive()
    mod <- model_reactive()
    # Simple illustration: show fitted relationship of hp vs mpg in filtered data and highlight predicted point
    df <- filtered_data()
    plot(df$hp, df$mpg, pch = 19, xlab = "hp", ylab = "mpg",
         main = paste("hp vs mpg (cyl =", input$cyl, ")"))
    abline(mod, col = "gray40")
    points(pr$newdata$hp, pr$pred[,"fit"], pch = 19, cex = 2)
    arrows(pr$newdata$hp, pr$pred[,"lwr"], pr$newdata$hp, pr$pred[,"upr"], angle = 90, code = 3, length = 0.05)
    legend("topright", legend = c("Data", "Prediction"), pch = c(19,19), pt.cex = c(1,2))
  })

  output$resid_plot <- renderPlot({
    mod <- model_reactive()
    plot(mod$fitted.values, mod$residuals,
         xlab = "Fitted values", ylab = "Residuals",
         main = "Residuals vs Fitted")
    abline(h = 0, lty = 2)
  })

  output$filtered_table <- DT::renderDataTable({
    DT::datatable(filtered_data(), options = list(pageLength = 10))
  })

})
