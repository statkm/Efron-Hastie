proc product_status;
run;


data dat_gfr ;
  input gfr  ;
  SampleID =_n_ ;
datalines;
108
91
62
59
84
60
71
105
70
69
66
65
78
83
82
68
107
68
68
69
80
75
89
68
64
68
70
57
62
87
51
55
56
57
75
98
60
68
81
47
76
48
63
58
40
62
61
58
38
40
45
68
56
64
49
53
50
39
54
47
;
run ;


proc means data=dat_gfr n mean median STDERR ;
  var gfr ;
run ;


proc univariate data= dat_gfr ;
  histogram gfr / midpoints= 20 to 120 by 3 ;
run ;


/* median s.e. Bootstrap */

%let NumSamples = 1000 ;       /* number of bootstrap resamples */
proc surveyselect data=dat_gfr NOPRINT seed=1
     out=BootSSFreq(rename=(Replicate=SampleID2))
     method=urs OUTHITS      /* resample with replacement 
     							OUTHITSで重複についても表示 */
     samprate=1              /* each bootstrap sample has N observations */
     /* OUTHITS                 option to suppress the frequency var */
     reps=&NumSamples;       /* generate NumSamples bootstrap resamples */
run ;

proc means data=BootSSFreq noprint ;
  var gfr ;
  output out=out_ds_median median = median ;
  by sampleID2 ;
run ;

proc means data= out_ds_median stddev ;
  var median ;
run ;






/* Winsorized mean */

proc means data=dat_gfr noprint ;
  var gfr ;
  output out=out_ds q1=q1 q3=q3 ;
run ;


data _null_ ;
  set out_ds ;
  call symputx('q1', q1) ;
  call symputx('q3', q3) ;
run ;


data dat_gfr_wm ;
  set dat_gfr ;
  if gfr < &q1. then gfr2 = &q1. ;
  else do ;
    if gfr < &q3. then gfr2=gfr ;
    else gfr2 = &q3. ;  
  end ;
run ;

proc means data=dat_gfr_wm mean ;
  var gfr2 ;
run ;


/* finish */



/* Winsorized mean s.e. Bootstrap  */

%let NumSamples = 1000 ;       /* number of bootstrap resamples */
proc surveyselect data=dat_gfr NOPRINT seed=1
     out=BootSSFreq(rename=(Replicate=SampleID2))
     method=urs OUTHITS      /* resample with replacement 
     							OUTHITSで重複についても表示 */
     samprate=1              /* each bootstrap sample has N observations */
     /* OUTHITS                 option to suppress the frequency var */
     reps=&NumSamples;       /* generate NumSamples bootstrap resamples */
run ;

proc means data=BootSSFreq noprint ;
  var gfr ;
  output out=out_ds q1 = q1 q3 = q3 ;
  by sampleID2 ;
run ;

data BootSSFreq_WM ;
  merge BootSSFreq out_ds ;
  by sampleid2 ;
  if gfr < q1 then gfr2 = q1 ;
  else do ;
    if gfr < q3 then gfr2=gfr ;
    else gfr2 = q3 ;  
  end ;
run ;

proc means data=BootSSFreq_WM noprint ;
  var gfr2 ;
  by sampleid2 ;
  output out=out_ds_wm mean=mean;
run ;

proc means data=out_ds_wm stddev ;
  var mean ;
run ;





