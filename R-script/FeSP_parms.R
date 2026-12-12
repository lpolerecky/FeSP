# model parameters and other relevant variables
# see below for units of the rate constants

# folder with experimental data
DATA_FOLDER <- "/Users/Poler001/3_github/FeSP/FeSP/data/"

# output time points
outtimes    <- seq(from = 0, to = 450, length.out = 250)  # time in minutes

# each experimental dataset has its own parameter set (see Table S1)
if (dataset == 7373) {

  # file names with the experimental data
  data_files  <- c("pH7373R1",
                   "pH7373R2",
                   "pH7373R3",
                   "pH7373R4",
                   "pH7373R5")
  
  # model parameters, default values
  default.pars <- c(
    tau             = 25,         # min
    Sin             = 1.6e-3,     # M (=mol/L)
    Fe.ini          = 0,          # M
    Pads.ini        = 0,          # M
    P.ini           = 0,          # M
    S.ini           = 0,          # M
    Sads.ini        = 0,          # M
    x.fast          = 0.1,        # corresponds to y in Table S1!
    n               = 0.9,        # -
    m               = 1,          # - 
    y               = 1,          # - something else than y in Table S1!
    kFe             = 67.6,       # 1/M/min
    kSads           = 1,          # 1/M/min
    kPads           = 0.1,        # 1/M/min
    kSdes           = 1/1e-3,     # 1/min
    kPdes.fast      = 0.1/0.33e3, # we do not distinguish between these two?
    kPdes.slow      = 0.1/0.33e3, # 1/min
    kligex.fast     = 794.3,      # 1/M/min
    kligex.slow     = 31.62,      # 1/M/min
    Pstoi           = 1,          # -
    PS_interference = 0.001       # molP/molS
  )
  
  # reactor-specific values for specific parameters
  Fe.ini   <- c(0, 11.3, 12.40, 9.4, 12.0) * 1e-3 # M
  Pads.ini <- c(0, 0, 0, 0.090, 0.115) * 1e-3     # M
  P.ini    <- c(0, 0, 0, 0.009, 0.009) * 1e-3     # M
  x.fast   <- c(0, 0, 0, 0.1, 0.1)                # -
  PS_interference <- c(0, 0, 0, 0.0016, 0.0017)   # molP/molS
  
}

if (dataset == 7383){
  
  data_files  <- c("pH7383R1",
                   "pH7383R2",
                   "pH7383R3",
                   "pH7383R4",
                   "pH7383R5")
  
  # model parameters, default values
  default.pars <- c(
    tau             = 25,
    Sin             = 1.55e-3,
    Fe.ini          = 0,
    Pads.ini        = 0,
    P.ini           = 0,
    S.ini           = 0,
    Sads.ini        = 0,
    x.fast          = 0.15, # corresponds to y in Table S1!
    n               = 0.9,
    m               = 1,
    y               = 1, # something else than y in Table S1!
    kFe             = 45.7,
    kSads           = 1,
    kPads           = 0.1,
    kSdes           = 1/1e-3,
    kPdes.fast      = 0.1/0.33e3, # we do not distinguish between these two?
    kPdes.slow      = 0.1/0.33e3,
    kligex.fast     = 263,
    kligex.slow     = 7.94,
    Pstoi           = 1,
    PS_interference = 0.001
  )
  
  # reactor-specific values for specific parameters
  Fe.ini   <- c(0, 9.3, 11.2, 13.2, 14) * 1e-3
  Pads.ini <- c(0, 0, 0, 0.14, 0.145) * 1e-3
  P.ini    <- c(0, 0, 0, 0.011,  0.0105) * 1e-3
  x.fast   <- c(0, 0, 0, 0.15,  0.15)
  PS_interference <- c(0, 0, 0, 0, 0)
  
}

