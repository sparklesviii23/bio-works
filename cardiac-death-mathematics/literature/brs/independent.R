# R base only. Tests arithmetic agreement, not manual extraction or exchangeability.
x <- read.csv('intervals.csv')
for(i in which(x$unit=='person')){
  a <- x[i,]
  ci <- suppressWarnings(prop.test(a$k,a$n,correct=FALSE)$conf.int)
  stopifnot(max(abs(ci-c(a$wilson95_low,a$wilson95_high)))<1e-7)
}
y <- read.csv('contrasts.csv')
for(i in seq_len(nrow(y))){
  a <- x[match(c(y$first[i],y$second[i]),x$claim),]
  p <- fisher.test(cbind(a$k,a$n-a$k))$p.value
  stopifnot(abs(p-y$fisher_two_sided[i])<1e-7)
}
d <- read.csv('paired_moments.csv')
for(i in seq_len(nrow(d))){
  v <- d[i,]
  # Check positive semidefinite covariance and variance of sum by matrix algebra.
  s <- c(v$sd_AT,v$sd_ARI)
  mat <- outer(s,s)*matrix(c(1,v$r_AT_ARI,v$r_AT_ARI,1),2)
  stopifnot(min(eigen(mat)$values)>0,abs(sqrt(sum(mat))-v$sd_RT)<1e-5,
            abs(sum(mat[1,]) / (v$sd_AT*v$sd_RT)-v$r_AT_RT)<1e-6)
}
z <- do.call(rbind,lapply(c("AT","RT","ARI"),function(name) {
  g <- d[d$group=="change",]
  h <- qt(.975,g$n-1)*g[[paste0('sd_',name)]]/sqrt(g$n)
  data.frame(source=g$source,n=g$n,measure=name,mean_change_ms=g[[name]],
             lower=g[[name]]-h,upper=g[[name]]+h)
}))
write.csv(z,'paired_intervals.csv',row.names=FALSE)
cat(R.version.string,'\n',sum(x$unit=='person'),'Wilson intervals,',nrow(y),'Fisher tests,',
    nrow(d),'covariance identities passed.\n')
