library(readr)
library(dplyr)
library(tidyr)
library(ggplot2)
library(mgcv)

# all meta data under the folder meta_data
cc = read_csv("meta_data/canopy_coverage_output.csv")

# removing the entries with no site and plot numbers
no_site = cc[1083:1089,]
cc = cc[-(1083:1089), ]

# changing the name format for consistancy
pat = "^Wood(\\d+)_+(\\d+)_(ATT\\d+)(_.+)$"
cc$image_name = sub(pat, "\\3__SITE\\1_PLOT\\2\\4", cc$image_name)

pattern = "^(ATT\\d+)__SITE(\\d+)_PLOT(\\d+)_photoup-(\\d{8})-(\\d{6})(?:\\.[A-Za-z0-9]+)?$"

# extract all information into specific columns
cc = cc %>%
  extract(col = image_name,
          into  = c("ID","Site_number","Plot","Date","Time"),
          regex = pattern,remove=FALSE) %>%
  mutate(Site_number = as.integer(Site_number),
         Plot = as.integer(Plot),
         Date = as.Date(Date,format="%Y%m%d"),
         Time = strptime(Time,format="%H%M%S") |> format("%H:%M:%S")) %>%
  arrange(Site_number,Plot,Date,Time)

# arrange entries
cc = cc %>% arrange(Date,Time)
cc = cc %>% arrange(Site_number,Plot,Date,Time)

# read in more data
siteL = read_csv("meta_data/Site_list.csv")
ashDB = read_csv("meta_data/AshDB_Presence_ByPlot.csv")

vegClass = read_csv("meta_data/NationalVegetationClassByPlot.csv")
DEER = read_csv("meta_data/REGEN_ASHDB_DEER.csv")
survSite = read_csv("meta_data/WOODLANDS_SURVEY_SITES_2022.csv")
survSOIL = read_csv("meta_data/WOODLANDS_SURVEY_SOIL_DATA_2022.csv")
survSOIL = survSOIL[-858,]
survSOIL = survSOIL[-871,]

survTREE = read_csv("meta_data/WOODLANDS_SURVEY_TREE_DATA_2022.csv")

# join data files
cc = cc %>% left_join(siteL,by=c("Site_number"="SITE_NUMBER"))
cc = cc %>% left_join(ashDB,by=c("Site_number"="SITE_NO","Plot"="PLOT_NO"))
cc = cc %>% left_join(survSite,by=c("Site_number"="SITE_NUMBER","SITE_NAME"="SITE_NAME"))
cc = cc %>% left_join(survSOIL,by=c("Site_number"="SITE_NO","Plot"="PLOT_NO","SITE_NAME"="SITE"))
cc = cc %>% left_join(DEER,by=c("Site_number"="SITE_NO","Plot"="PLOT_NO","DAYOFYEAR"="DAYOFYEAR"))

write_csv(cc,"modified_cc_ashDB.csv")

# start analysis
summary(cc)

cc %>% select(where(is.numeric)) %>% summary()

table(cc$ASHDIEBACK.x)
table(cc$ASHDIEBACK.y)

cc = cc %>% mutate(ASHDIEBACK=as.factor(ASHDIEBACK.x))
cc = cc %>% mutate(ASHDIEBACK=as.factor(ASHDIEBACK.y))

# carry out ANOVA to check there is any difference between ash dieback classes
aov_model = aov(Canopy_coverage_percent~ASHDIEBACK,data=cc)
summary(aov_model)

# plot to show the canopy coverage difference between ash dieback classes
ggplot(cc,aes(x=ASHDIEBACK.x,y=Canopy_coverage_percent,fill=ASHDIEBACK.x))+
  geom_boxplot()+theme_minimal()+
  labs(title="Canopy coverage by Ash Dieback class")


# include no ash into ashdieback not present
ggplot(cc,aes(x=ASHDIEBACK,y=Canopy_coverage_percent,fill=ASHDIEBACK.y))+
  geom_boxplot()+theme_minimal()+
  labs(title="Canopy coverage by Ash Dieback class")

cc = cc %>% mutate(DEER=as.factor(DEER))
cc = cc %>% mutate(YEAR=format(Date,"%Y"))
cc_filtered = cc %>% filter(ASHDIEBACK.x %in% c("AshDB Present","AshDB Not Present"))

# filtered dataframe
cc_filtered2 = cc %>% filter(ASHDIEBACK.y %in% c("Present","Not present"))

# further plot showing only ash dieback presence and absence
ggplot(cc_filtered,aes(x=ASHDIEBACK,y=Canopy_coverage_percent,fill=ASHDIEBACK))+
  geom_boxplot()+theme_minimal()+labs(title="Canopy coverage by Ash Dieback class")


# carry out t test
t.test(Canopy_coverage_percent~ASHDIEBACK,data=cc_filtered)
t.test(Canopy_coverage_percent~ASHDIEBACK.y,data=cc)

# fitting linear model
lm_1.0 = lm(Canopy_coverage_percent~ASHDIEBACK.x+Site_number+Plot+
              DAYOFYEAR+DEER+REGEN+Dead_branches,data=cc)
summary(lm_1.0)

# plot coverage over time
ggplot(cc,aes(x=Date,y=Canopy_coverage_percent))+
  geom_point(alpha=0.3)+theme_minimal()+
  labs(title="Canopy coverage over time",x="Date",y="Canopy Coverage")


