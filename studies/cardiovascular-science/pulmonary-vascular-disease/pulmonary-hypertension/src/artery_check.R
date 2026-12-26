# A second parser reads the numeric cells in the original OOXML workbook.
input <- "cache/geo/41467_2023_39934_MOESM7_ESM.xlsx"
cells <- function(sheet) {
    stream <- unz(input, paste0("xl/worksheets/sheet", sheet, ".xml"), open="rb")
    on.exit(close(stream))
    data <- rawToChar(readBin(stream, "raw", n=12000000))
    parts <- strsplit(data, '<c r="', fixed=TRUE)[[1]][-1]
    parts <- parts[grepl("<v>", parts, fixed=TRUE)]
    ids <- sub('".*$', "", parts)
    v <- as.numeric(sub('</v>.*$', "", sub("^.*?<v>", "", parts, perl=TRUE)))
    stopifnot(!anyDuplicated(ids))
    function(col, rows) {
        z <- v[match(paste0(col,rows),ids)]
        stopifnot(all(is.finite(z)))
        z
    }
}
fig <- cells(1)
s9 <- cells(16)
p <- fig("X",42:91)
x <- fig("Y",42:91)
g <- p >= 25
e <- fig("AE",42:87)
p2 <- fig("AD",42:87)
r <- read.csv("results/artery_pressure.csv")
data <- data.frame()
check <- function(name,expected,actual,tolerance=1e-8) {
    stopifnot(length(expected)==1,length(actual)==1,abs(actual-expected)<tolerance)
    data <<- rbind(data,data.frame(test=name,reference=expected,observed=actual,error=abs(actual-expected)))
}
for (k in seq_len(nrow(r))) {
    z <- if(r$field[k]=="strain") p2 else p
    v <- if(r$field[k]=="strain") e else x
    a <- if(r$cut[k]==25) z>=25 else z>20
    mask <- switch(r$subset[k],low=!a,high=a,all=rep(TRUE,length(a)))
    test <- cor.test(z[mask],v[mask],method="spearman",exact=FALSE)
    check(paste0("rho",k),r$rho[k],as.numeric(test$estimate))
    check(paste0("p",k),r$p[k],test$p.value)
}
A <- s9("Y",5:9)
T1 <- s9("Z",5:9)
B <- s9("AA",5:8)
T2 <- s9("AB",5:8)
d <- list(T1-A,T2-B,B-A[1:4],T2-B-(T1-A)[1:4],T2-A[1:4],T2-T1[1:4])
y <- read.csv("results/artery_exvivo.csv")
for (i in seq_along(d)) {
    check(paste0("paired_t_",i),y$p[i],t.test(d[[i]])$p.value)
    check(paste0("paired_mean_",i),y$mean[i],mean(d[[i]]))
}
z <- s9("L",5:329)
u <- s9("M",5:329)
v <- s9("N",5:329)
earliest <- which.min(abs(z-min(A)))
w <- subset(read.csv("results/artery_window.csv"),group=="control")
check("earliest",w$upper_value,u[earliest]+4*v[earliest])
stopifnot(abs(z[earliest]-min(A))<1e-10,all((u+4*v)[1:(earliest+2)]<1))
check("first_grid",w$first_grid,z[min(which(u+4*v>=1))])
z <- fig("L",44:368)
sc <- read.csv("results/artery_stress.csv")
for(i in 1:4) {
    y <- fig(LETTERS[i+1],44:368)
    u <- fig(LETTERS[i+12],44:368)
    b <- coef(lm(y~poly(z,6,raw=TRUE)))
    fit <- as.vector(outer(z,0:5,"^") %*% ((1:6)*b[2:7]))/1000
    check(paste0("slope_",i),sc$max_abs_gap[i],max(abs(fit-u)))
}
rownames(data) <- NULL
write.csv(data,"results/artery_r.csv",row.names=FALSE)

