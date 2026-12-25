# Fictional sites. Each row represents one eight-hour team shift.
set.seed(3010)
d <- expand.grid(site = c("A","B","C"), shift = c("Day","Evening","Night"),
                 date = as.Date("2026-01-01") + 0:179, stringsAsFactors = FALSE)
n <- nrow(d)
d$id <- sprintf("S%04d", seq_len(n))
site <- match(d$site, c("A","B","C"))
shift <- match(d$shift, c("Day","Evening","Night"))
d$workers <- sample(32:54, n, replace = TRUE)
d$hours <- 8
d$wage <- c(20,21,23)[shift]
d$complex_pct <- sample(10:60, n, replace = TRUE)
# Complex orders slow processing and raise risk. Pace varies independently too.
pace <- rnorm(n, 0, 1.6)
speed <- 26 + c(-1,0,1)[site] + c(0.4,0,-0.4)[shift] -
  0.12 * (d$complex_pct - 35) + pace
d$packages <- round(speed * d$workers * d$hours)
risk <- plogis(-4.1 + 0.022 * (d$complex_pct - 35) + 0.09 * pace +
               c(-0.08,0,0.08)[site] + c(0,0.12,0.32)[shift] + rnorm(n,0,0.16))
d$defects <- rbinom(n, d$packages, risk)
# Add known reporting faults so cleaning can be audited.
ix <- sample.int(n, 40)
d$packages[ix[1:15]] <- NA
d$defects[ix[16:30]] <- NA
d$workers[ix[31:35]] <- 0
d$defects[ix[36:40]] <- d$packages[ix[36:40]] + 1
raw <- rbind(d, d[sample(setdiff(seq_len(n), ix), 12), ])
write.csv(raw, "shifts.csv", row.names = FALSE)
