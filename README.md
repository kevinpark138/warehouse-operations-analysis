# Warehouse productivity and quality | R case study
**Kevin Park · Simulated data · R and ggplot2**

Should managers raise throughput targets? I compared output, defects and direct labor expense across three fictional fulfillment sites. The central lesson is how order mix can distort comparisons.

![Performance across nine site and shift groups](results/operations.png)

## Results
Of 1,632 input rows, 1,580 shifts remained after excluding 12 exact duplicates, 30 incomplete rows and 10 invalid records. They cover 14,202,386 packages over 180 days. Only 41.7% of shifts met both study targets (at least 25 packages per labor hour and under 2% defective).

| Shift | Packages / labor hour | Defects | Labor / good package | Both targets |
| --- | ---: | ---: | ---: | ---: |
| Day | 26.37 | 1.73% | $0.772 | 51.5% |
| Evening | 26.18 | 1.99% | $0.819 | 41.2% |
| Night | 25.65 | 2.36% | $0.918 | 32.3% |

Night wages are higher by design. Comparing cost alone would mix the wage premium with processing performance. See [the full scorecard](results/scorecard.csv).

![Mix bands](results/mix.png)
![Regression estimates](results/slopes.png)

A raw regression estimates a **0.090 percentage point decrease** in defect rate per extra package per labor hour. Comparing shifts at the same modeled order complexity, site and shift type gives a **0.192 percentage point increase**. More complex work tends to be slower and more error-prone in this simulation, masking the positive association within similar work. See [model output](results/models.csv).

**Decision:** Test a brief verification step on complex night orders before changing targets. Randomize comparable shifts within site and week, track defects per 1,000 packages, and monitor good packages per labor hour and paid labor costs. Check sample size and select tolerances in advance. No intervention or savings were measured.

## Reproduce
1. Clone this repository, or select Code > Download ZIP on GitHub and extract it. Open Warehouse.Rproj in RStudio. Use a fresh session.
2. Run `source("run.R")` in the console. First run needs internet if ggplot2 is absent. It installs missing chart dependencies in a project-local .Rlib folder.
3. Check the console for Finished. The three scripts regenerate shifts.csv and the results folder, replacing generated files. Keep personal datasets elsewhere. The narrative and standalone report describe the bundled seed only.
4. Open Warehouse_Report.html in a browser. For a quick audit, compare results/exclusions.csv with shifts.csv using id. Duplicate exclusions share an ID with a retained row.

## Data and methods
- 01_simulate.R uses seed 3010. Each date has three site codes and three shifts per site. id identifies the original shift. workers is team size, hours is hours per worker, wage is hourly dollars. complex_pct is the percent of orders with complex handling. packages counts processed units and defects counts defective units.
- The generator deliberately links workload complexity, pace and error risk. Shift premiums, site differences and quality risk are assumptions. Random reporting faults test cleanup. Real missingness could be systematic. No employer data or individual performance records were used.
- 02_analysis.R computes labor hours = workers x hours, payroll = hours of labor x wage, good units = packages minus defects. Group rates use pooled counts. Cost excludes rework, overhead and benefits. Each shift counts once in the target attainment percentage.
- Ordinary least squares uses one observation per retained shift. The adjusted specification includes productivity, complexity percentage and categorical site and shift indicators. Intervals use conventional model errors. Real repeated shifts may require clustered errors and nonlinear terms. Associations describe this simulation only.
- 03_charts.R creates the three figures. results/versions.txt records software versions. Checks cover row counts, unique IDs, missing data, finite costs and reconciled totals.

## Project history
Expanded from a ten-day warehouse coding exercise with AI assistance for simulation, scripting, and documentation.
