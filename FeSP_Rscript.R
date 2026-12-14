# An R-script for running the FeSP model from the command line.
# written by L. Polerecky, 17-04-2022, updates in Dec-2026

# specify dataset, based on the combination of pH
#dataset <- 7373
#dataset <- 7383
#dataset <- 8373
#dataset <- 8383

# folder with input experimental data (absolute path)
DATA_FOLDER   <- "/Users/Poler001/3_github/FeSP/data/"

# load functions from an external file (to keep things tidy)
source("fun/FeSP_functions.R")

# load parameters from an external file (this can be changed depending on the
# datasets we want to analyze)
source("par/FeSP_parms_pH7373.R")
# source("par/FeSP_parms_pH7383.R")
# source("par/FeSP_parms_pH8373.R")
# source("par/FeSP_parms_pH8383.R")
#source("par/FeSP_parms_buffer.R")


# load model and auxiliary functions
#source("FeSP_model.R")
#source("FeSP_aux.R")

# load model parameters
#source("FeSP_parms.R")

# settings or flags for plotting results
reactor <- c(1,2,3,4,5)

# specify which results you want to display
# separated based on figures in the manuscript
plot_Fig2   <- TRUE
plot_Fig4   <- FALSE
plot_Fig5   <- FALSE
plot_FigS8  <- FALSE
plot_FigS9  <- FALSE
plot_FigS10 <- FALSE
plot_FigS11 <- FALSE

### NO NEED TO MAKE CHANGES BELOW HERE

require(deSolve)

# define colors and symbols
cols = c('#ee9900', '#00a4da', '#34caea', 
         '#c13d40', '#dc8d8d', '#666666',
         '#f1b69d', '#b5bceb', '#96dab8',
         '#c1865d', '#858cbb', '#56aa88')
pchs = c(2,1,1,16,16)

# allocate space for expdata and model output
EXPDATA <- vector("list", length(reactor))
parms   <- vector("list", length(reactor))
out     <- vector("list", length(reactor))

# calculate results for all reactors for a given experiment
for (i in reactor){
  
  # import experimental data
  EXPDATA[[i]] <- importdata(data_choice = i)
  
  # update parameters for the given reactor
  pars <- update.pars(default.pars, ind=i, 
                      x.fast=x.fast, Fe.ini=Fe.ini, 
                      P.ini=P.ini, Pads.ini=Pads.ini,
                      PS_interference=PS_interference)

  # CALCULATE MODEL PREDICTIONS (key step in this script)
  out[[i]] <- ode(y = get.state.ini(pars), parms = pars, 
                  func = FeSPmodel, times = outtimes,
                  rtol = 1e-15, atol = 1e-15)
  
  # apply P/S interference and convert units to uM and uM/min
  if(i %in% c(4,5))
    out[[i]] <- add_PS_interference(o=out[[i]], parms=pars)
  
  out[[i]] <- convert_units(out[[i]])
  
  # remember parameters
  parms[[i]] <- pars
  
}

## display model predictions 

# Figure 2, all reactors
if (plot_Fig2){
  par(mfrow = c(1,2))
  # sulfide
  plot(out[[1]], out[[2]], out[[3]], out[[4]], out[[5]], 
       which = c("S"), main = NA,
       ylab = c("Sulfide (uM)"), xlab = "time (min)",
       col = cols[reactor],
       lty=1, lwd=2, mfrow=NULL,
       obs = EXPDATA,
       obspar = list(col=cols[reactor], pch=pchs)
  )
  grid(NULL, NULL, lwd = 1, col = '#777777')
  # phosphate
  plot(out[[1]], out[[2]], out[[3]], out[[4]], out[[5]], 
       which = c("P"),
       ylab = c("Phosphate (uM)"), xlab = "time (min)",
       col = cols[reactor],
       lty=1, lwd=2, mfrow=NULL,
       main = paste0("pH ", floor(dataset/100)/10, "/",
                     (dataset %% 100)/10),
       obs = EXPDATA,
       obspar = list(col=cols[reactor], pch=pchs)
  )
  grid(NULL, NULL, lwd = 1, col = '#777777')
}

