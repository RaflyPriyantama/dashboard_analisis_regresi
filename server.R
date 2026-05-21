library(shiny)
library(bslib)
library(readr)
library(readxl)
library(dplyr)
library(ggplot2)
library(DT)

server <- function(input, output, session) {
  
  data_input <- reactive({
    req(input$file)
    
    ext <- tools::file_ext(input$file$name)
    
    if (ext == "csv") {
      read_csv(input$file$datapath)
    } else if (ext == "xlsx") {
      read_excel(input$file$datapath)
    }
  })
  
  observe({
    data <- data_input()
    
    updateSelectInput(session, "yvar", choices = names(data))
    updateSelectInput(session, "xvar", choices = names(data))
  })
  
  output$data_preview <- renderDT({
    datatable(
      data_input(),
      options = list(
        pageLength = 10,
        scrollX = TRUE
      )
    )
  })
  
  data_model <- reactive({
    req(input$yvar)
    req(input$xvar)
    
    data_input() %>%
      select(all_of(c(input$yvar, input$xvar))) %>%
      na.omit()
  })
  
  model_regresi <- eventReactive(input$run, {
    data <- data_model()
    
    formula_regresi <- as.formula(
      paste(input$yvar, "~", paste(input$xvar, collapse = " + "))
    )
    
    lm(formula_regresi, data = data)
  })
  
  output$jumlah_data <- renderText({
    req(data_input())
    nrow(data_input())
  })
  
  output$jumlah_variabel <- renderText({
    req(data_input())
    ncol(data_input())
  })
  
  output$jenis_regresi <- renderText({
    req(input$xvar)
    
    if (length(input$xvar) == 1) {
      "Sederhana"
    } else {
      "Berganda"
    }
  })
  
  output$nilai_r2 <- renderText({
    req(model_regresi())
    round(summary(model_regresi())$r.squared, 4)
  })
  
  output$hasil_regresi <- renderPrint({
    summary(model_regresi())
  })
  
  output$plot_regresi <- renderPlot({
    
    model <- model_regresi()
    
    df_plot <- data.frame(
      Observed = model$model[, 1],
      Fitted = fitted(model)
    )
    
    ggplot(df_plot, aes(x = Observed, y = Fitted)) +
      
      geom_point(
        color = input$warna_plot,
        size = 2.5,
        alpha = 0.7
      ) +
      
      geom_abline(
        slope = 1,
        intercept = 0,
        color = "black",
        linewidth = 1,
        linetype = "dashed"
      ) +
      
      labs(
        title = "Plot Observed vs Fitted",
        subtitle = "Semakin dekat titik ke garis, semakin baik model regresi",
        x = "Observed",
        y = "Fitted"
      ) +
      
      theme_minimal(base_size = 13) +
      
      theme(
        plot.title = element_text(face = "bold"),
        plot.subtitle = element_text(size = 11)
      )
  })
  
  output$hasil_bootstrap <- renderPrint({
    data <- data_model()
    
    formula_regresi <- as.formula(
      paste(input$yvar, "~", paste(input$xvar, collapse = " + "))
    )
    
    hasil_boot <- replicate(input$nboot, {
      sampel <- data[
        sample(1:nrow(data), replace = TRUE),
      ]
      
      coef(lm(formula_regresi, data = sampel))
    })
    
    rata_rata_bootstrap <- rowMeans(hasil_boot)
    
    print("Rata-rata Koefisien Bootstrap:")
    print(rata_rata_bootstrap)
  })
}