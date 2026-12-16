# An R-script for running the FeSP model from a command-line. 
# Written by L. Polerecky, 17-04-2022, updates in Dec-2026

# 1. Adjust couple of run-time settings, including the DATA_FOLDER, filename
# with the model parameters, reactors, and figures that you want to output.
# 2. Run the script by entering this command in the console:
# source("FeSP_Rscript.R")

# Folder with input experimental data (absolute path).
DATA_FOLDER   <- "/Users/Poler001/3_github/FeSP/data/"

# Load functions from an external file (to keep things tidy).
source("fnc/FeSP_functions.R")

# External file with model parameters (this can be changed depending on the
# datasets we want to analyze).
fname.par <- "parms/FeSP_parms_pH7373.R"
#fname.par <- "parms/FeSP_parms_pH7383.R"
#fname.par <- "parms/FeSP_parms_pH8373.R"
#fname.par <- "parms/FeSP_parms_pH8383.R"

# Settings or flags for plotting results
reactor <- c(1,2,3,4,5)

# Specify which results you want to display.
# Separated based on figures in the manuscript.
plot_Fig2   <- TRUE
plot_Fig4   <- FALSE
plot_Fig5   <- FALSE
plot_FigS8  <- FALSE
plot_FigS9  <- FALSE
plot_FigS10 <- FALSE
plot_FigS11 <- FALSE

### NO NEED TO MAKE CHANGES BELOW HERE

require(deSolve)
library(readr)

# load model parameters from an external file
source(fname.par)

# define colors and symbols
cols = c('#ee9900', '#00a4da', '#34caea', 
         '#c13d40', '#dc8d8d', '#666666',
         '#f1b69d', '#b5bceb', '#96dab8',
         '#c1865d', '#858cbb', '#56aa88')
pchs = c(2,1,1,16,16)

# extract dataset ID
dataset <- parse_number(fname.par)

# allocate space for expdata and model output
EXPDATA <- vector("list", length(reactor))
parms   <- vector("list", length(reactor))
out     <- vector("list", length(reactor))

# calculate results for all reactors for a given experiment
for (i in reactor){
  
  # import experimental data
  EXPDATA[[i]] <- importdata(data_choice = i, data_folder=DATA_FOLDER)
  
  # update parameters for the given reactor
  pars <- update.pars(default.pars, ind=i, 
                      FeOOH.ini=FeOOH.ini, P.ini=P.ini, Pads.ini=Pads.ini,
                      x.fast=x.fast, PS_interference=PS_interference)

  # CALCULATE MODEL PREDICTIONS (key step in this script)
  out[[i]] <- ode(y = get.state.ini(pars), parms = pars, 
                  func = FeSPmodel, times = outtimes,
                  rtol = 1e-12, atol = 1e-12)
  
  # apply P/S interference (only for reactors 4 and 5)
  if(i %in% c(4,5))
    out[[i]] <- add_PS_interference(o=out[[i]], parms=pars)
  
  # remember parameters
  parms[[i]] <- pars
  
}

## display model predictions in different ways

# Figure 2, all reactors
if (plot_Fig2){
  
  par(mfrow = c(1,2))
  
  # sulfide
  plot(out[[1]], out[[2]], out[[3]], out[[4]], out[[5]], 
       which = c("S"), main = NA,
       ylab = c("Sulfide (mM)"), xlab = "Time (min)",
       col = cols[reactor],
       lty=1, lwd=2, mfrow=NULL,
       obs = EXPDATA,
       obspar = list(col=cols[reactor], pch=pchs)
  )
  grid(NULL, NULL, lwd = 1, col = '#777777')
  
  # phosphate
  plot(out[[1]], out[[2]], out[[3]], out[[4]], out[[5]], 
       which = c("P"),
       ylab = c("Phosphate (mM)"), xlab = "Time (min)",
       col = cols[reactor],
       lty=1, lwd=2, mfrow=NULL,
       main = paste0("pH ", floor(dataset/100)/10, "/",
                     (dataset %% 100)/10),
       obs = EXPDATA,
       obspar = list(col=cols[reactor], pch=pchs)
  )
  grid(NULL, NULL, lwd = 1, col = '#777777')
  
}


