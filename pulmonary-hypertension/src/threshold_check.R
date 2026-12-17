d <- read.csv("results/transition_synthetic.csv")
check <- function(z) {
  pre <- z$synthetic_before
  post <- z$synthetic_after
  old <- post >= 3
  low <- pre <= 2
  q <- function(x) quantile(x, c(.25,.5,.75), type=7, names=FALSE)
  test <- function(x,y,p=FALSE) wilcox.test(x,y,paired=p,exact=FALSE,correct=TRUE)$p.value
  out <- data.frame(endpoint=z$endpoint[1], n=sum(low), k=sum(low & post > 2),
                    baseline=test(pre[!old],pre[old]),
                    persistent=test(post[!old],pre[!old],TRUE),
                    changed=test(post[old],pre[old],TRUE),
                    repeat_test=test(post[!old],post[old]))
  stopifnot(sum(old)==50, all(pre<3), max(abs(c(q(pre[!old]),q(post[!old]),q(pre[old]),q(post[old]))-
    c(1.17,1.90,2.28,1.42,1.82,2.41,1.63,1.99,2.41,3.49,3.88,4.72)))<1e-8)
  stopifnot(round(out$baseline,2)==.14,round(out$persistent,2)==.31, max(out$changed,out$repeat_test)<.001)
  out
}
v <- do.call(rbind,lapply(split(d,d$endpoint),check))
stopifnot(v["high","k"]==88,v["high","n"]==89,v["low","k"]==25,v["low","n"]==102)
write.csv(v,"results/transition_R.csv",row.names=FALSE, quote=FALSE)
