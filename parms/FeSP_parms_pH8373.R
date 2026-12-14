# file names containing the experimental datasets (limit to max of 5!)
data_files  <- c("pH8373R1",
                 "pH8373R2",
                 "pH8373R3",
                 "pH8373R4",
                 "pH8373R5")

# model parameters, default values
default.pars <- list(
  tau             = 25,
  n               = 1,
  m               = 1,
  y               = 1,
  log_kSads2kdes  = -0.8239,
  log_kSads       = 0,
  log_kFeOOH      = -2.3,
  Sin             = 1.8,
  kPads2kdes      = 0.33,
  log_kPads       = -4,
  log_kligex.fast = -0.8,
  log_kligex.slow = -2.2,
  PS_interference = 0,
  FeOOH.ini       = 10.3,
  P.ini           = 0,
  Pads.ini        = 0.096,
  x.fast          = 0.5,
  S.ini           = 0,
  Sads.ini        = 0,
  Pstoi           = 1
)

# data-specific values for specific parameters (limit to max of 5!)
FeOOH.ini <- c(0, 9, 10.9, 10.8, 10.1)
P.ini     <- c(0, 0, 0, 0.008, 0.005)
Pads.ini  <- c(0, 0, 0, 0.08, 0.07)
x.fast    <- c(0, 0, 0, 0.30, 0.30)
PS_interference <- c(0, 0, 0, 0, 0.0015*0)

outtimes  <- seq(from = 0, to = 450, length.out = 250)  # time in minutes
