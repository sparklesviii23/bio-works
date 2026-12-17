# Recalculate the score statistics with base R.
h <- read.csv("results/pvod_histogram.csv")
u <- subset(h, method=="zero")
x <- rep(u$score,u$count)
y <- as.integer(rep(u$group=="PVOD",u$count))
stopifnot(length(y)==97L,sum(y)==37L, sum(x[y==1]<=-3)==1L, sum(x[y==0]<=-3)==57L)
auc <- function(x,y) (sum(rank(x)[y==1])-sum(y)*(sum(y)+1)/2) / prod(table(y))
test <- function(x,y) {
    fit <- glm(y~x)
    p <- fitted(fit)
    groups <- cut(p,breaks=unique(quantile(p,seq(0,1,.1))),include.lowest=TRUE)
    a <- cbind(rowsum(y,groups),rowsum(1-y,groups))
    b <- cbind(rowsum(p,groups),rowsum(1-p,groups))
    chi <- sum((a-b)^2/b)
    data.frame(n=length(y),intercept=unname(coef(fit)[1]),slope=coef(fit)[2],
      invalid=sum(p<0|p>1),negative=sum(b<0),statistic=chi,
      tail=pchisq(chi,nrow(a)-2,lower.tail=FALSE),auc=auc(x,y))
}
r <- rbind(test(x,y),test(c(x,-7),c(y,0)))
v <- read.csv("results/pvod_perturbation.csv")
b <- subset(v,is.na(added_control)|added_control == -7)
stopifnot(all(abs(r$intercept-b$intercept)<1e-8),all(abs(r$slope-b$slope)<1e-8),
  all(abs(r$statistic-b$statistic)<1e-8),all(abs(r$tail-b$nominal_tail)<1e-8),
  r$negative[1]==3L,abs(r$auc[1]-0.977252252252252)<1e-10)
write.csv(r,"results/pvod_R.csv",row.names=FALSE)
