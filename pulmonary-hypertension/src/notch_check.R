# Verify the synthetic extremizers and the simultaneous Cox witnesses with survival.
suppressPackageStartupMessages(library(survival))
s <- read.csv("results/notch_steps.csv")
q <- read.csv("results/notch_logrank.csv")
w <- read.csv("results/notch_order.csv")
h <- read.csv("results/notch_hazard.csv")
vec <- function(x) as.integer(strsplit(x, " ", fixed=TRUE)[[1]])
frame <- function(time,high,event) data.frame(time=time,high=high,event=event)
last <- frame(401,rep(0:1,c(30,169)),0)
checks <- list()
for(i in seq_len(nrow(q))) {
  row <- q[i,]
  v <- s[s$endpoint==row$endpoint & s$risk==row$risk & s$cap==row$cap &
           s$distribution==row$distribution & s$require_high==row$require_high,]
  stopifnot(nrow(v)==3)
  p <- last
  for(j in 1:3) {
    b <- v[j,]
    if(b$early_high_censors>0) p <- rbind(p,frame(rep(100*j,b$early_high_censors),1,0))
    k <- vec(b$sizes)
    a <- vec(b$low_by_block)
    for(t in seq_along(k)) p <- rbind(p,frame(100*j+t,rep(0:1,c(a[t],k[t]-a[t])),1))
    if(b$late_low_censors>0) p <- rbind(p,frame(rep(100*j+90,b$late_low_censors),0,0))
  }
  stopifnot(nrow(p)==341,sum(p$high)==307)
  z <- survdiff(Surv(time,event)~high,data=p)
  stopifnot(abs(z$chisq-row$z2)<1e-8,abs(z$var[1,1]-row$V)<1e-7,abs(z$exp[1]-z$obs[1]-row$U)<1e-7)
  checks[[i]] <- data.frame(test="logrank",row=i,estimate=z$chisq,p=pchisq(z$chisq,1,lower.tail=FALSE),min=NA,max=NA)
}
for(i in seq_len(nrow(h))) {
  a <- w[w$risk==h$risk[i],]
  v <- strsplit(paste0(a$synthetic_order,collapse=""),"")[[1]]
  events <- if(h$events[i]==102) c("D","L") else c("D","L","T")
  p <- rbind(frame(seq_along(v),as.integer(v!="L"),as.integer(v %in% events)),last)
  z <- coxph(Surv(time,event)~high,data=p,ties="efron", control=coxph.control(eps=1e-11,toler.chol=1e-13))
  u <- exp(as.numeric(coef(z)))
  ci <- as.numeric(exp(confint(z)))
  stopifnot(sum(p$event)==h$events[i],abs(h$estimate[i]-u)<1e-7,ci[2]/ci[1]>=h$min_width_factor[i]-1e-8)
  checks[[nrow(q)+i]] <- data.frame(test="hazard",row=i,estimate=u,p=summary(z)$logtest[3],min=ci[1],max=ci[2])
}
write.csv(do.call(rbind,checks),"results/notch_check.csv",row.names=FALSE)
print(tail(do.call(rbind,checks),4))