# display model predictions shown in Figure 4
if (plot_Fig4){
  par(mfrow=c(1,2))
  for(j in 4:5){ # only reactors 4 & 5
    # switch off ligex
    pars2 <- parms[[j]]
    pars2["kligex.slow"] <- 0
    pars2["kligex.fast"] <- 0
    out2 <- ode(y = get.state.ini(pars2), parms = pars2, 
                func = FeSPmodel, times = outtimes)
    out2 <- add_PS_interference(o=out2, parms=pars2)
    out2 <- convert_units(out2)
    # additionally switch off stoichiometric P release
    pars3 <- pars2
    pars3["Pstoi"] <- 0
    #pars3["PS_interference"] <- 0
    out3 <- ode(y = get.state.ini(pars3), parms = pars3, 
                func = FeSPmodel, times = outtimes)
    #out3 <- add_PS_interference(o=out3, parms=pars3)
    out3 <- convert_units(out3)
    # plot Fig. 4
    plot(out[[j]], out2, out3,
         which = c("P"), 
         ylab = "Phosphate (uM)", 
         main = paste0("pH ", floor(dataset/100)/10, "/",
                      (dataset %% 100)/10,
                      " R",j),
         ylim = c(0,17),
         col = cols[c(2,4,1)],
         mfrow = NULL, lty=c(1,4,2), lwd=2,
         obs = EXPDATA[[j]],
         obspar = list(col=cols[6], pch=16))
    grid(NULL, NULL, lwd = 1, col = '#777777')
  }
}




# display model predictions shown in Figure 5
if (plot_Fig5){
  library(tidyr)
  library(ggplot2)
  require(patchwork)

  # determine time step for time-integration  
  dt = diff(outtimes)
  dt = c(dt, tail(dt,1)) # min
  Rvolume = 25e-3 # L
  
  plots <- list()
  k <- 1
  for(j in 4:5){ # only reactors 4 & 5
    # extract relevant rates
    o = out[[j]][, c("R.Pdes.fast", "R.Pdes.slow",
                     "R.Pstoi.fast", "R.Pstoi.slow",
                     "R.ligex.fast", "R.ligex.slow")]
    # accumulate over time -> umol
    o1 = cumsum(o[,1]*dt) * Rvolume
    o2 = cumsum(o[,2]*dt) * Rvolume
    o3 = cumsum(o[,3]*dt) * Rvolume
    o4 = cumsum(o[,4]*dt) * Rvolume
    o5 = cumsum(o[,5]*dt) * Rvolume
    o6 = cumsum(o[,6]*dt) * Rvolume
    
    # plot results as stacked areas
    if(TRUE){
      # combined fast and slow
      ot = cbind(time=outtimes, 
                 ligex=o5+o6,
                 stoi=o3+o4,
                 des=o1+o2
                 )
    } else {
      # do not combine fast and slow
      ot = cbind(time=outtimes, 
                 C.des.F=o1, C.des.S=o2, 
                 B.stoi.F=o3, B.stoi.S=o4,
                 A.ligex.F=o5, A.ligex.S=o6)
    }  
    ot_df <- as.data.frame(ot) %>%
      pivot_longer(
        cols = colnames(ot)[-1],
        names_to = "Process",
        values_to = "Amount"
      )
    ot_df$Process <- factor(ot_df$Process, levels = c("ligex", "stoi", "des"))
    plots[[k]] <- 
      ggplot(ot_df, aes(x = time, y = Amount, fill = Process)) +
      geom_area(alpha = 1) +
      scale_fill_manual(
        values = c("ligex" = "#96dab8", 
                   "stoi" = "#b5bceb", 
                   "des" = "#f1b69d"),
        labels = c("ligex" = "Ligand exchange", 
                   "stoi" =  "Stoichiometric",
                   "des" = "Desorption")
      ) +
      labs(
        title = paste0("pH ", floor(dataset/100)/10, "/",
                       (dataset %% 100)/10,
                       " R",j),
        x = "Time",
        y = expression("P released (" * mu * "mol)"),
        fill = "Process:"
      ) +
      ylim(c(0,4)) +
      theme_minimal() +
      theme(legend.position="bottom")
    
    k = k+1
  }
  pp <- (plots[[1]] / plots[[2]]) + 
    plot_layout(guides = "collect") & 
    theme(legend.position = "bottom")
  print(pp)
}




# display model predictions shown in Figure 8, Sads, Pads & rates
if (plot_FigS8){
  
  plot(out[[1]], out[[2]], out[[3]], out[[4]], out[[5]],
       which = c("Sads", "Pads.fast", "Pads.slow",
                 "R.FeOOH", "R.Pads", "R.Pdes.slow",
                 "R.Pdes.fast", "R.Pstoi", "R.ligex.slow",
                 "R.ligex.fast", "R.Sads", "R.Sdes"), 
       ylab = c(rep(expression(mu * "M"),3), 
                rep(expression(mu * "M / min"), 9)),
       xlab = "time (min)",
       col = cols[reactor],
       mfrow = c(4,3), lty=1, lwd=2)
  legend('topright', 
         legend = paste0("pH ", floor(dataset/100)/10, "/",
                         (dataset %% 100)/10), bty="n")
  
}



