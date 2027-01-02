# Independent calculation using linear interpolation of cumulative margins
age1 <- rbind(c(41,9),c(151,20),c(682,46),c(2845,73))
age3 <- rbind(c(36,12),c(112,7),c(484,35),c(2723,79))
age5 <- rbind(c(141,35),c(188,25),c(752,51),c(3624,76))
K <- 0:5359
curves <- function(g) {
    missing <- c(5359,227)-colSums(g)
    a <- rbind(g,missing)
    sapply(0:4,function(i){
       z <- a[append(1:4,5,after=i),]
       approx(c(0,cumsum(z[,1])),c(0,cumsum(z[,2])),xout=K)$y
    })
}
a <- curves(age1)
b <- curves(age3)
c5 <- curves(age5)
wins <- function(x) K[apply(c5,1,min)>apply(x,1,max)+1e-10]
half <- function(x) apply(x,2,function(y) min(K[y>=113.5]))
stopifnot(all(wins(a)==766:2037),length(wins(a))==1272,
          all(wins(b)==729:2466),length(wins(b))==1738,
          all(half(a)==c(1914,1914,1914,1674,2375)),
          all(half(b)==c(2159,2159,2159,1901,2683)),
          all(half(c5)==c(1183,1183,1183,1122,1201)))
print(rbind(half(a),half(b),half(c5)))
for (x in list(a,b,c5)) print(range(x[K==1000,]))
