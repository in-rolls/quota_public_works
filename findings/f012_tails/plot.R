out <- "findings/f012_tails/results"
x <- read.csv(file.path(out,"tails.csv"))
x <- subset(x,measure=="included")
z <- read.csv(file.path(out,"sensitivity.csv"))
k <- c("table","outcome","phase","subgroup")
x <- merge(x,subset(z,rule=="cap99",select=c(table,outcome,phase,subgroup,shift_se)),by=k)
stopifnot(nrow(x)==108, !anyDuplicated(x[k]))
png(file.path(out,"concentration.png"),width=1250,height=790,res=130)
par(mar=c(4.8,5,4.6,1.5),las=1,fg="#374151",col.axis="#374151",col.lab="#24354a")
colors <- c("#2e6c95","#00876c","#c04d22")
plot(x$top_share*100,abs(x$shift_se),type="n",xlim=c(0,max(x$top_share)*107),
     ylim=c(0,max(abs(x$shift_se))*1.09),xlab="Share of the raw outcome in the largest 1% of included observations (%)",
     ylab="",bty="l")
abline(h=axTicks(2),col="#e5e7eb")
points(x$top_share*100,abs(x$shift_se),pch=21,bg=colors[x$table-3],col="white",cex=1.3)
title("How far does the estimate move after capping the top 1%?",adj=0,line=2.3)
mtext("Absolute change in units of the original standard error",side=3,adj=0,line=.5)
legend("topleft",legend=c("Employment","Project counts","Projects per lakh"),pch=19,col=colors,bty="n",cex=.85)
invisible(dev.off())
