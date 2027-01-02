# Cross-tabulate independent draws from event counts and time, including ties.
calc <- function(t) {
    m <- outer(c(6569,749,44)/7362,t/sum(t))
    rank <- function(x) sum(m*(1+sign(outer(x,x,"-")))/2)
    a <- rank(1:3)
    b <- rank(c(1,2,2))
    stopifnot(abs(rank(c(1,1,1))-.5)<1e-12)
    c(a,b,(b-.5)/(a-.5),a-b)
}
t <- c(5409,249,8)
v <- calc(t)
s <- apply(expand.grid(rep(list(c(-.5,.5)),3)),1,function(z)calc(t+z))
print(v)
print(apply(s,1,range))
stopifnot(abs(v[1]-.53123801036)<1e-10,abs(v[2]-.53117850866)<1e-10,min(s[3,])>.9979)