# Figure 4, only reactors 4 & 5
if (plot_Fig4){
  
  par(mfrow=c(1,2))
  
  for(j in 4:5){
    
    # switch off ligex
    pars2 <- parms[[j]]
    pars2$log_kligex.slow <- -10
    pars2$log_kligex.fast <- -10
    out2  <- ode(y = get.state.ini(pars2), parms = pars2, 
                 func = FeSPmodel, times = outtimes)
    out2  <- add_PS_interference(o=out2, parms=pars2)
    
    # additionally switch off stoichiometric P release
    pars3       <- pars2
    pars3$Pstoi <- 0
    #pars3$PS_interference <- 0
    out3  <- ode(y = get.state.ini(pars3), parms = pars3, 
                 func = FeSPmodel, times = outtimes)
    #out3 <- add_PS_interference(o=out3, parms=pars3)
    
    # plot Fig. 4
    plot(out[[j]], out2, out3,
         which = c("P"), 
         ylab = "Phosphate (mM)", xlab = "Time (min)",
         main = paste0("pH ", floor(dataset/100)/10, "/",
                      (dataset %% 100)/10,
                      " R",j),
         ylim = c(0, 0.017),
         col = cols[c(2,4,1)],
         mfrow = NULL, lty=c(1,4,2), lwd=2,
         obs = EXPDATA[[j]],
         obspar = list(col=cols[6], pch=16))
    grid(NULL, NULL, lwd = 1, col = '#777777')
  }
  
}


# Figure 5
if (plot_Fig5){
  
  library(tidyr)
  library(ggplot2)
  require(patchwork)

  # determine time steps for time-integration  
  dt = diff(outtimes) # min
  dt = c(dt, tail(dt,1))
  Rvolume = 25e-3 # reactor volume, L
  
  plots <- list()
  k <- 1
  
  for(j in 4:5){ # only reactors 4 & 5
    
    # extract relevant rates
    o = out[[j]][, c("R.Pdes.fast", "R.Pdes.slow", "R.Pstoi",
                     "R.ligex.fast", "R.ligex.slow")]
    
    # convert from mM to uM
    o <- convert_units(o, fac=1e3)
    
    # accumulate over time and volume -> umol
    o1 = cumsum(o[,1]*dt) * Rvolume
    o2 = cumsum(o[,2]*dt) * Rvolume
    o3 = cumsum(o[,3]*dt) * Rvolume
    o4 = cumsum(o[,4]*dt) * Rvolume
    o5 = cumsum(o[,5]*dt) * Rvolume
    
    # plot results as stacked areas, combined fast and slow
    ot = cbind(time  = outtimes, 
               ligex = o5+o4,
               stoi  = o3,
               des   = o1+o2
               )
    ot_df <- as.data.frame(ot) %>%
      pivot_longer(
        cols = colnames(ot)[-1],
        names_to = "Process",
        values_to = "Amount"
      )
    ot_df$Process <- factor(ot_df$Process, 
                            levels = c("ligex", "stoi", "des"))
    
    plots[[k]] <- 
      ggplot(ot_df, aes(x = time, y = Amount, fill = Process)) +
      geom_area(alpha = 1) +
      scale_fill_manual(
        values = c("ligex" = "#96dab8", 
                   "stoi"  = "#b5bceb", 
                   "des"   = "#f1b69d"),
        labels = c("ligex" = "Ligand exchange", 
                   "stoi"  = "Stoichiometric",
                   "des"   = "Desorption")
      ) +
      labs(
        title = paste0("pH ", floor(dataset/100)/10, "/",
                       (dataset %% 100)/10,
                       " R",j),
        x = "Time (min)",
        y = expression("P released (" * mu * "mol)"),
        fill = "Process:"
      ) +
      ylim(c(0, 4)) +
      theme_minimal() +
      theme(legend.position="bottom")
    
    k = k+1
  }
  
  # arrange plots with a common legend
  pp <- (plots[[1]] / plots[[2]]) + 
    plot_layout(guides = "collect") & 
    theme(legend.position = "bottom")
  print(pp)
  
}


# Figure 8, Sads, Pads & rates
if (plot_FigS8){
  
  # convert from mM -> uM
  o <- vector("list", length(out))
  for (i in 1:length(o))
    o[[i]] <- convert_units(out[[i]], 1e3)
  
  plot(o[[1]], o[[2]], o[[3]], o[[4]], o[[5]],
       which = c("Sads", "Pads.fast", "Pads.slow",
                 "R.FeOOH", "R.Pads", "R.Pdes.slow",
                 "R.Pdes.fast", "R.Pstoi", "R.ligex.slow",
                 "R.ligex.fast", "R.Sads", "R.Sdes"), 
       ylab = c(rep(expression(mu * "M"),3), 
                rep(expression(mu * "M / min"), 9)),
       xlab = "Time (min)",
       col = cols[reactor],
       mfrow = c(4,3), lty=1, lwd=2)
  legend('topright', 
         legend = paste0("pH ", floor(dataset/100)/10, "/",
                         (dataset %% 100)/10), bty="n")
  
}


