/* Adapted from "1.GII distribution and compare.sas" in nccd2024/GII_smoking_assocation.
   Original reads temp.demo (a libname pointing at the author's local data folder,
   loaded from the repo's demo.sas7bdat, which the repo README states is entirely
   simulated demo data, n=300). Here that same demo dataset is reproduced inline
   as a small representative sample (3 provinces x rural/urban) via DATALINES so
   the script runs standalone. The PROC SQL / PROC MEANS / PROC NPAR1WAY / PROC CORR
   / PROC SQL-join / PROC TEMPLATE logic is preserved unmodified from the original;
   only the LIBNAME-based data source and the file-system ODS graphics output path
   are replaced, since Jenner bundles don't ship a writable output folder. */

data demo;
  length georegion $8 rural_urban $8;
  input provid georegion $ rural_urban $ mean_avgincom gii;
  datalines;
1 East Urban 68.08158 1.91770545794037
1 East Urban 68.08158 1.91770545794037
1 East Urban 68.08158 1.91770545794037
1 East Rural 26.55307 3.89224553879628
1 East Rural 26.55307 3.89224553879628
1 East Rural 26.55307 3.89224553879628
2 West Urban 43.1242266666667 1.50947429254126
2 West Urban 43.1242266666667 1.50947429254126
2 West Urban 43.1242266666667 1.50947429254126
2 West Rural 23.2076733333333 1.90096543809263
2 West Rural 23.2076733333333 1.90096543809263
2 West Rural 23.2076733333333 1.90096543809263
3 West Urban 33.08754 6.55899702418379
3 West Urban 33.08754 6.55899702418379
3 West Urban 33.08754 6.55899702418379
3 West Rural 14.09497 8.61530672491033
3 West Rural 14.09497 8.61530672491033
3 West Rural 14.09497 8.61530672491033
;
run;

/*******************distribution of GII***********************************/
proc sql noprint;
create table gii as select distinct provid ,georegion,rural_urban,mean_avgincom, GII
from demo;
quit;

proc means data=gii mean min max std n;
var gii;
ods output summary=summary;
run;

proc npar1way wilcoxon data=gii;
class georegion;
var gii;
ods output KruskalWallisTest=K_test;
run;

/*-------------------correlation of GII and Disposable income per capita-------------*/
proc corr data=gii  spearman;
var gii mean_avgincom;
by rural_urban;
ODS OUTPUT spearmancorr=spearmancorr;
run;

/*-------------------------GII table by province -----------------------*/
data provname;
length provname $64;
input provid provname $;
cards;
1 PROV1
2 PROV2
3 PROV3
;;
run;

proc sql noprint;
	create table tab as select distinct
		a.provid,d.provname,a.rural_urban,	a.gii,a.mean_avgincom
		from demo a left join provname d on a.provid=d.provid ;
quit;

proc sql noprint;
	create table giifigure as select distinct
		a.provid,
		a.provname,
		a.gii as rural_gii,a.mean_avgincom as rural_avgincom,
		b.gii as urban_gii,b.mean_avgincom as urban_avgincom
		from tab(where=(rural_urban='Rural')) a
		left join tab(where=(rural_urban='Urban')) b on a.provname=b.provname
		order by a.gii;
quit;

proc print data=giifigure noobs;
title "GII and mean disposable income by province and rural/urban split";
run;
