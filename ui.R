library(shiny)
library(bslib)
library(readr)
library(readxl)
library(dplyr)
library(ggplot2)
library(DT)

ui <- page_sidebar(
  title = "Dashboard Regresi Linear",
  theme = bs_theme(
    version = 5,
    bootswatch = "flatly",
    primary = "#2563EB",
    base_font = font_google("Inter")
  ),
  
  sidebar = sidebar(
    width = 320,
    
    h4("Input Data"),
    
    fileInput(
      "file",
      "Upload File Data",
      accept = c(".csv", ".xlsx")
    ),
    
    selectInput(
      "yvar",
      "Pilih Variabel Y",
      choices = NULL
    ),
    
    selectInput(
      "xvar",
      "Pilih Variabel X",
      choices = NULL,
      multiple = TRUE
    ),
    
    hr(),
    
    h4("Pengaturan Plot"),
    
    selectInput(
      "warna_plot",
      "Warna Plot",
      choices = c(
        "Blue" = "blue",
        "Red" = "red",
        "Green" = "green",
        "Black" = "black",
        "Orange" = "orange",
        "Purple" = "purple"
      ),
      selected = "blue"
    ),
    
    hr(),
    
    numericInput(
      "nboot",
      "Jumlah Bootstrap",
      value = 100,
      min = 10
    ),
    
    actionButton(
      "run",
      "Jalankan Analisis",
      class = "btn-primary"
    )
  ),
  
  layout_columns(
    col_widths = c(3, 3, 3, 3),
    
    value_box(
      title = "Jumlah Data",
      value = textOutput("jumlah_data"),
      theme = "primary"
    ),
    
    value_box(
      title = "Jumlah Variabel",
      value = textOutput("jumlah_variabel"),
      theme = "info"
    ),
    
    value_box(
      title = "Jenis Regresi",
      value = textOutput("jenis_regresi"),
      theme = "success"
    ),
    
    value_box(
      title = "R-Squared",
      value = textOutput("nilai_r2"),
      theme = "warning"
    )
  ),
  
  navset_card_tab(
    nav_panel(
      "Preview Data",
      DTOutput("data_preview")
    ),
    
    nav_panel(
      "Hasil Regresi",
      verbatimTextOutput("hasil_regresi")
    ),
    
    nav_panel(
      "Plot Observed dan Fitted",
      plotOutput("plot_regresi", height = "450px")
    ),
    
    nav_panel(
      "Bootstrap",
      verbatimTextOutput("hasil_bootstrap")
    )
  )
)