# display model predictions shown in Figure 5
if (plot_FigS9){
  library(tidyr)
  library(ggplot2)
  require(patchwork)
  
  # determine time step for time-integration
  dt = diff(outtimes)
  dt = c(dt, tail(dt,1)) # min
  Rvolume = 25e-3 # L
  
  par(mfrow=c(1,2))
  plots <- list()
  k=1
  for(j in 4:5){ # only reactors 4 & 5
    # extract relevant rates
    o = out[[j]][, c("R.FeOOH", "R.Sads", "R.Sdes")]
    # accumulate over time
    o1 = cumsum(o[,1]*dt) * Rvolume * 3/2
    o2 = cumsum(o[,2]*dt) * Rvolume
    o3 = cumsum(o[,3]*dt) * Rvolume
    
    # plot results as stacked areas
    ot = cbind(time=outtimes, Sulfid=o1, 
               NetSads=o2-o3)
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
        values = c("Sulfid" = "#96dab8", 
                   "NetSads" = "#f1b69d"),
        labels = c("Sulfid" = "Sulfidation", 
                   "NetSads" =  "Net adsorption")
      ) +
      guides(fill = guide_legend(reverse = TRUE)) +
      labs(
        title = paste0("pH ", floor(dataset/100)/10, "/",
                       (dataset %% 100)/10,
                       " R",j),
        x = "Time",
        y = expression("S(-II) consumed (" * mu * "mol)"),
        fill = "Process:"
      ) +
      ylim(c(0,600)) +
      theme_minimal() +
      theme(legend.position="bottom")
    k = k+1
    
  }
  pp <- (plots[[1]] / plots[[2]]) + 
    plot_layout(guides = "collect") & 
    theme(legend.position = "bottom")
  print(pp)
}

# display model predictions shown in Figure S10
if (plot_FigS10){
  for(j in 4:5){ # only reactors 4 & 5
    # plot Fig. S10
    par(mfrow = c(1,1), mar = c(5, 4, 4, 4.5) + 0.1)
    plot(out[[j]][,"time"], out[[j]][,"Fe"]*1e-3, type="l",
         ylab = "Lep (mM), P (uM)", 
         xlab = "time (min)",
         main = paste0("pH ", floor(dataset/100)/10, "/",
                       (dataset %% 100)/10,
                       " R",j),
         ylim = c(0,20),
         col = cols[4],
         lty=1, lwd=2)
    lines(out[[j]][,"time"], out[[j]][,"P"],
          col = cols[2], lty=1, lwd=2)
    
    par(new = TRUE)
    
    plot(out[[j]][,"time"], out[[j]][,"S"]*1e-3, type="l",
         axes = FALSE, xlab="", ylab="",
         ylim = c(0,2),
         col = cols[12], lty=1, lwd=2)
    axis(side = 4)
    mtext("S(-II) (mM)", side = 4, line = 3)
    
    grid(NULL, NULL, lwd = 1, col = '#777777')
  }
}

# display model predictions shown in Figure S11
if (plot_FigS11){
  for(j in 4:5){ # only reactors 4 & 5
    # switch off S adsorption
    pars2 <- parms[[j]]
    pars2["kSads"] <- 0
    out2 <- ode(y = get.state.ini(pars2), parms = pars2, 
                func = FeSPmodel, times = outtimes)
    out2 <- add_PS_interference(o=out2, parms=pars2)
    out2 <- convert_units(out2)
    # additionally switch off stoichiometric P release
    pars3 <- pars2
    # hard-coded values based on refitting (by MM)
    # values fixed by LP to correct the units
    pars3["kFe"] <- 10^(3-2.44)
    pars3["kligex.fast"] <- 10^(3-1.49)
    pars3["kligex.slow"] <- 10^(3-9.5)
    out3 <- ode(y = get.state.ini(pars3), parms = pars3, 
                func = FeSPmodel, times = outtimes)
    out3 <- add_PS_interference(o=out3, parms=pars3)
    out3 <- convert_units(out3)
    # plot Fig. S11
    plot(out[[j]], out2, out3,
         which = c("S", "P"), 
         ylab = c("Sulfide (uM)", "Phosphate (uM)"), 
         xlab = "time (min)",
         main = paste0("pH ", floor(dataset/100)/10, "/",
                       (dataset %% 100)/10,
                       " R",j),
         ylim = list(c(0,2000), c(0,25)),
         col = cols[c(2,4,1)],
         mfrow = c(2,1), lty=c(1,2,4), lwd=2,
         obs = EXPDATA[[j]],
         obspar = list(col=cols[6], pch=16))
    #grid(NULL, NULL, lwd = 1, col = '#777777')
  }
}

