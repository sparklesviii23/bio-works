# Independent checks on the two published sets of moments.
d <- read.csv("results/met_walk.csv")
z <- read.csv("results/met_moments.csv")
r <- read.csv("results/met_retention.csv")
w <- c(1,-1,1,-1)/2
out <- data.frame()
for (i in seq_len(nrow(z))) {
  q <- z[i,]
  j <- match(q$arm,d$arm)
  m <- q$n-2
  common <- q$common_mean+rep(c(1,-1)*sqrt(q$common_ss/m),m/2)
  a <- c(common,q$a_extra_low,q$a_extra_high)
  b <- c(common,q$b_extra_low,q$b_extra_high)
  err <- max(abs(c(mean(a),sd(a),mean(b),sd(b))-unlist(d[j,c("primary","primary_sd","secondary","secondary_sd")])))
  stopifnot(err < 1e-6, sum(a!=b)==2)
  out <- rbind(out,data.frame(check="Replacement",label=j,share=0,error=err))
}
for (src in c("primary","secondary")) {
  mu <- d[[src]]
  s <- d[[paste0(src,"_sd")]]
  for (h in unique(r$share)) {
    t <- r[r$share==h & r$contrast=="drug_main" & r$source==src,]
    deltas <- numeric()
    for (sign in c(1,-1)) {
      p <- data.frame()
      for (j in 1:4) {
        N <- d$allocated[j]
        n <- d$primary_n[j]
        a <- as.numeric(scale(1:n))
        keep <- d$baseline_sd[j]*sqrt(h*(N-1)/(n-1))
        value <- function(k) {
          walk <- c(k+keep*a,rep((N*d$baseline[j]-n*k)/(N-n),N-n))
          sd(walk)-d$baseline_sd[j]
        }
        m <- d$baseline[j]
        if (h<1) m <- uniroot(value,sort(c(m,m-sign(w[j])*300)),tol=1e-11)$root
        stopifnot(abs(value(m))<1e-8)
        p <- rbind(p,data.frame(arm=j,base=m+keep*a,week=mu[j]+sign*s[j]*a))
      }
      fit <- lm(week~0+factor(arm)+base,p)
      deltas <- c(deltas, sum(w*coef(fit)[1:4]))
    }
    err <- max(abs(sort(deltas)-c(t$low,t$high)))
    stopifnot(err<1e-5)
    out <- rbind(out,data.frame(check="Adjusted",label=src,share=h,error=err))
  }
}
write.csv(out,"results/met_check.csv",row.names=FALSE)
