# Rebuild the conditional distribution with base R and published arm counts.
id <- c(1L,3L,4L,5L,8L,14L,18L,20L)
n0 <- c(40,65,102,25,60,133,108,126)
n1 <- c(41,65,101,46,118,134,112,254)
y0 <- c(8,1,4,0,0,7,11,3)
y1 <- c(0,1,1,1,1,0,9,2)
dx <- c(-392,-128,-335,(-17.6+98.4)/2-48,(-221*55-194*63)/118-49,-172.7,-84,-214)
m <- y0+y1
g <- do.call(expand.grid,lapply(m,function(n) 0:n))
a <- as.matrix(g[rowSums(g)==sum(y1),])
stopifnot(nrow(a)==18273)
w <- sapply(seq_along(m),function(j) dhyper(a[,j],n1[j],n0[j],m[j]))
w <- apply(w,1,prod)
w <- w/sum(w)
d <- sweep(a,2,y1)
score <- function(x) {
    t <- drop(d%*%round(11800*x))/(11800*100)
    tail <- min(1,2*sum(w[t>=0]),2*sum(w[t<=0]))
    p <- function(h) {
        v <- w*exp(h*t-max(h*t))
        v/sum(v)
    }
    zero <- function(h) uniroot(h,c(-20,20),tol=1e-12)$root
    data.frame(p=tail,
      beta=zero(function(h) sum(p(h)*t)),
      lower=zero(function(h) sum(p(h)[t>=0])-.025),
      upper=zero(function(h) sum(p(h)[t<=0])-.025))
}
s <- c(392309,-361613,-392309,-392309,-392309,392309,-392309,-358925)
stopifnot(all(abs(s/11800)<=392309/11800))
b <- dx;b[1] <- -152
c1 <- dx;c1[1] <- -184;c1[7] <- -4477/20
v <- rbind(score(dx),score(b),score(dx+s/11800),score(c1))
v$test <- c("reference","S3 sign","radius","two-trial change")
r <- read.csv("results/trial_conditional.csv")[1:2,]
q <- read.csv("results/trial_radius.csv")
stopifnot(max(abs(r$p-v$p[1:2]))<1e-9,
  max(abs(r$effect_per_100-v$beta[1:2]))<1e-8,
  max(abs(r$lower-v$lower[1:2]))<1e-8,
  max(abs(r$upper-v$upper[1:2]))<1e-8,
  abs(v$p[3]-q$p_attained)<1e-10,v$p[4]==1)
write.csv(v,"results/trial_R.csv",row.names=FALSE)

