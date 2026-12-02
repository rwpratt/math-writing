proc optmodel;
	num pi = constant('PI');
	num nmax = 40000;
	set NSET = 1..nmax;
/*	num a {n in NSET} = n - 1/(pi^2/6 - sum {k in 1..n-1} (1/k^2));*/
	num s {n in 0..nmax} = (if n = 0 then 0 else s[n-1] + 1/n^2);
	num a {n in NSET} = n - 1/(pi^2/6 - s[n-1]);
/*	print a;*/
	num d = max {n in NSET} a[n];
	print d;
	create data adata from [n] a;
quit;

proc sgplot data=adata;
	scatter y=a x=n;
run;
