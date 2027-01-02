# Construct two attainable allocations per marker subset, by nesting and cyclic shifts.
# MESA Table 3, in order hsCRP, ABI, family, Lp(a), ApoB and menopause.
event <- c(38,2,24,19,15,6)
other <- c(1318,35,749,562,595,277)
counts <- function(v,n) {
    nested <- unique(unlist(lapply(v,seq_len)))
    spread <- unique((seq_len(sum(v))-1)%%n)
    c(length(nested),length(spread))
}
d <- read.csv("markers.csv",check.names=FALSE)
keys <- c("hsCRP","ABI","family","Lp(a)","ApoB","menopause")
for (i in seq_len(nrow(d))) {
    g <- match(strsplit(d$rule[i]," + ",fixed=TRUE)[[1]],keys)
    tp <- counts(event[g],66)
    fp <- counts(other[g],2959)
    t <- d$utility_threshold_percent[i]/100
    bounds <- 1000*(tp-rev(fp)*t/(1-t))/6098
    stopifnot(all(c(tp,fp)==as.numeric(d[i,3:6])),max(abs(bounds-as.numeric(d[i,7:8])))<1e-10)
}
stopifnot(nrow(d)==252,length(unique(d$rule))==63)
print(table(d$utility_threshold_percent,d$interval))
