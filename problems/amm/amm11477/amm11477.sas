proc optmodel;
	num n = 3;
	num tmax = 50;
	num prob {i in 0..n, j in 0..n} = if (j = i - 1) then i/n else if (j = i + 1) then 1 - i/n;
	print prob;
	num p {t in 0..tmax, k in 0..n} = if (t = 0) then (k = 0) else sum {i in 0..n} p[t-1,i] * prob[i,k];
	print p;
quit;
