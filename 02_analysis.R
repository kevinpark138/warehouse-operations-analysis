# Read a snapshot, classify exclusions and preserve the rejected records.
raw <- read.csv("shifts.csv", stringsAsFactors = FALSE)
reason <- rep("keep", nrow(raw))
reason[!complete.cases(raw)] <- "missing"
reason[which(raw$workers <= 0 | raw$hours <= 0 | raw$packages <= 0 |
             raw$defects < 0 | raw$defects > raw$packages)] <- "invalid"
reason[duplicated(raw)] <- "duplicate"
write.csv(data.frame(raw,reason)[reason != "keep",], "results/exclusions.csv", row.names=FALSE)
w <- raw[reason == "keep",]
stopifnot(!anyDuplicated(w$id), all(complete.cases(w)))
add_metrics <- function(x) {
  x$labor_hours <- x$workers * x$hours
  x$payroll <- x$labor_hours * x$wage
  x$productivity <- x$packages / x$labor_hours
  x$defect_pct <- 100 * x$defects / x$packages
  x$cost_per_good <- x$payroll / (x$packages - x$defects)
  x$met <- x$productivity >= 25 & x$defect_pct < 2
  x
}
w <- add_metrics(w)
write.csv(w, "results/clean_shifts.csv", row.names=FALSE)
# Pool the numerators and denominators so large shifts count appropriately.
score <- function(x) data.frame(shifts=nrow(x), packages=sum(x$packages),
  defects=sum(x$defects), per_hour=sum(x$packages)/sum(x$labor_hours),
  defect_pct=100*sum(x$defects)/sum(x$packages),
  good_per_hour=sum(x$packages-x$defects)/sum(x$labor_hours),
  cost_per_good=sum(x$payroll)/sum(x$packages-x$defects),
  met_pct=100*mean(x$met))
groups <- function(x,key) {
  sets <- split(x,key)
  data.frame(group=names(sets), do.call(rbind,lapply(sets,score)),row.names=NULL)
}
by_shift <- groups(w,w$shift)
by_site <- groups(w,w$site)
cells <- groups(w,paste(w$site,w$shift))
summary_table <- rbind(data.frame(group="All",score(w)),by_shift,by_site,cells)
write.csv(summary_table,"results/scorecard.csv",row.names=FALSE)
# Estimate the change in percentage points per extra package per labor hour.
# Each shift has equal weight. Standard errors use independent-shift OLS.
estimate <- function(model) {
  limits <- confint(model,"productivity")
  c(slope=unname(coef(model)["productivity"]), lower=limits[1], upper=limits[2])
}
simple <- lm(defect_pct ~ productivity,data=w)
adjusted <- lm(defect_pct ~ productivity + complex_pct + site + shift,data=w)
slopes <- rbind(Raw=estimate(simple),Adjusted=estimate(adjusted))
write.csv(data.frame(model=rownames(slopes),slopes),"results/models.csv",row.names=FALSE)
print(table(reason))
print(round(slopes,4))
print(summary_table)
stopifnot(nrow(raw)==1632,nrow(w)==1580,sum(by_shift$packages)==sum(w$packages),
          sum(by_site$defects)==sum(w$defects),all(is.finite(w$cost_per_good)),
          sum(reason=="missing")==30,sum(reason=="duplicate")==12,
          sum(reason=="invalid")==10)

