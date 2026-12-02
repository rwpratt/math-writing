proc optmodel;
	num rmax = 10;
	set RSET = 1..rmax;
	set KSET = 0..2;
	num count_terminal = 0; /* indicates whether terminal H contributes to Y */

	/* expected value of Y, given r runs remaining and k heads in current run */
	var eyrk {RSET, KSET};
	con eyrk_con0 {r in RSET}:
		eyrk[r,0] = if r = 1 then 0 else (eyrk[r-1,1] + eyrk[r,0]) / 2;
	con eyrk_con1 {r in RSET}:
		eyrk[r,1] = if r = 1 then count_terminal else (eyrk[r,2] + (1+eyrk[r-1,0])) / 2;
	con eyrk_con2 {r in RSET}:
		eyrk[r,2] = if r = 1 then 0 else (eyrk[r,2] + eyrk[r-1,0]) / 2;

	/* expected value of Y^2, given r runs remaining and k heads in current run */
	var eyrk2 {RSET, KSET};
	con eyrk2_con0 {r in RSET}:
		eyrk2[r,0] = if r = 1 then 0 else (eyrk2[r-1,1] + eyrk2[r,0]) / 2;
	con eyrk2_con1 {r in RSET}:
		eyrk2[r,1] = if r = 1 then count_terminal else (eyrk2[r,2] + (1+2*eyrk[r-1,0]+eyrk2[r-1,0])) / 2;
	con eyrk2_con2 {r in RSET}:
		eyrk2[r,2] = if r = 1 then 0 else (eyrk2[r,2] + eyrk2[r-1,0]) / 2;

	min z = 0;
	solve;
	print eyrk;
	print eyrk2;

	num eyr  {r in RSET} = (eyrk[r,0].sol  + eyrk[r,1].sol)  / 2;
	num eyr2 {r in RSET} = (eyrk2[r,0].sol + eyrk2[r,1].sol) / 2;
	num vyr  {r in RSET} = eyr2[r] - eyr[r]^2;
	num eyr_bench  {r in RSET} = (if count_terminal = 0 then (r-1)/4 else (r+1)/4);
	num eyr2_bench {r in RSET} = (if count_terminal = 0 then (2*r^2-1+(-1)^r)/32 else (2*r*(r+4)+(1-(-1)^r)*3)/32);
	num vyr_bench  {r in RSET} = (if count_terminal = 0 then (r-1)/8 + (1+(-1)^r)/32 else (r+1)/8 - 3*(1+(-1)^r)/32);
	print eyr eyr_bench eyr2 eyr2_bench vyr vyr_bench;
quit;

proc optmodel;
	num rmax = 10;
	set RSET = 1..rmax;
	num numtrials = 1e5;
	set TRIALS = 1..numtrials;
	num numruns;
	num rand;
	num seed = 1;
	call streaminit(seed);
	str thisflip, lastflip;
	num numheads;
	str flips {TRIALS};
	num Y {TRIALS};
	num eyr {RSET};
	num vyr {RSET};
	num count_terminal = 0; /* indicates whether terminal H contributes to Y */
	num eyr_bench  {r in RSET} = (if count_terminal = 0 then (r-1)/4 else (r+1)/4);
	num eyr2_bench {r in RSET} = (if count_terminal = 0 then (2*r^2-1+(-1)^r)/32 else (2*r*(r+4)+(1-(-1)^r)*3)/32);
	num vyr_bench  {r in RSET} = (if count_terminal = 0 then (r-1)/8 + (1+(-1)^r)/32 else (r+1)/8 - 3*(1+(-1)^r)/32);
	for {r in RSET} do;
		for {t in TRIALS} do;
			flips[t] = '';
			Y[t] = 0;
			lastflip = '';
			numruns = 0;
			numheads = 0;
			do until (numruns = r);
				rand = rand('UNIFORM');
				thisflip = (if rand < 0.5 then 'H' else 'T');
				if thisflip = 'H' then numheads = numheads + 1;
				flips[t] = flips[t]||thisflip; 
				if thisflip ne lastflip then numruns = numruns + 1;
				if lastflip = 'H' and thisflip = 'T' then do;
					if numheads = 1 then Y[t] = Y[t] + 1;
					numheads = 0;
				end;
				if count_terminal = 1 and numruns = r and thisflip = 'H' then do;
					Y[t] = Y[t] + 1;
				end;
				lastflip = thisflip;
			end;
		end;
/*		print flips Y;*/
		eyr[r] = mean(of Y[*]);
		vyr[r] = var(of Y[*]);
	end;
	print eyr eyr_bench vyr vyr_bench;
quit;
