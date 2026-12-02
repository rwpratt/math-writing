proc optmodel;
	num debug = 0;
	num n; /* number of tosses in current trial */
	num h; /* number of heads in current trial */
	num rr = 7; /* number of heads per trial */
	num numtrials = 10000;
	set TRIALS = 1..numtrials;
	num R {TRIALS}; /* number of runs */
	num X {TRIALS}; /* number of isolated heads */
	num RX {TRIALS}; /* R * X */
	num face {1..n}; /* heads = 1, tails = 0 */
	for {trial in TRIALS} do;
		if debug then print trial;
		n = 0;
		h = 0;
		do until (h = rr);
			n = n + 1;
			face[n] = floor(2*ranuni(1));
			if face[n] = 1 then h = h + 1;
		end;
		R[trial] = 1;
		if debug then print face;
		for {toss in 2..n} do;
			if face[toss] ne face[toss-1] then R[trial] = R[trial] + 1;
		end;
		X[trial] = 0;
		for {toss in 1..n} do;
			if face[toss] = 1
			and (toss <= 1 or face[toss-1] = 0)
			and (toss >= n or face[toss+1] = 0)
			then X[trial] = X[trial] + 1;
		end;
		RX[trial] = R[trial] * X[trial];
		if debug then print R[trial] X[trial] RX[trial];
	end;
	if debug then print R X RX;
	num ER = (sum {trial in TRIALS} R[trial])   / numtrials;
	num EX = (sum {trial in TRIALS} X[trial])   / numtrials;
	num ERX = (sum {trial in TRIALS} RX[trial]) / numtrials;
	num CovRX = ERX - ER * EX;
	print rr ER EX ERX CovRX;
	print rr (rr+1/2) ((rr+2)/4) ((2*rr^2+9*rr+2)/8) (rr/2);
quit;
