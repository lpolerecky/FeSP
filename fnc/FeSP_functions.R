# Functions required to run the FeSP model.
# FeSPmodel function written by Lubos Polerecky, 17-04-2022.
# Additional functions written by Mingkai Ma, revised by LP.

# model units:
# concentrations in mM
# rates in mM/min
# rate constants: 1/mM/min or 1/min, see code below

# model function (to calculate dc/dt)
FeSPmodel <- function(t, state, parms) {
  with (as.list(c(state, parms)),{

    # do this to avoid that the power of a tiny negative number gives NaN
    FeOOH       <- max(0, FeOOH)
    S           <- max(0, S)
    P           <- max(0, P)
    Sads        <- max(0, Sads)
    Pads.slow   <- max(0, Pads.slow)
    Pads.fast   <- max(0, Pads.fast)

    # convert rate constants from log10-scale to lin-scale:
    kFeOOH      <- 10^log_kFeOOH      # (mM S)^-m min-1
    kPads       <- 10^log_kPads       # (mM Fe)^-1 min-1
    kligex.fast <- 10^log_kligex.fast # (mM S)^-1 min-1
    kligex.slow <- 10^log_kligex.slow # (mM S)^-1 min-1
    kSads       <- 10^log_kSads       # (mM Fe)^-1 min-1
    kSads2kdes  <- 10^log_kSads2kdes  # (mM Fe)^-1

    # calculate additional rate constants:
    kPdes       <- kPads/kPads2kdes   # min-1
    kSdes       <- kSads/kSads2kdes   # min-1
    D           <- 1/tau              # min-1

    # rate expressions:
    Fe.term     <- ifelse(FeOOH.ini<0.01, 0,
                          FeOOH.ini^(1-n) * FeOOH^n)
    R           <- kFeOOH * S^m * Fe.term  # mM Fe min-1
    RPads       <- kPads  * P   * Fe.term  # mM P min-1
    RSads       <- kSads  * S   * Fe.term  # mM S min-1
    RSdes       <- kSdes * Sads            # mM S min-1
    RPdes.fast  <- kPdes * Pads.fast       # mM P min-1
    RPdes.slow  <- kPdes * Pads.slow       # mM P min-1
    Rligex.fast <- kligex.fast^y * Pads.fast * S^y # mM P min-1
    Rligex.slow <- kligex.slow^y * Pads.slow * S^y # mM P min-1
    RPdes.term  <- ifelse(FeOOH<0.01, 0,
                         R * (Pads.fast+Pads.slow)/FeOOH) * Pstoi
    RPdes.stoi  <- RPdes.term               # mM P min-1
    Sinflow     <- D * Sin                  # mM S min-1
    Soutflow    <- D * S                    # mM S min-1
    Poutflow    <- D * P                    # mM P min-1

    # Time-derivatives:
    dFe.dt        <- ( -R )
    dS.dt         <- ( -3/2*R + Sinflow - Soutflow - RSads + RSdes 
                       - Rligex.fast - Rligex.slow )
    dSads.dt      <- ( RSads - RSdes + Rligex.fast + Rligex.slow )
    dP.dt         <- ( -RPads + RPdes.stoi + Rligex.fast + Rligex.slow 
                       - Poutflow )
    dPads.fast.dt <- ( RPads * x.fast      
                       - RPdes.fast 
                       - Rligex.fast 
                       - ifelse(FeOOH<1e-2, 0, R*Pads.fast/FeOOH) * Pstoi )
    dPads.slow.dt <- ( RPads * (1-x.fast)  
                       - RPdes.slow 
                       - Rligex.slow 
                       - ifelse(FeOOH<1e-2, 0, R*Pads.slow/FeOOH) * Pstoi )

    list(c(dFe.dt, dS.dt, dSads.dt, dP.dt, dPads.fast.dt, dPads.slow.dt),

         # other output: process rates
         R.FeOOH      = R,
         R.Pads       = RPads,
         R.Pdes.slow  = RPdes.slow,
         R.Pdes.fast  = RPdes.fast,
         R.Pstoi      = RPdes.stoi,
         R.ligex.slow = Rligex.slow,
         R.ligex.fast = Rligex.fast,
         R.Sads       = RSads,
         R.Sdes       = RSdes
    )
  })
}

#convert the model function to a character string, later parse (MM)
FeSPmodel_string <- deparse(expr = FeSPmodel)

# calculate initial state from the parameters
get.state.ini <- function(parms){
  with(as.list(parms),{
    state.ini <- c( 
      FeOOH     = FeOOH.ini, 
      S         = S.ini, 
      Sads      = Sads.ini, 
      P         = P.ini, 
      Pads.fast = Pads.ini*x.fast, 
      Pads.slow = Pads.ini*(1-x.fast) 
    )
    return(state.ini)
  })
}

# update dataset-specific parameters
update.pars <- function(parms, ind=1, FeOOH.ini=0, P.ini=0, 
                        Pads.ini=0, x.fast=0, PS_interference=0){
  parms$FeOOH.ini       <- FeOOH.ini[ind]
  parms$P.ini           <- P.ini    [ind]
  parms$Pads.ini        <- Pads.ini [ind]
  parms$x.fast          <- x.fast   [ind]
  parms$PS_interference <- PS_interference[ind]
  return(parms)
}

# figure out the best mfrow setting based on the number of displayed graphs
get.mfrow <- function(w=1){
  if (length(w)>9){
    cols <- 4
    rows <- ceiling(length(w)/cols)
  } 
  else if (length(w)>4){
    cols <- 3
    rows <- ceiling(length(w)/cols)
  }
  else if (length(w)>2){
    cols <- 2
    rows <- 2
  }
  else if (length(w)==2){
    cols <- 2
    rows <- 1
  }
  else {
    cols <- 1
    rows <- 1
  }
  return(c(rows, cols))
}

# import experimental data as a data.frame
importdata <- function(data_choice=1, data_folder){
  # load the data from a specific file
  input_file  <- paste(data_folder, data_files[data_choice], ".csv", sep="")
  if (file.access(input_file) == -1){
    cat("File", input_file, "cannot be read. Output empty.\n")
    data = NULL
  } else {
    data <- read.csv(file = input_file)
  }
  return( data.frame( data ) )
}

# save results as a data.frame
savedata <- function(data, uniquetext, out_dir) {
  # data <- t(data) #transpose data
  # Create a unique file name
  fileName <- sprintf("%s_%s_%s.csv", 
                      as.character(uniquetext),Sys.time(), 
                      digest::digest(data))
  # Write the file to the local system
  write.csv(
    x = data,
    file = file.path(out_dir, fileName), 
    row.names = T, col.names=T, quote = TRUE
  )
}

# save file
# define a function that takes a data frame and a simulation name and
# returns a new data frame with a "simulation" column added to it
# and the "simulation" column moved to the first position
add_simulation_column <- function(df, simulation) {
  df %>% 
    dplyr::mutate(simulation=simulation) %>%
    dplyr::select(simulation, everything())
}

# apply the interference in the measured P based on S in the solution (LP)
add_PS_interference <- function(o, parms){
  o[, "P"] <- o[, "P"] + o[, "S"] * parms$PS_interference
  return(o)
}

# Sometimes it is better to present the results in different units.
# Use fac=1e3 to convert from mM to uM and mM/min to uM/min.
convert_units <- function(o, fac=1){
  # everything except column1 = time
  if(colnames(o)[1] == 'time')
    o[, -1] <- o[, -1] * fac
  else
    # everything if there is no time column
    o <- o * fac
  return(o)
}