# Figure 5
if (plot_FigS9){
  
  library(tidyr)
  library(ggplot2)
  require(patchwork)
  
  # determine time step for time-integration
  dt = diff(outtimes) # min
  dt = c(dt, tail(dt,1))
  Rvolume = 25e-3 # reactor volume, L
  
  par(mfrow=c(1,2))
  plots <- list()
  k     <- 1
  
  for(j in 4:5){ # only reactors 4 & 5
    
    # extract relevant rates
    o  <- out[[j]][, c("R.FeOOH", "R.Sads", "R.Sdes")]
    
    # convert mM -> uM
    o  <- convert_units(o, fac=1e3)
    
    # accumulate over time -> umol
    o1 <- cumsum(o[,1]*dt) * Rvolume * 3/2
    o2 <- cumsum(o[,2]*dt) * Rvolume
    o3 <- cumsum(o[,3]*dt) * Rvolume
    
    # plot results as stacked areas
    ot <- cbind(time    = outtimes, 
                Sulfid  = o1, 
                NetSads = abs(o2-o3)) # correctly, this should be without abs()
    ot_df <- as.data.frame(ot) %>%
      pivot_longer(
        cols = c(Sulfid, NetSads),
        names_to = "Process",
        values_to = "Amount"
        )
    #ot_df$Process <- factor(ot_df$Process, levels = c("Sulfid", "NetSads"))
    
    plots[[k]] <- 
      ggplot(ot_df, aes(x = time, y = Amount, fill = Process)) +
      geom_area(alpha = 1) +
      scale_fill_manual(
        values = c("Sulfid"  = "#96dab8", 
                   "NetSads" = "#f1b69d"),
        labels = c("Sulfid"  = "Sulfidation", 
                   "NetSads" = "Net adsorption")
      ) +
      guides(fill = guide_legend(reverse = TRUE)) +
      labs(
        title = paste0("pH ", floor(dataset/100)/10, "/",
                       (dataset %% 100)/10,
                       " R",j),
        x = "Time (min)",
        y = expression("S(-II) consumed (" * mu * "mol)"),
        fill = "Process:"
      ) +
      ylim(c(0, 600)) +
      theme_minimal() +
      theme(legend.position="bottom")
    k = k+1
    
  }
  
  # arrange plots with a common legend
  pp <- (plots[[1]] / plots[[2]]) + 
    plot_layout(guides = "collect") & 
    theme(legend.position = "bottom")
  print(pp)
  
}


# Figure S10
if (plot_FigS10){
  
  for(j in 4:5){ # only reactors 4 & 5

    par(mfrow = c(1,1), mar = c(5, 4, 4, 4.5) + 0.1)
    
    plot(out[[j]][,"time"], out[[j]][,"FeOOH"], type="l",
         ylab = "Lep (mM), P (uM)", 
         xlab = "Time (min)",
         main = paste0("pH ", floor(dataset/100)/10, "/",
                       (dataset %% 100)/10,
                       " R",j),
         ylim = c(0, 20),
         col = cols[4],
         lty=1, lwd=2)
    lines(out[[j]][,"time"], out[[j]][,"P"]*1e3,
          col = cols[2], lty=1, lwd=2)
    
    par(new = TRUE)
    
    plot(out[[j]][,"time"], out[[j]][,"S"], type="l",
         axes = FALSE, xlab="", ylab="",
         ylim = c(0,2),
         col = cols[12], lty=1, lwd=2)
    axis(side = 4)
    mtext("S(-II) (mM)", side = 4, line = 3)
    
    legend('topleft', legend=c("Lep", "P", "S"),
           col=cols[c(4,2,12)], lwd=2, bty = "n")
    
    grid(NULL, NULL, lwd = 1, col = '#777777')
  }

}

# Figure S11
if (plot_FigS11){
  
  for(j in 4:5){ # only reactors 4 & 5
    
    # switch off S adsorption
    pars2 <- parms[[j]]
    pars2$log_kSads <- -10
    out2 <- ode(y = get.state.ini(pars2), parms = pars2, 
                func = FeSPmodel, times = outtimes)
    out2 <- add_PS_interference(o=out2, parms=pars2)
    
    # hard-coded values based on refitting (by MM)
    pars3 <- pars2
    pars3$log_kFeOOH      <- -2.44
    pars3$log_kligex.fast <- -1.49
    pars3$log_kligex.slow <- -9.50
    out3 <- ode(y = get.state.ini(pars3), parms = pars3, 
                func = FeSPmodel, times = outtimes)
    out3 <- add_PS_interference(o=out3, parms=pars3)
    
    plot(out[[j]], out2, out3,
         which = c("S", "P"), 
         ylab = c("Sulfide (mM)", "Phosphate (mM)"), 
         xlab = "Time (min)",
         main = paste0("pH ", floor(dataset/100)/10, "/",
                       (dataset %% 100)/10,
                       " R",j),
         ylim = list(c(0,2), c(0,0.025)),
         col = cols[c(2,4,1)],
         mfrow = c(2,1), lty=c(1,2,4), lwd=2,
         obs = EXPDATA[[j]],
         obspar = list(col=cols[6], pch=16))
  }
  
}
