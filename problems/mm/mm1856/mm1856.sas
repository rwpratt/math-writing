proc optmodel;
	num k;
	num n;
	num a {i in 1..n, j in 1..n} = 
		if i <= k and j < i then 1
    	else if i <= k and j >= i then 0
    	else if i > k and j < n-i+1 then 0
    	else if i > k and j >= n-i+1 then 1;
	num r_a {i in 1..n} = sum {j in 1..n} a[i,j];
	num c_a {j in 1..n} = sum {i in 1..n} a[i,j];
	num b {i in 1..n, j in 1..n} = 
		if i <= k and j <= i then 1
    	else if i <= k and j > i then 0
    	else if i > k and j <= n-i then 0
    	else if i > k and j > n-i then 1;
	num r_b {i in 1..n} = sum {j in 1..n} b[i,j];
	num c_b {j in 1..n} = sum {i in 1..n} b[i,j];

/*    Then the row sums are \{0,\dots,n\} \setminus \{k\} and each column sum is k.*/
	do k = 1 to 10;
		n = 2*k;
		print k n a;
		print r_a c_a;

	    n = 2*k+1;
		print k n b;
		print r_b c_b;
	end;
/*    Then the row sums are $\{1,\dots,n\}$ and each column sum is $k+1$.*/
quit;
