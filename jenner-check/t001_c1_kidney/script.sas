proc product_status;
run;


data dat_kidney ;
  input age  tot  ;
  SampleID =_n_ ;
datalines;
18 2.44
19 3.86
19 -1.22
20 2.3
21 0.98
21 -0.5
21 2.74
22 -0.12
22 -1.21
22 0.99
22 2.07
22 1.55
22 5.19
23 -0.38
23 1.62
23 0.2
23 0.15
23 -1.28
23 0.78
23 2.94
23 -2.12
23 2.46
23 4.63
23 1.64
24 -0.28
24 0.67
24 -0.43
24 -2.1
24 -0.82
24 3.92
24 1.63
24 1.24
24 -0.66
24 0.15
24 3.17
24 -0.58
25 2.69
25 -0.24
25 1.74
25 5.07
25 -3.3
25 1.51
25 3.93
25 -0.87
25 0.38
25 -0.47
26 2.33
26 -0.05
26 -1.1
26 2.07
26 -1.35
26 -2.45
26 -1.39
27 0.59
27 1.79
27 1.27
27 0.41
27 -1.57
27 0.83
27 1.76
;
run ;


proc means data=dat_kidney ;
  var _all_ ;
run ;


proc sgplot data=dat_kidney ;
*  scatter x=age y=tot / MARKERATTRS =(color=Blue symbol = Asterisk) ;
  REG x=age y=tot / 
  	LINEATTRS =(color=GREEN ) 
  	MARKERATTRS =(color=Blue symbol = Asterisk) 
  	CLM ;
run;

* ods trace off ;
proc loess data=dat_kidney;
   model tot = age / smooth=.333 STD ;
   output out=out_loess P ;
run;


/* Bootstrapによる s.e.計算 */

%let NumSamples = 250 ;       /* number of bootstrap resamples */
/* 2. Generate many bootstrap samples */
proc surveyselect data=dat_kidney NOPRINT seed=1
     out=BootSSFreq(rename=(Replicate=SampleID2))
     method=urs OUTHITS      /* resample with replacement 
     							OUTHITSで重複についても表示 */
     samprate=1              /* each bootstrap sample has N observations */
     /* OUTHITS                 option to suppress the frequency var */
     reps=&NumSamples;       /* generate NumSamples bootstrap resamples */
run ;




proc loess data= work.BOOTSSFREQ  ;
   model tot = age / smooth=.333 STD ;
   by sampleid2 ;
run ;




