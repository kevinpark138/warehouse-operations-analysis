# Open Warehouse.Rproj first. Run this script from the project root.
if (!requireNamespace("ggplot2", quietly=TRUE)) {
  local_lib <- file.path(getwd(), ".Rlib")
  dir.create(local_lib, showWarnings=FALSE)
  .libPaths(c(local_lib,.libPaths()))
  if (!requireNamespace("ggplot2", quietly=TRUE))
    install.packages("ggplot2",lib=local_lib,repos="https://cloud.r-project.org")
}
dir.create("results", showWarnings=FALSE)
source("01_simulate.R")
source("02_analysis.R")
source("03_charts.R")
writeLines(c(R.version.string,paste("ggplot2",packageVersion("ggplot2"))),"results/versions.txt")
message("Finished. Open results/scorecard.csv and the PNG charts.")
