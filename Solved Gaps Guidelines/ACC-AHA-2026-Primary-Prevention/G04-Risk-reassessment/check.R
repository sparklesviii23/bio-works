# Independent solution of the backward differential equation by fourth-order Runge-Kutta
tmean <- c(10.3,2.9,2.3)
p <- rbind(c(.960,0,.026,.010),c(.893,.079,.019,.007),c(.860,.107,.021,.006))
w <- c(273.89+153.51,90.16,61.46)
run <- function(mode) {
    extra <- c(0,0,0)
    z <- p
    if(mode=="normalize") z <- p/rowSums(p)
    if(mode=="direct") extra <- 1-rowSums(p)
    f <- function(x) (z[,1]*c(x[2],x[3],1)+z[,2]*c(0,x[1],x[2])+extra-x)/tmean
    h <- 1/100
    x <- rep(0,3)
    for (i in 1:600) {
       k1 <- f(x)
       k2 <- f(x+h*k1/2)
       k3 <- f(x+h*k2/2)
       k4 <- f(x+h*k3)
       x <- x+h*(k1+2*k2+2*k3+k4)/6
       if(i==200) two <- x
       if(i==300) three <- x
    }
    varied <- c(x[1],three[2],two[3])
    print(rbind(three,varied))
    print(c(weighted.mean(three,w),weighted.mean(varied,w)))
    weighted.mean(varied-three,w)
}
d <- sapply(c("normalize","terminal","direct"),run)
stopifnot(max(abs(d-c(.054989372884,.054238600437,.055437243007)))<1e-10)
print(d)
