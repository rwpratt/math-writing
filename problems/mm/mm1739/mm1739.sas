option nomprint;

%macro find(n);
proc clp allsolns out=out;
   var (x1-x&n) = [-1,1];
   var (s1-s&n) = [0,&n];
   %do i = 1 %to &n;
      lincon x&i <> 0;
   %end;
   lincon s1 = x1;
   %do i = 2 %to &n;
      lincon s&i = s%eval(&i-1) + x&i;
   %end;
run;
%put &_orclp_;
%mend find;

%find(1)
%find(2)
%find(3)
%find(4)
%find(5)
%find(6)
%find(7)
%find(8)
%find(9)
%find(10)

proc optmodel;
   num m = 10;
   num a {n in 0..m} = comb(n,floor(n/2));
   num b {n in 0..m, k in 0..n} = a[k] * a[n-k];
   print a b;
quit;
