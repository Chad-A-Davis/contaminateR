# SAMBA Shiny research companion

1. Extract the ZIP and open app.R in RStudio.
2. Install dependencies: `install.packages(c("shiny", "bslib", "ggplot2"))`.
3. Install the same SAMBA package/version used in your original study.
4. Click Run App (or run `shiny::runApp("path/to/SAMBA_Shiny")`).

Overview and Study results can be browsed without SAMBA. Interactive fitting requires it. The original generation and fitting functions are copied unchanged. The batch runner is deliberately not sourced; the app runs a single selected condition in memory. The original grid is retained. Sliders allow intermediate conditions and the interactive replication limit is 50. Results are conditional on valid fits; failures are counted separately. One replication does not produce Monte Carlo metrics. The supplied fitting function may not flag every convergence issue, particularly naive GLM warnings; this draft preserves its status definitions.

To insert actual study plots, save PNG files in www/figures/ with names relative_bias.png, rmse.png, coverage.png, fit_failures.png, then restart the app. Edit captions in app.R. The full design PDF is included under www/.

This is an unexecuted draft: R is not installed in the creation environment. Test locally with one replication before larger runs. Model calls and their extraction conventions are inherited from the supplied scripts.
