# Independent implementation with base R
for (a in list(c(11,9,-2.18344,3.73702),c(14,12,-2.44261,4.20566))) {
    l <- binom.test(a[1],521,conf.level=.9875)$conf.int
    r <- binom.test(a[2],639,conf.level=.9875)$conf.int
    stopifnot(max(abs(100*(l-rev(r))-a[3:4]))<1e-5)
}
u <- outer(14:25/521,12:21/639,"-")*100
stopifnot(length(u)==120,abs(min(u)+.599245)<1e-5,abs(max(u)-2.92053)<1e-5)
print(range(u))
