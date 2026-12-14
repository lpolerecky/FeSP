# file names containing the experimental datasets (limit to max of 5!)
data_files  <- c("pH8383R1",
                 "pH8383R2",
                 "pH8383R3",
                 "pH8383R4",
                 "pH8383R5")

# model parameters, default values
default.pars <- list(
  tau             = 25,
  n               = 1,
  m               = 1,
  y               = 1,
  log_kSads2kdes  = -0.39794,
  log_kSads       = 0,
  log_kFeOOH      = -2.7,
  Sin             = 1.8,
  kPads2kdes      = 0.33,
  log_kPads       = -4,
  log_kligex.fast = -0.73,
  log_kligex.slow = -2.7,
  PS_interference = 0.0008,
  FeOOH.ini       = 10.3,
  P.ini           = 0,
  Pads.ini        = 0.0,
  x.fast          = 0.3,
  S.ini           = 0,
  Sads.ini        = 0,
  Pstoi           = 1
)

# data-specific values for specific parameters (limit to max of 5!)
FeOOH.ini <- c(0, 9.4, 9.6, 9.5, 8.5)
P.ini     <- c(0, 0, 0, 0.0125, 0.0045)
Pads.ini  <- c(0, 0, 0, 0.065, 0.055)
x.fast    <- c(0, 0, 0, 0.400, 0.400)
PS_interference <- c(0, 0, 0, 0.0008, 0.0008)

outtimes    <- seq(from = 0, to = 450, length.out = 250)  # time in minutes
