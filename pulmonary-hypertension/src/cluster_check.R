# Verify the two survival comparisons independently with survival::survdiff.
suppressPackageStartupMessages(library(survival))
uk <- rbind(c(21,7,1,0),c(8,29,4,4),c(0,9,7,5),c(0,5,2,23))
fr <- rbind(c(7,1,4,0),c(3,6,10,6),c(1,6,21,6),c(0,1,0,7))
s <- read.csv("results/cluster_switch.csv")
g <- read.csv("results/cluster_rank.csv")
e <- read.csv("results/cluster_extension.csv")
stopifnot(all(s$changed==c(sum(uk)-sum(diag(uk)),sum(fr)-sum(diag(fr)))))
symmetry <- function(x) {
    ab <- x[upper.tri(x)]
    ba <- t(x)[upper.tri(x)]
    n <- ab+ba
    dd <- as.matrix(expand.grid(lapply(n,function(i) 0:i)))
    pr <- apply(sapply(seq_along(n),function(i) dbinom(dd[,i],n[i],.5)),1,prod)
    score <- function(z) rowSums(sweep(sweep(2*z,2,n,"-")^2,2,pmax(1,n),"/"))
    sum(pr[score(dd) >= score(matrix(ab,nrow=1))-1e-10])
}
calc <- function(t1,t2,left,right,later) {
    event1 <- c(t1,if (later && left==5) 3.75)
    event2 <- c(t2,if (later && left==7) 3.75)
    censor2 <- c(if (later && left==7) rep(3.35,4))
    a <- c(event1,rep(4,left-(length(event1)-length(t1))))
    b <- c(event2,censor2,rep(4,right-length(censor2)-(length(event2)-length(t2))))
    group <- c(rep("A",length(a)),rep("B",length(b)))
    tm <- c(a,b)
    status <- as.integer(tm<4 & tm!=3.35)
    x <- survdiff(Surv(tm,status)~group)
    pchisq(x$chisq,1,lower.tail=FALSE)
}
p <- t(sapply(c(FALSE,TRUE),function(u)c(calc(c(.5,1.15,1.6),c(.8,.8,1.36,1.76,1.93),5,53,u),
             calc(2.68,c(.35,.55,.91,1.10,1.28,1.45,1.67,1.87,2.1,2.31,2.48,2.6,2.80,2.9),7,7,u))))
z <- data.frame(panel=c("C","D"),sym_p=c(symmetry(uk),symmetry(fr)),within_p=p[1,],extended_p=p[2,])
stopifnot(max(abs(z$sym_p-s$p_symmetry))<1e-9,
          max(abs(z$within_p-g$example_p))<1e-9,
          max(abs(z$extended_p-e$p))<1e-9)
write.csv(z,"results/cluster_check.csv",row.names=FALSE)
