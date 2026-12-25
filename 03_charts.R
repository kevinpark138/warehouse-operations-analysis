library(ggplot2)
ink <- "#17314A"
teal <- "#087A70"
rust <- "#B24625"
style <- theme_minimal(base_size=13) +
  theme(panel.grid.minor=element_blank(), text=element_text(colour=ink),
        axis.text=element_text(colour=ink),plot.title=element_text(face="bold"),
        plot.margin=margin(16,20,12,14),legend.position="bottom")
p <- ggplot(cells,aes(per_hour,defect_pct,colour=sub(".* ","",group))) +
  geom_vline(xintercept=25,linetype=2,colour="grey45") +
  geom_hline(yintercept=2,linetype=2,colour="grey45") +
  geom_point(size=4) + geom_text(aes(label=substr(group,1,1)),nudge_y=.065,fontface="bold") +
  scale_colour_manual(values=c(Day=teal,Evening=ink,Night=rust)) +
  scale_y_continuous(limits=c(1.45,2.65)) +
  labs(title="Night shifts exceed the defect target at all three sites",
       subtitle="Each dot pools one shift type at site A, B or C. The lower right meets both targets.",
       x="Packages per labor hour",y="Defective packages (%)",colour=NULL) + style
ggsave("results/operations.png",p,width=9,height=4.6,dpi=160,bg="white")
s <- data.frame(slopes,model=c("Raw","Adjusted"))
p <- ggplot(s,aes(slope,model,colour=model)) +
  geom_vline(xintercept=0,linetype=2,colour="grey50") +
  geom_segment(aes(x=lower,xend=upper,yend=model),linewidth=1.5) +
  geom_point(size=4) + geom_text(aes(label=sprintf("%+.3f",slope)),nudge_y=.21,fontface="bold") +
  scale_x_continuous(limits=c(-.16,.26)) +
  scale_colour_manual(values=c(Raw=teal,Adjusted=rust)) +
  labs(title="The estimated association changes direction",
       subtitle="Points show regression slopes. Lines show 95% confidence intervals.",
       x="Defect rate change in percentage points per extra package per labor hour",y=NULL) +
  style + theme(legend.position="none")
ggsave("results/slopes.png",p,width=9,height=3.4,dpi=160,bg="white")
w$mix <- cut(w$complex_pct,breaks=c(9,25,44,60),labels=c("10-25% complex","26-44% complex","45-60% complex"))
p <- ggplot(w,aes(productivity,defect_pct)) +
  geom_point(alpha=.23,size=1.1,colour=teal) +
  geom_smooth(method="lm",formula=y~x,se=FALSE,colour=rust) +
  facet_wrap(~mix) + style +
  labs(title="Compare shifts with similar order mixes",
       subtitle="Each point is one simulated shift. Lines fit separate trends within each band.",
       x="Packages per labor hour",y="Defective packages (%)")
ggsave("results/mix.png",p,width=9,height=4.1,dpi=160,bg="white")
