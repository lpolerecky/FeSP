# FeSP model

**FeSP** is a simple model for predicting the release of adsorbed phosphate accompanying the reaction of lepidocrocite (gamma-FeOOH) with dissolved sulfide. It is described in a manuscript authored by Mingkai Ma, Lubos Polerecky and Thilo Behrends, which is currently in preparation.

## Contents of this repository

- `FeSP_Rscript.R`: An R-script for running the model from a command-line.
- `FeSP_ShinyApp.R`: An R-script for running the FeSP model as a Shiny app.

- `data/`: Folder with experimental data.
- `fnc/`: Folder with functions required to run the model.
- `parms/`: Folder with files defining model parameters.
- `examples/`: Folder with images showing examples of model output.

## Prerequisites

You will need *R* and *Rstudio* to run the FeSP model. Additionally, several *R* packages are required, including *deSolve*, *readr*, *tidyr*, *ggplot2*, *patchwork*, *shiny*, *shinyWidgets*, *shinyAce*, *here*, *dplyr*, and any dependencies.

## Running the model

1. Open `FeSP_Rscript.R` or `FeSP_ShinyApp.R` in *Rstudio*.

2. Adjust couple of run-time settings (e.g., input or output folders), as instructed in the code.

3. Run the scripts by clicking on the "Run" or "Run App" button.

## Examples of the model output

### Command-line

<p align="center">
  <img width="400" src="examples/7373_cli.png">
</p>

### Shiny app

<p align="center">
  <img width="600" src="examples/7373_shiny.png">
</p>


## Support

Please contact the authors for any queries or issues:

Lubos Polerecky, Mingkai Ma & Thilo Behrends, Utrecht University
