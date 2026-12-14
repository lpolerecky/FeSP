# file names containing the experimental datasets (limit to max of 5!)
data_files  <- c("buffer7373",
                 "buffer7383",
                 "buffer8373",
                 "buffer8383")

# model parameters, default values
default.pars <- list(
  tau             = 25,
  n               = 0.9,
  m               = 1,
  y               = 1,
  log_kSads2kdes  = -0.8239087,
  log_kSads       = 0,
  log_kFeOOH      = -2.3,
  Sin             = 0,
  kPads2kdes      = 0.33,
  log_kPads       = -4,
  log_kligex.fast = -1.2,
  log_kligex.slow = -2.2,
  PS_interference = 0,
  FeOOH.ini       = 10.3,
  P.ini           = 0,
  Pads.ini        = 0.096,
  x.fast          = 0,
  S.ini           = 0,
  Sads.ini        = 0,
  Pstoi           = 1
)

# data-specific values for specific parameters (limit to max of 5!)
FeOOH.ini <- rep(14, 5)
P.ini     <- rep(0.1, 5)
Pads.ini  <- rep(0, 5)
x.fast    <- rep(0, 5)
PS_interference <- rep(0, 5)

outtimes    <- seq(from = 0, to = 450, length.out = 250)  # time in minutes
