/* Mathematics Magazine Problem 2159 (December 2022) */

/* analytical solution */
proc optmodel;
   set TOTALS = 2..12;
   num p {t in TOTALS} = (6 - abs(t-7)) / 36;
   print p;
   print (sum {t in TOTALS} p[t]);

   var ProbAWins {TOTALS, TOTALS};
   con Recurrence {a in TOTALS, b in TOTALS}:
      ProbAWins[a,b] = p[a] + (1-p[a])*(1-p[b])*ProbAWins[a,b];

   solve;
   print ProbAWins;
/*   num ProbAWins2 {a in TOTALS, b in TOTALS} = p[a] / (1 - (1-p[a])*(1-p[b]));*/
/*   num ProbAWins2 {a in TOTALS, b in TOTALS} = p[a] / (p[a]+p[b]-p[a]*p[b]);*/
   num ProbAWins2 {a in TOTALS, b in TOTALS} = 1 / (1+p[b]/p[a]-p[b]);
   create data Solution from [a b] ProbAWins ProbAWins2;
quit;

proc sgplot data=Solution aspect=1;
   heatmapparm x=b y=a colorresponse=ProbAWins / discretex discretey;
run;
proc sgplot data=Solution aspect=1;
   heatmapparm x=b y=a colorresponse=ProbAWins2 / discretex discretey;
run;


/* empirical solution */
proc optmodel;
/*   set TOTALS = 2..12;*/
/*   num p {t in TOTALS} = (6 - abs(t-7)) / 36;*/
   set TOTALS = 1..11;
   num p {t in TOTALS} = (6 - abs(t-6)) / 36;
   print p;
   print (sum {t in TOTALS} p[t]);

   num numTrials = 1e5;
   set TRIALS = 1..numTrials;
   num roll;
   num done;
   num numWinsA;
   num ProbAWins {TOTALS, TOTALS} init 0;
   for {a in TOTALS, b in TOTALS} do;
      numWinsA = 0;
      for {trial in TRIALS} do;
/*         put a= b= trial=;*/
         done = 0;
         do until (done);
            roll = rand('TABLE', of p[*]);
/*            put 'A ' roll=;*/
            if roll = a then do;
               done = 1;
               numWinsA = numWinsA + 1;
            end;
            else do;
               roll = rand('TABLE', of p[*]);
/*               put 'B ' roll=;*/
               if roll = b then do;
                  done = 1;
               end;
            end;
         end;
      end;
      ProbAWins[a,b] = numWinsA / numTrials;
   end;

   print ProbAWins;
   create data Solution2 from [a b] ProbAWins;
quit;
data Solution2;
   set Solution2;
   a + 1;
   b + 1;
run;
proc sgplot data=Solution2 aspect=1;
   heatmapparm x=b y=a colorresponse=ProbAWins / discretex discretey;
run;

proc compare base=Solution compare=Solution2;
run;
