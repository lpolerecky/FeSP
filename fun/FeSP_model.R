# The key function of the FeSP model, used to calculate time derivatives of the
# state variables.

# L.Polerecky, 17-04-2022

# model units:
# concentrations = mol/L (M)
# rates = mol/L/min (M/min)
# rate constants: see model_parms.R

FeSPmodel <- function(t, state, parms) {
  with (as.list(c(state, parms)),{

    # do this to avoid that the power of a tiny negative number gives NaN
    Fe          <- max(0, Fe)
    S           <- max(0, S)
    P           <- max(0, P)
    Sads        <- max(0, Sads)
    Pads.slow   <- max(0, Pads.slow)
    Pads.fast   <- max(0, Pads.fast)

    D           <- 1/tau

    # rate expressions [M/min]
    Fe.term     <- ifelse(Fe.ini<1e-10, 0, Fe.ini^(1-n) * Fe^n)
    R           <- kFe   * S^m * Fe.term
    RSads       <- kSads * S   * Fe.term
    RSdes       <- kSdes * Sads
    RPads       <- kPads * P   * Fe.term
    RPdes.fast  <- kPdes.fast  * Pads.fast
    RPdes.slow  <- kPdes.slow  * Pads.slow
    Rligex.fast <- kligex.fast^y * Pads.fast * S^y
    Rligex.slow <- kligex.slow^y * Pads.slow * S^y
    Rstoi.fast  <- ifelse(Fe<1e-10, 0, R * Pads.fast / Fe) * Pstoi
    Rstoi.slow  <- ifelse(Fe<1e-10, 0, R * Pads.slow / Fe) * Pstoi
    Sinflow     <- D * Sin
    Soutflow    <- D * S
    Poutflow    <- D * P

    # Time-derivatives:
    dFe.dt        <- ( - R )
    dS.dt         <- ( - 3/2*R + Sinflow - Soutflow - RSads + RSdes 
                       - Rligex.fast - Rligex.slow )
    dSads.dt      <- ( RSads - RSdes + Rligex.fast + Rligex.slow )
    dP.dt         <- ( - Poutflow - RPads 
                       + RPdes.fast  + RPdes.slow 
                       + Rligex.fast + Rligex.slow 
                       + Rstoi.fast  + Rstoi.slow )
    dPads.fast.dt <- ( RPads * x.fast 
                       - RPdes.fast - Rligex.fast - Rstoi.fast )
    dPads.slow.dt <- ( RPads * (1-x.fast) 
                       - RPdes.slow - Rligex.slow - Rstoi.slow )

    list(c(dFe.dt, dS.dt, dSads.dt, dP.dt, dPads.fast.dt, dPads.slow.dt),

         # process rates:
         R.FeOOH      = R,
         R.Pads       = RPads,
         R.Pdes.slow  = RPdes.slow,
         R.Pdes.fast  = RPdes.fast,
         R.Pdes       = RPdes.slow + RPdes.fast,
         R.Pstoi.slow = Rstoi.slow,
         R.Pstoi.fast = Rstoi.fast,
         R.Pstoi      = Rstoi.slow + Rstoi.fast,
         R.ligex.slow = Rligex.slow,
         R.ligex.fast = Rligex.fast,
         R.ligex      = Rligex.fast + Rligex.slow,
         R.Sads       = RSads,
         R.Sdes       = RSdes,
         R.Snetinput  = Sinflow - Soutflow
         
    )
  })
}
