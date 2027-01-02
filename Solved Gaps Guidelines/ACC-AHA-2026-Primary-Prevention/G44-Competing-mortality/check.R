library(foreign)
library(survival)
read_cycle <- function(i) {
    y <- 1999 + 2*i
    suffix <- c("", "_B","_C","_D","_E")[i+1]
    read <- function(k) read.xport(paste0("local/",k,suffix,".xpt"))
    a <- read("DEMO")
    b <- read("MCQ")
    c <- read.fwf(sprintf("local/NHANES_%d_%d_MORT_2019_PUBLIC.dat",y,y+1),
                  widths=c(5,-9,1,1,3,-26,3),na.strings=".",strip.white=TRUE,
                  col.names=c("SEQN","ok","dead","cause","month"))
    a$w <- if (i<2) a$WTMEC4YR*.4 else a$WTMEC2YR*.2
    z <- merge(merge(a[,c("SEQN","RIDAGEYR","RIDSTATR","w")],b[,c("SEQN",paste0("MCQ160",LETTERS[2:6]))]),c)
    z <- subset(z, RIDSTATR==2 & RIDAGEYR>=65 & w>0 & ok==1 & MCQ160B==2 & MCQ160C==2 & MCQ160D==2 & MCQ160E==2 & MCQ160F==2)
    z$status <- factor(ifelse(z$dead==0,0,ifelse(z$cause %in% c(1,5),1,2)))
    z
}
d <- do.call(rbind,lapply(0:4,read_cycle))
stopifnot(nrow(d)==4463)
for (lo in c(65,70,75,80,0)) {
    e <- subset(d, RIDAGEYR>=lo & (lo==0 | lo==80 | RIDAGEYR<lo+5))
    aj <- summary(survfit(Surv(month,status)~1,e,weights=w),times=120)$pstate[1,2]
    km <- 1-summary(survfit(Surv(month,status=="1")~1,e,weights=w),times=120)$surv
    print(c(lo,nrow(e),100*aj,100*km,100*(km-aj)))
}