if (dataset == 8373) {
  
  data_files  <- c("pH8373R1",
                   "pH8373R2",
                   "pH8373R3",
                   "pH8373R4",
                   "pH8373R5")
  
  # model parameters, default values
  default.pars <- c(
    tau             = 25,
    Sin             = 1.8e-3,
    Fe.ini          = 0,
    Pads.ini        = 0,
    P.ini           = 0,
    S.ini           = 0,
    Sads.ini        = 0,
    x.fast          = 0.4, # corresponds to y in Table S1!
    n               = 1,
    m               = 1,
    y               = 1, # something else than y in Table S1!
    kFe             = 5,
    kSads           = 1e3,
    kPads           = 0.1,
    kSdes           = 1e3/0.15e3,
    kPdes.fast      = 0.1/0.33e3, # we do not distinguish between these two?
    kPdes.slow      = 0.1/0.33e3,
    kligex.fast     = 158,
    kligex.slow     = 6.31,
    Pstoi           = 1,
    PS_interference = 0.001
  )
  
  # data-specific values for specific parameters (limit to max of 5!)
  Fe.ini   <- c(0, 9, 10.9, 10.8, 10.1) * 1e-3
  Pads.ini <- c(0, 0, 0, 0.08, 0.07) * 1e-3
  P.ini    <- c(0, 0, 0, 0.008,  0.005) * 1e-3
  x.fast   <- c(0, 0, 0, 0.3,  0.3)
  PS_interference <- c(0, 0, 0, 0, 0.0015*0)
  
}

if (dataset == 8383) {
  
  data_files  <- c("pH8383R1",
                   "pH8383R2",
                   "pH8383R3",
                   "pH8383R4",
                   "pH8383R5")
  
  # model parameters, default values
  default.pars <- c(
    tau             = 25,
    Sin             = 1.8e-3,
    Fe.ini          = 0,
    Pads.ini        = 0,
    P.ini           = 0,
    S.ini           = 0,
    Sads.ini        = 0,
    x.fast          = 0.4, # corresponds to y in Table S1!
    n               = 1,
    m               = 1,
    y               = 1, # something else than y in Table S1!
    kFe             = 2,
    kSads           = 1e3,
    kPads           = 0.1,
    kSdes           = 1e3/0.4e3,
    kPdes.fast      = 0.1/0.33e3, # we do not distinguish between these two?
    kPdes.slow      = 0.1/0.33e3,
    kligex.fast     = 186,
    kligex.slow     = 2,
    Pstoi           = 1,
    PS_interference = 0
  )
  
  # data-specific values for specific parameters (limit to max of 5!)
  Fe.ini   <- c(0, 9.4, 9.6, 9.5, 8.5) * 1e-3
  Pads.ini <- c(0, 0, 0, 0.065, 0.055) * 1e-3
  P.ini    <- c(0, 0, 0, 0.0125, 0.0045) * 1e-3
  x.fast   <- c(0, 0, 0, 0.4, 0.4)
  PS_interference <- c(0, 0, 0, 0.0008, 0.0008)
  
}

if (dataset == 0) {
  
  data_files  <- c("buffer7373",
                   "buffer7383",
                   "buffer8373",
                   "buffer8383")
  
  # model parameters, default values
  default.pars <- list(
    tau         = 25,
    n           = 0.9,
    m           = 1,
    y           = 1,
    kSads2kdes  = 0.15,
    log_kSads   = 0,
    log_kFe     = -2.3,
    Sin         = 0, 
    kPads2kdes  = 0.33,
    log_kPads   = -4,
    log_kS.fast = -1.2,
    log_kS.slow = -2.2,
    PS_interference = 0,
    Fe.ini      = 10.3,
    P.ini       = 0,
    Pads.ini    = 0.096,
    x.fast      = 0,
    S.ini       = 0,
    Sads.ini    = 0
  )
  
  # data-specific values for specific parameters
  Fe.ini   <- c(rep(14,5))
  Pads.ini <- c(0, 0.000, 0.000, 0.00,  0.00)
  P.ini    <- c(0.10, 0.10, 0.10, 0.10,  0.10)
  x.fast   <- c(0, 0.000, 0.000, 0.000,  0.000)
  PS_interference <- c(0, 0, 0, 0.0008, 0.0008)
  
}