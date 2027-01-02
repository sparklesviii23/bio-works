# Enumerate by total correct and false negatives. The two predictive values
# restrict the range of true positives for each pair before checking sensitivity.
N <- 3344
ok <- function(x,n,k,s) 2*s*x >= (2*k-1)*n & 2*s*x < (2*k+1)*n
calc <- function(s) {
  results <- list()
  for (correct in (1:N)[ok(1:N,N,if(s==100)71 else 713,s)]) {
    errors <- N-correct
    # PPV in [.765,.775) bounds TP by multiples of FP.
    for(fn in 1:(errors-1)) {
      fp <- errors-fn
      tp <- seq.int(floor(153*fp/47),ceiling(155*fp/45))
      tn <- correct-tp
      keep <- tn>0 & ok(tp,tp+fp,77,100) & ok(tn,tn+fn,64,100) &
            ok(tp,tp+fn,.73*s,s) & ok(tn,tn+fp,.69*s,s)
      if(any(keep))results[[length(results)+1]] <- cbind(tp[keep],fp,fn,tn[keep])
    }
  }
  z <- do.call(rbind,results)
  print(apply(z,2,range))
  c(nrow(z),max(z[,2]/z[,1]),min(z[,4]/z[,3]))
}
a <- calc(1000)
b <- calc(100)
print(rbind(a,b))
stopifnot(a[1]==17,b[1]==5796,abs(a[2]-.30224403927)<1e-8,abs(a[3]-1.76074766355)<1e-8)