ggplot(cc_filtered,aes(x=Date,y=Canopy_coverage_percent,colour=ASHDIEBACK.x))+
  geom_point(alpha=0.3)+geom_smooth()+theme_minimal()+
  labs(title="Canopy coverage over time",x="Date",y="Canopy coverage",
       colour="Ash Dieback") + facet_wrap(~ YEAR, scales = "free_x")

ggplot(cc_filtered2,aes(x=Date,y=Canopy_coverage_percent,colour=ASHDIEBACK.y))+
  geom_point(alpha=0.3)+geom_smooth()+theme_minimal()+
  labs(title="Canopy coverage over time",x="Date",y="Canopy coverage",
       colour="Ash Dieback") + facet_wrap(~ YEAR, scales = "free_x")





cc = cc %>% mutate(Site_number=as.factor(Site_number))
cc = cc %>% mutate(Plot=as.factor(Plot))


#### Include dead branches stats
files = list.files("leafless_branch_present",pattern="\\.jpg$",
                   full.names=FALSE)

db = data.frame(image_name=files,Dead_branches="presence",
                stringsAsFactors = FALSE)

pat = "^Wood(\\d+)_+(\\d+)_(ATT\\d+)(_.+)$"
db$image_name = sub(pat, "\\3__SITE\\1_PLOT\\2\\4", db$image_name)

cc = cc %>% left_join(db,by=c("image_name"="image_name"))

cc$Dead_branches[is.na(cc$Dead_branches)] = "not present"
cc = cc %>% mutate(Dead_branches=as.factor(Dead_branches))



### fitting the GAM model ###

gam_1 = gam(Canopy_coverage_percent ~ ASHDIEBACK.x+s(DAYOFYEAR,k=30)+s(Site_number,bs="re")+
             s(Plot,bs="re")+DEER+REGEN+Dead_branches,data=cc, method="REML")
summary(gam_1)
par(mfrow = c(2,2))
gam.check(gam_1)
plot(gam_1,pages=1,shade=TRUE)

###### Smooth terms for DAYOFYEAR and plot not significant, 
###### no variation between plots, no seasonal effect, remove?



gam_2 = gam(Canopy_coverage_percent ~ ASHDIEBACK.x+s(Site_number,bs="re")+
              DEER+REGEN+Dead_branches,data=cc, method="REML")
summary(gam_2)
par(mfrow = c(2,2))
gam.check(gam_2)
plot(gam_2,pages=1,shade=TRUE)


# The above all assume the day of year effect is the same across the different
# years of survey. You could experiment with different models and plots to see
# if this is true
cc = cc %>% mutate(YEAR=as.factor(YEAR))

gam_year = gam(Canopy_coverage_percent ~ ASHDIEBACK.x+s(DAYOFYEAR,by=YEAR,k=30)+
                 s(Site_number,bs="re")+DEER+REGEN+Dead_branches,data=cc,method="REML")
summary(gam_year)
par(mfrow = c(2,2))
gam.check(gam_year)
plot(gam_year,pages=1,shade=TRUE)

######## DAYOFYEAR smooths are not significant, day of year effect same across 
######## the different years of survey.



#### Including "no ash" & "no ash in site" into "ashDB not present"
#### to check if average canopy cover is higher under ash dieback
gam_3= gam(Canopy_coverage_percent ~ ASHDIEBACK.y+s(Site_number,bs="re")+
             DEER+REGEN+Dead_branches,data=cc, method="REML")
summary(gam_3)
par(mfrow = c(2,2))
gam.check(gam_3)



cc = cc %>% mutate(ASHDIEBACK.x=as.factor(ASHDIEBACK.x))

#### Allow the effect of day of year to vary by ash dieback
gam_4 = gam(Canopy_coverage_percent ~ s(DAYOFYEAR,by=ASHDIEBACK.x,k=30)+
            DEER+REGEN+Dead_branches,data=cc,method="REML")
summary(gam_4)
par(mfrow = c(2,2))
gam.check(gam_4)

##### Only s(DAYOFYEAR):ASHDIEBACK.xNo Ash shown significance
plot(gam_4)


##### modelling presence of dead branches
gam_5 = gam(Dead_branches ~ ASHDIEBACK.x+s(DAYOFYEAR)+s(Site_number,bs="re"),
            family="binomial",data=cc, method="REML")
summary(gam_5)
par(mfrow = c(2,2))
gam.check(gam_5)
###### plot, DEER and  REGEN variables removed because non shown significance

###### presence of dead branches not linked with ashDB? 
###### no ash associated with lower odds of deadbranch presence?

###### smooth term s(DAYOFYEAR) and  s(Site_number) shown significance.
###### presence of dead branches differ by site and affected nonlinearly by time of year
plot(gam_5)



### trying beta GAM
cc$canopy_resc = (cc$Canopy_coverage_percent+0.001)/100.002

gam_beta = gam(canopy_resc ~ ASHDIEBACK.x+s(DAYOFYEAR,k=30)+s(Site_number,bs="re")+ 
                 DEER+REGEN,family=betar(link="logit"),data=cc,method="REML")

summary(gam_beta)
gam.check(gam_beta)

### dead branches not significant. 
### other variables show consistent estimated effects compare to previous models
