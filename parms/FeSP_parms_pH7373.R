# file names containing the experimental datasets (limit to max of 5!)
data_files  <- c("pH7373R1",
                 "pH7373R2",
                 "pH7373R3",
                 "pH7373R4",
                 "pH7373R5")

# model parameters, default values
default.pars <- list(
  tau             = 25,
  n               = 0.9,
  m               = 1,
  y               = 1,
  log_kSads2kdes  = -6,
  log_kSads       = -3,
  log_kFeOOH      = -1.17,
  Sin             = 1.60,
  kPads2kdes      = 0.33,
  log_kPads       = -4,
  log_kligex.fast = -0.1,
  log_kligex.slow = -1.5,
  PS_interference = 0.001,
  FeOOH.ini       = 10.3,   
  P.ini           = 0,
  Pads.ini        = 0.096,
  x.fast          = 0.5,
  S.ini           = 0,
  Sads.ini        = 0,
  Pstoi           = 1
)

# data-specific values for specific parameters (limit to max of 5!)
FeOOH.ini <- c(0, 11.3, 12.40, 9.4, 12)
P.ini     <- c(0, 0, 0, 0.009, 0.009)
Pads.ini  <- c(0, 0, 0, 0.090, 0.115)
x.fast    <- c(0, 0, 0, 0.1, 0.1)
PS_interference <- c(0, 0, 0, 0.0016, 0.0017)   # molP/molS

outtimes  <- seq(from = 0, to = 450, length.out = 250)  # time in minutes
