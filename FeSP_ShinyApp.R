# An R-script for running the FeSP model as a Shiny app. 
# Written by Mingkai Ma, 20-09-2024.
# Updates by Lubos Polerecky, 14-Dec-2026

# 1. Adjust couple of run-time settings, including the DATA_FOLDER,
# OUTPUT_FOLDER, and the filename with the model parameters.
# 2. Run the script by entering this command in the console:
# source("FeSP_ShinyApp.R")

# folder with input experimental data (absolute path)
DATA_FOLDER   <- "/Users/Poler001/3_github/FeSP/data/"

# folder for storing the csv output (absolute path)
OUTPUT_FOLDER <- "/Users/Poler001/Desktop/FeSP/"

# External file with model parameters (this can be changed depending on the
# datasets we want to analyze).
fname.par <- "parms/FeSP_parms_pH7373.R"
#fname.par <- "parms/FeSP_parms_pH7383.R"
#fname.par <- "parms/FeSP_parms_pH8373.R"
#fname.par <- "parms/FeSP_parms_pH8383.R"
#fname.par <- "parms/FeSP_parms_buffer.R"

## NO NEED TO MAKE CHANGES BELOW HERE

require(deSolve)
require(shiny)
require(shinyWidgets)
require(here)
require(shinyAce)
require(dplyr)

# define colors and symbols used in the graphs
cols = c('#ee9900', '#00a4da', '#34caea', 
         '#c13d40', '#dc8d8d', '#666666',
         '#f1b69d', '#b5bceb', '#96dab8',
         '#c1865d', '#858cbb', '#56aa88')
pchs = c(2,1,1,16,16)

# load functions from an external file (to keep things tidy)
source("fnc/FeSP_functions.R")

# load model parameters from an external file
source(fname.par)

# generate 5 parameter lists with default values and dataset-specific values
pars1 <- update.pars(default.pars, ind=1, 
                     FeOOH.ini=FeOOH.ini, P.ini=P.ini, Pads.ini=Pads.ini, 
                     x.fast=x.fast)
pars2 <- update.pars(default.pars, ind=2, 
                     FeOOH.ini=FeOOH.ini, P.ini=P.ini, Pads.ini=Pads.ini, 
                     x.fast=x.fast)
pars3 <- update.pars(default.pars, ind=3, 
                     FeOOH.ini=FeOOH.ini, P.ini=P.ini, Pads.ini=Pads.ini, 
                     x.fast=x.fast)
pars4 <- update.pars(default.pars, ind=4, 
                     FeOOH.ini=FeOOH.ini, P.ini=P.ini, Pads.ini=Pads.ini, 
                     x.fast=x.fast)
pars5 <- update.pars(default.pars, ind=5, 
                     FeOOH.ini=FeOOH.ini, P.ini=P.ini, Pads.ini=Pads.ini, 
                     x.fast=x.fast)

# import experimental data from 5 datasets
EXPDATA <- as.list(rep(0, length(data_files)))
for(i in 1:length(data_files)){
  EXPDATA[[i]] <- importdata(data_choice = i, data_folder = DATA_FOLDER)
}

