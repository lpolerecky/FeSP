---
README
Date: 14-Dec-2026

FeSP model

This repository contains the model and data described in the manuscript entitled "Kinetics of the release of adsorbed phosphate accompanying the reaction of lepidocrocite (gamma-FeOOH) with dissolved sulfide", authored by Mingkai Ma, Lubos Polerecky and Thilo Behrends.

Contents

data/: Folder with experimental datasets.
fnc/: Folder with functions required to run the model.
parms/: Folder with files defining model parameters. 
examples/: Folder with images showing examples of model output.

FeSP_Rscript.R: An R-script for running the model from a command-line.
FeSP_ShinyApp.R: An R-script for running the FeSP model as a Shiny app.

Prerequisites

Ensure that you have both *R* and *Rstudio* installed on your device. Additionally, several *R* packages are required, including *deSolve*, *tidyr*, *ggplot2*, *patchwork*, *shiny*, *shinyWidgets*, *shinyAce*, *here*, *dplyr*, and any dependencies. Make sure to install and configure these packages before attempting to run the FeSP model.

Running the Code

1. Open FeSP_Rscript.R or FeSP_ShinyApp.R in Rstudio.
2. Adjust couple of run-time settings, as instructed.
3. Run the scripts by clicking on the "Run" or "Run App" button.

Support

Please contact the authors for any queries or issues:

Lubos Polerecky, Mingkai Ma or Thilo Behrends, Utrecht University
