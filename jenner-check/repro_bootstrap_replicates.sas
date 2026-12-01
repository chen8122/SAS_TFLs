/* Small simulated stand-in for adeff_data: 2 antibodies x 2 visits x 3 subjects = 12 rows */
data adeff_data;
	length subjectid $ 4 paramcd $ 10 visit $ 10;
	input subjectid $ paramcd $ visit $ aval;
	datalines;
S1 Antibody1 Baseline 21
S2 Antibody1 Baseline 25
S3 Antibody1 Baseline 30
S1 Antibody1 Month24 34
S2 Antibody1 Month24 38
S3 Antibody1 Month24 41
S1 Antibody2 Baseline 12
S2 Antibody2 Baseline 15
S3 Antibody2 Baseline 19
S1 Antibody2 Month24 22
S2 Antibody2 Month24 26
S3 Antibody2 Month24 27
;
run;

/* resample as in oc_public.sas (8 replicates here instead of 1000, so the run stays within the 100-row limit) */
proc surveyselect data=adeff_data out=outboot
	seed = 71223
	method=urs
	samprate=1 outhits reps=8;
run;

/* BEFORE: the means as written in oc_public.sas */
proc means data=outboot noprint;
	class paramcd visit;
	var aval;
	OUTPUT OUT=stats_before
        MEAN= Mean_boot
        MEDIAN= Median_boot;
run;

/* AFTER: replicate added to the class statement, one mean per replicate and group */
proc means data=outboot noprint;
	class replicate paramcd visit;
	ways 3;
	var aval;
	OUTPUT OUT=stats_after
        MEAN= Mean_boot
        MEDIAN= Median_boot;
run;

title 'BEFORE: bootstrap means that reach PROC UNIVARIATE';
proc univariate data=stats_before;
	var Mean_boot;
run;

title 'AFTER: bootstrap means that reach PROC UNIVARIATE';
proc univariate data=stats_after;
	var Mean_boot;
run;
