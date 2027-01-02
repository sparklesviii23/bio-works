# Work from possible gestational rather than pregestational counts.
g <- expand.grid(active=17:21,usual=0:9)
g$rd <- 100*(g$active/27-g$usual/28)
g$contrast <- g$rd-100*(16/31-7/26)
g$p <- mapply(function(a,b) fisher.test(matrix(c(a,27-a,b,28-b),2))$p.value,g$active,g$usual)
d <- read.csv("visits.csv")
z <- merge(g,d,by.x=c("active","usual"),by.y=c("GDM_intervention_visits","GDM_control_visits"))
stopifnot(nrow(z)==50,max(abs(z$rd-z$GDM_difference_points))<1e-9,
          max(abs(z$contrast-z$GDM_minus_hypertension_points))<1e-9,
          max(abs(z$p-z$fisher_two_sided))<1e-9)
print(sapply(g,range))
