# Cross-check all completed tables by two-sided Fisher tests
check <- function(i,j) {
    d <- outer(i,j,"-")
    p <- outer(i,j,Vectorize(function(a,b) fisher.test(matrix(c(a,70-a,b,70-b),2))$p.value))
    c(range(d),sum(d<=0),max(p))
}
x <- check(49:50,27:28)
y <- check(26:49,19:28)
stopifnot(all(x[1:3]==c(21,23,0)),abs(x[4]-.00062510179)<1e-9,all(abs(y-c(-2,30,6,1))<1e-9))
print(rbind(x,y))
