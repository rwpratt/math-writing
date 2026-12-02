%macro mm1854(n,d);
proc clp out=out_&n._&d allsolns;
	/* Xi = 1 if i is in subset, 0 otherwise */
	var (X1-X&n) = [0,1];
	/* cannot have both i and i + d */
	%do i = 1 %to &n-&d;
		lincon X&i + X%eval(&i+&d) <= 1;
	%end;
run;
%put &_ORCLP_;
%mend mm1854;

%macro mm1854_loop(nn,dd);
	%do n = 1 %to &nn;
		%do d = 0 %to &dd;
			%put n = &n, d = &d;
			%mm1854(&n,&d);
		%end;
	%end;
%mend mm1854_loop;

%mm1854_loop(10,10);
