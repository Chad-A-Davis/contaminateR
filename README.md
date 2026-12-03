# contaminateR

## Overview

Missed diagnoses can affect the estimated association between a predictor and disease. We use simulated data to compare three correction methods from the R package SAMBA with a standard logistic regression fitted to recorded disease status. Because we know the true association in each simulation, we can measure how well each method recovers it.

Use the Shiny app to browse study figures or run a small simulation with your own settings. The simulation directory contains the design and scripts used in the study. The original package skeleton in `R/` outlines how to study the effect of contamination in numeric predictors on generalized linear models. [Shiny app](shiny%20app/) · [Simulation directory](simulation/) · [Package skeleton](R/)
