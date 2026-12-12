# Auxiliary functions required to run the FeSP model
# L.Polerecky, 17-04-2022
# with contributions by Mingkai Ma

# calculate the initial state from the model parameters (LP)
get.state.ini <- function(parms){
  with(as.list(parms),{
    state.ini <- c( 
      Fe        = Fe.ini, 
      S         = S.ini, 
      Sads      = Sads.ini, 
      P         = P.ini, 
      Pads.fast = Pads.ini*x.fast, 
      Pads.slow = Pads.ini*(1-x.fast) 
    )
    return(state.ini)
  })
}

# update dataset-specific parameters (LP)
update.pars <- function(parms, ind=1, Fe.ini=0, P.ini=0, Pads.ini=0, 
                        x.fast=1, PS_interference=0){
  parms["Fe.ini"]   <- Fe.ini  [ind]
  parms["P.ini"]    <- P.ini   [ind]
  parms["Pads.ini"] <- Pads.ini[ind]
  parms["x.fast"]   <- x.fast  [ind]
  parms["PS_interference"] <- PS_interference[ind]
  return(parms)
}

# figure out the best mfrow setting based on the number of displayed graphs (LP)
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

# Units of the state variables and rates are M and M/min, but it is better to
# present them in uM and uM/min, respectively. (LP)
convert_units <- function(o){
  # everything except column1 = time
  o[, -1] <- o[, -1] * 1e6
  return(o)
}

# import experimental data as a data.frame (LP)
# DATA_FOLDER and data_files must be defined as global variables
importdata <- function(data_choice=1){
  # load the data from a specific file
  input_file  <- paste(DATA_FOLDER, data_files[data_choice], ".csv", sep="")
  data <- read.csv(file = input_file)
  # data are in mM, convert them to uM
  data[, 2:4] <- data[, 2:4]*1e3
  # if you also want to display Fe2, rename it to Fe
  #colnames(data)[4] <- "Fe"
  return( data.frame( data ) )
}

# apply the interference in the measured P based on S in the solution (LP)
add_PS_interference <- function(o, parms){
  o[, "P"] <- o[, "P"] + o[, "S"] * parms["PS_interference"]
  return(o)
}

# save results as a data.frame (MM)
# outputDir must be defined as a global variable
savedata <- function(data,uniquetext) {
  # Create a unique file name
  fileName <- sprintf("%s_%s_%s.csv", 
                      as.character(uniquetext), 
                      Sys.time(), 
                      digest::digest(data))
  # Write the file to the local file system
  write.csv(
    x = data,
    file = file.path(outputDir, fileName), 
    row.names = T, col.names=T, quote = TRUE
  )
}

# save file (MM)
# define a function that takes a data frame and a simulation name and
# returns a new data frame with a "simulation" column added to it
# and the "simulation" column moved to the first position
add_simulation_column <- function(df, simulation) {
  df %>% 
    dplyr::mutate(simulation=simulation) %>%
    dplyr::select(simulation, everything())
}