# define the main shiny GUI
ui <- fluidPage(
  
  h4(paste0("FeSP model for dataset ",substring(data_files[1],1,6))),
  
  sidebarLayout(
    sidebarPanel(width = 4,
                 
      tabsetPanel(
        
        tabPanel("Common Parameters",
               fluidRow(
                 column(4,helpText(strong("Experimental")),
                        numericInput(inputId="tau", 
                                     label = "tau=V/Q",
                                     min = 10, max = 60, step = 1, 
                                     value = default.pars$tau),
                        numericInput(inputId="Sin", 
                                     label = "S_in",
                                     min = 0, max = 2, step = 0.01, 
                                     value = default.pars$Sin),
                        numericInput(inputId="PS_interference", 
                                     label = "P/S-interference",
                                     min = -0.003, max = 0.003, step = 0.0001,
                                     value = default.pars$PS_interference)
                        ),
                 column(4,helpText(strong("S removal")),
                        numericInput(inputId="log_kFeOOH", 
                                     label = "log k_FeOOH",
                                     min = -10, max = 2, step = 0.01, 
                                     value = default.pars$log_kFeOOH),
                        numericInput(inputId="log_kSads", 
                                     label = "log k_Sads",
                                     min = -10, max = 1, step = 0.1, 
                                     value = default.pars$log_kSads),
                        numericInput(inputId="log_kSads2kdes", 
                                     label = "log (k_Sads / k_Sdes)",
                                     min = -10, max = 1, step = 0.1, 
                                     value = default.pars$log_kSads2kdes),
                        numericInput(inputId="m", 
                                     label = "m",
                                     min = 0, max = 5, step = 0.01, 
                                     value = default.pars$m),
                        numericInput(inputId="n", 
                                     label = "n",
                                     min = 0, max = 1, step = 0.01, 
                                     value = default.pars$n),
                        numericInput(inputId="y", 
                                     label = "y",
                                     min = 0, max = 2, step = 0.01, 
                                     value = default.pars$y)
                        ),
                 column(4,helpText(strong("P release")),
                        numericInput(inputId="log_kPads", 
                                     label = "log k_Pads",
                                     min = -10, max = 1, step = 0.01, 
                                     value = default.pars$log_kPads),
                        numericInput(inputId="kPads2kdes", 
                                     label = "k_Pads / k_Pdes",
                                     min = 0, max = 1, step = 0.01, 
                                     value = default.pars$kPads2kdes),
                        numericInput(inputId="log_kligex.fast", 
                                     label = "log k_ligex.fast",
                                     min = -10, max = 1, step = 0.01, 
                                     value = default.pars$log_kligex.fast),
                        numericInput(inputId="log_kligex.slow", 
                                     label = "log k_ligex.slow",
                                     min = -10, max = 1, step = 0.01, 
                                     value = default.pars$log_kligex.slow)
                        )
               )
      ),
      
      tabPanel("Data-specific parameters",
               fluidRow(
                 column(3,helpText(strong("FeOOH_ini")),
                        numericInput(inputId="FeOOH.ini.1", label = NULL, 
                                     min = 0, max = 20, step = 0.1, 
                                     value = pars1$FeOOH.ini),
                        numericInput(inputId="FeOOH.ini.2", label = NULL,
                                     min = 0, max = 20, step = 0.1, 
                                     value = pars2$FeOOH.ini),
                        numericInput(inputId="FeOOH.ini.3", label = NULL,
                                     min = 0, max = 20, step = 0.1, 
                                     value = pars3$FeOOH.ini),
                        numericInput(inputId="FeOOH.ini.4", label = NULL,
                                     min = 0, max = 20, step = 0.1, 
                                     value = pars4$FeOOH.ini),
                        numericInput(inputId="FeOOH.ini.5", label = NULL,
                                     min = 0, max = 20, step = 0.1, 
                                     value = pars5$FeOOH.ini)
                 ),
                 column(3,helpText(strong("P_ini")),
                        numericInput(inputId="P.ini.1", label = NULL,
                                     min = 0, max = 0.02, step = 0.001, 
                                     value = pars1$P.ini),
                        numericInput(inputId="P.ini.2", label = NULL,
                                     min = 0, max = 0.02, step = 0.001, 
                                     value = pars2$P.ini),
                        numericInput(inputId="P.ini.3", label = NULL,
                                     min = 0, max = 0.02, step = 0.001, 
                                     value = pars3$P.ini),
                        numericInput(inputId="P.ini.4", label = NULL,
                                     min = 0, max = 0.02, step = 0.001, 
                                     value = pars4$P.ini),
                        numericInput(inputId="P.ini.5", label = NULL,
                                     min = 0, max = 0.02, step = 0.001, 
                                     value = pars5$P.ini)
                 ),
                 column(3,helpText(strong("Pads_ini")),
                        numericInput(inputId="Pads.ini.1", label = NULL,
                                     min = 0, max = 0.2, step = 0.01, 
                                     value = pars1$Pads.ini),
                        numericInput(inputId="Pads.ini.2", label = NULL,
                                     min = 0, max = 0.2, step = 0.01, 
                                     value = pars2$Pads.ini),
                        numericInput(inputId="Pads.ini.3", label = NULL,
                                     min = 0, max = 0.2, step = 0.01, 
                                     value = pars3$Pads.ini),
                        numericInput(inputId="Pads.ini.4", label = NULL,
                                     min = 0, max = 0.2, step = 0.01, 
                                     value = pars4$Pads.ini),
                        numericInput(inputId="Pads.ini.5", label = NULL,
                                     min = 0, max = 0.2, step = 0.01, 
                                     value = pars5$Pads.ini)
                 ),
                 column(3,helpText(strong("x (fast/total)")),
                        numericInput(inputId="x.fast.1", label = NULL,
                                     min = 0, max = 1, step = 0.01, 
                                     value = pars1$x.fast),
                        numericInput(inputId="x.fast.2", label = NULL,
                                     min = 0, max = 1, step = 0.01, 
                                     value = pars2$x.fast),
                        numericInput(inputId="x.fast.3", label = NULL,
                                     min = 0, max = 1, step = 0.01, 
                                     value = pars3$x.fast),
                        numericInput(inputId="x.fast.4", label = NULL,
                                     min = 0, max = 1, step = 0.01, 
                                     value = pars4$x.fast),
                        numericInput(inputId="x.fast.5", label = NULL,
                                     min = 0, max = 1, step = 0.01, 
                                     value = pars5$x.fast)
                 )
               )
      ),
      
      tabPanel("Display",
               fluidRow(
                 column(4,
                        prettyCheckboxGroup(inputId="disp_datasets",
                                            choices = data_files,
                                            label = strong("Datasets"),
                                            selected = data_files[c(1,4)])
                 ),
                 column(4,
                        prettyCheckboxGroup(inputId="disp_variables",  
                                            choices = c("FeOOH", "S", 
                                                        "Sads", "P",
                                                        "Pads.fast", 
                                                        "Pads.slow"),
                                            label = strong("State variables"),
                                            selected = c("S", "P"))
                 ),
                 column(4,
                        prettyCheckboxGroup(inputId="disp_rates",  
                                            choices = c("R.FeOOH",
                                                        "R.Sads",
                                                        "R.Sdes",
                                                        "R.Pstoi",
                                                        "R.Pads",
                                                        "R.Pdes.fast",
                                                        "R.Pdes.slow",
                                                        "R.ligex.fast",
                                                        "R.ligex.slow"),
                                            label = strong("Rates"),
                                            selected = NULL)
                 )
               )
      ),
      
      tabPanel("Units",
               tags$table(
                 class = "table table-condensed",
                 tags$thead(
                   tags$tr(
                     tags$th("Quantity"),
                     tags$th("Unit")
                   )
                 ),
                 tags$tbody(
                   tags$tr(tags$td("tau"), 
                           tags$td("min")),
                   tags$tr(tags$td("n, m, y, x"), 
                           tags$td("Dimensionless")),
                   tags$tr(tags$td("state variables: FeOOH, S, Sads, P, Pads.fast, Pads.slow"), 
                           tags$td("mM")),
                   tags$tr(tags$td("S_in, FeOOH_ini, P_ini, Pads_ini"), 
                           tags$td("mM")),
                   tags$tr(tags$td("rates: R.FeOOH, R.Sads, ..., 
R.ligex.slow"), 
                           tags$td("mM min\u207B\u00B9")),
                   tags$tr(tags$td("rate coefficients: k_FeOOH, k_Sads, k_Pads, k_ligex.fast, k_ligex.slow"),
                           tags$td("mM\u207B\u00B9 min\u207B\u00B9")),
                   tags$tr(tags$td("rate coefficient ratios: k_Sads / k_Sdes, k_Pads / k_Pdes"), 
                           tags$td("mM\u207B\u00B9")),
                   tags$tr(tags$td("P/S-interference"), 
                           tags$td("molP / molS"))
                 )
               ),
               tags$thead(
                 tags$tr(
                   tags$th("Footnotes:")
                 )
               ),
               p("1. for the log-transformed constants, the units belong to the underlying constants, not to their logarithms."),
               p("2. log refers to log10")
      )
      
      
    ) # end of tabsetPanel, now next element in the sidebarPanel
    
    # br()
    
    ), # end of sidebarPanel, now next element in sidebarLayout
    
    mainPanel(width = 8,
      tabsetPanel(
        tabPanel("Plot",
                 plotOutput("PlotFeSP", width = "900px", height = "700px"),
                 actionBttn(inputId = "save_file",
                            label = "Save current",no_outline = T)),
        tabPanel("Model Expressions",
                 column(12,
                        aceEditor("code",height = "700px",
                                  value = FeSPmodel_string),
                        prettyCheckbox(inputId = "eval", 
                                       label = "Evaluate",value = F)
                        )
        ))
    )
    
  ) # end of sidebarLayout
) # end of fluidPage

## ---------------------------------------------------------------------------

server <- function(input, output) {
  
  getpars <- reactive( {
    pars                 <- default.pars
    
    # update common parameters
    pars$tau             <- input$tau
    pars$n               <- input$n
    pars$m               <- input$m
    pars$y               <- input$y
    pars$log_kSads2kdes  <- input$log_kSads2kdes
    pars$log_kSads       <- input$log_kSads
    pars$log_kFeOOH      <- input$log_kFeOOH
    pars$Sin             <- input$Sin
    pars$kPads2kdes      <- input$kPads2kdes
    pars$log_kPads       <- input$log_kPads
    pars$log_kligex.fast <- input$log_kligex.fast
    pars$log_kligex.slow <- input$log_kligex.slow
    pars$PS_interference <- input$PS_interference
    
    # update data-specific parameters
    pars1 <- pars2 <- pars3 <- pars4 <- pars5 <- pars
    
    pars1$FeOOH.ini     <- input$FeOOH.ini.1
    pars2$FeOOH.ini     <- input$FeOOH.ini.2
    pars3$FeOOH.ini     <- input$FeOOH.ini.3
    pars4$FeOOH.ini     <- input$FeOOH.ini.4
    pars5$FeOOH.ini     <- input$FeOOH.ini.5
    
    pars1$P.ini      <- input$P.ini.1
    pars2$P.ini      <- input$P.ini.2
    pars3$P.ini      <- input$P.ini.3
    pars4$P.ini      <- input$P.ini.4
    pars5$P.ini      <- input$P.ini.5
    
    pars1$Pads.ini   <- input$Pads.ini.1
    pars2$Pads.ini   <- input$Pads.ini.2
    pars3$Pads.ini   <- input$Pads.ini.3
    pars4$Pads.ini   <- input$Pads.ini.4
    pars5$Pads.ini   <- input$Pads.ini.5
    
    pars1$x.fast     <- input$x.fast.1
    pars2$x.fast     <- input$x.fast.2
    pars3$x.fast     <- input$x.fast.3
    pars4$x.fast     <- input$x.fast.4
    pars5$x.fast     <- input$x.fast.5
    
    return(list(pars1=pars1, pars2=pars2, pars3=pars3, 
                pars4=pars4, pars5=pars5))
  })
  
  shinyEnv <- environment() 
  codeInput <- reactive({ input$code })
  output$PlotFeSP <- renderPlot({     # will be visible in the main panel
    
    # update parameters using the above reactive function
    pars <- getpars()

    # these two options help to avoid negative Sads (LP)
    rtol = 1e-12; atol = 1e-12
    
    # calculate model solutions for all 5 parameter sets
    out1 <- ode(y = get.state.ini(pars$pars1), rtol = rtol, atol = atol,
                parms = pars$pars1, func  = FeSPmodel, times = outtimes)
    out2 <- ode(y = get.state.ini(pars$pars2), rtol = rtol, atol = atol,
                parms = pars$pars2, func  = FeSPmodel, times = outtimes)
    out3 <- ode(y = get.state.ini(pars$pars3), rtol = rtol, atol = atol,
                parms = pars$pars3, func  = FeSPmodel, times = outtimes)
    out4 <- ode(y = get.state.ini(pars$pars4), rtol = rtol, atol = atol,
                parms = pars$pars4, func  = FeSPmodel, times = outtimes)
    out5 <- ode(y = get.state.ini(pars$pars5), rtol = rtol, atol = atol,
                parms = pars$pars5, func  = FeSPmodel, times = outtimes)
    
    if (input$eval == T){
      FeSPmodel_eval <- eval(parse(text=codeInput()), envir=shinyEnv)
      out1 <- ode(y = get.state.ini(pars$pars1), rtol = rtol, atol = atol,
                  parms = pars$pars1, func  = FeSPmodel_eval, times = outtimes)
      out2 <- ode(y = get.state.ini(pars$pars2), rtol = rtol, atol = atol,
                  parms = pars$pars2, func  = FeSPmodel_eval, times = outtimes)
      out3 <- ode(y = get.state.ini(pars$pars3), rtol = rtol, atol = atol,
                  parms = pars$pars3, func  = FeSPmodel_eval, times = outtimes)
      out4 <- ode(y = get.state.ini(pars$pars4), rtol = rtol, atol = atol,
                  parms = pars$pars4, func  = FeSPmodel_eval, times = outtimes)
      out5 <- ode(y = get.state.ini(pars$pars5), rtol = rtol, atol = atol,
                  parms = pars$pars5, func  = FeSPmodel_eval, times = outtimes)
    }
    
    # "massage" the data by adding a S-dependent offset to the P-data
    # (due to analytical interference)
    PS_interference <- pars$pars1$PS_interference
    # out1[,"P"] <- out1[,"P"] + out1[,"S"]*PS_interference
    # out2[,"P"] <- out2[,"P"] + out2[,"S"]*PS_interference
    # out3[,"P"] <- out3[,"P"] + out3[,"S"]*PS_interference
    out4[,"P"] <- out4[,"P"] + out4[,"S"]*PS_interference
    out5[,"P"] <- out5[,"P"] + out5[,"S"]*PS_interference
    
    # figure out which variables/rates to display
    w <- c(input$disp_variables, input$disp_rates)

    # figure out which data to display (experimental and model)
    ind <- match(input$disp_datasets, data_files)
    OBS <- NULL
    if (length(ind)>0) # for some reason, the ifelse() does not work, 
                       # so I do it this way
      OBS <- EXPDATA[ind]
    
    # generate command to display the data
    PLOT_OUT     <- c("out1", "out2", "out3", "out4", "out5")
    PLOT_OPTIONS <- c("which=w, mfrow = get.mfrow(w)",
                      "xlab = 'time (min)'",
                      "obs = OBS", # include experimental data
                      "obspar = list(col=cols[ind], pch=pchs[ind])",
                      "lwd = 3, las = 1, lty = 1, col=cols[ind]",
                      "cex.main = 2, cex.axis = 1.25, cex.lab = 2)")

    # # this is the command to be evaluated:
    CMD <- paste(paste("plot(", toString(PLOT_OUT[c(ind)]), sep=""),
                 toString(PLOT_OPTIONS), sep=",")
    # print(CMD)
    
    # evaluate the command (if there is anything to be plotted)
    if (length(ind)>0){
      e_CMD <- parse(text=CMD)
      plot <- eval(e_CMD) 
    }
    
    #save file
    if (input$save_file){
      
      # create empty lists to store the data frames
      results_list <- list()
      parms_list <- list()
      
      # loop through the "out" and "pars" variables to create the data frames
      for (i in 1:5) {
        results_list[[paste0("out", i)]] <- 
          add_simulation_column(as.data.frame(get(paste0("out", i))), 
                                paste0("out", i))
      }
      
      parms_list[[paste0("parm")]] <- 
        add_simulation_column(as.data.frame(pars), paste0("parm"))
      
      # combine the data frames using dplyr::bind_rows()
      results_df <- dplyr::bind_rows(results_list)
      parms_df <- dplyr::bind_rows(parms_list)
      
      # save the data frames to files
      savedata(results_df, uniquetext="results", out_dir = OUTPUT_FOLDER)
      savedata(parms_df, uniquetext="parameters", out_dir = OUTPUT_FOLDER)
      
    }
    
  })  # end ouput$PlotFeSP

} # end of the definition of the server function

shinyApp(ui=ui, server=server)
#runGadget(ui, server, viewer = browserViewer(browser = getOption("browser")))
