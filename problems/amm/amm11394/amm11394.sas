proc optmodel;
   num n = 100;
   num numtrials = 10000;
   set TRIALS = 1..numtrials;
   num R {TRIALS};
   num X {TRIALS};
   num RX {TRIALS};
   num face {1..n};
   for {trial in TRIALS} do;
      *print trial;
      for {toss in 1..n} do;
         face[toss] = floor(2*ranuni(1));
      end;
      R[trial] = 1;
      *print face;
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
      *print R[trial] X[trial] RX[trial];
   end;
   *print R X RX;
   num ER  = (sum {trial in TRIALS} R[trial])  / numtrials;
   num EX  = (sum {trial in TRIALS} X[trial])  / numtrials;
   num ERX = (sum {trial in TRIALS} RX[trial]) / numtrials;
   num CovRX = ERX - ER * EX;
   print n ER EX ERX CovRX;
   print n ((n+1)/2) ((n+2)/8) ((n^2+5*n+2)/16) (n/8);
quit;
