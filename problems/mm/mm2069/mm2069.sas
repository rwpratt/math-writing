proc optmodel;
   num max_num_points = 4;
   num num_points;
   set POINTS = 0..num_points+1;
   num r {POINTS};
   num num_trials = 1e7;
   set TRIALS = 1..num_trials;
   num outcome {TRIALS};
   num mean {1..max_num_points};
   num var {1..max_num_points};
   num std {1..max_num_points};

   do num_points = 1..max_num_points;
      put num_points=;
      r[0] = 0;
      r[num_points+1] = 1;
      for {t in TRIALS} do;
         for {i in 1..num_points} r[i] = rand('UNIFORM');
   /*      put r[*]=;*/
         call sort(of r[*]);
   /*      put r[*]=;*/
         outcome[t] = max {i in 1..num_points+1} (r[i] - r[i-1]);
   /*      put outcome[t]=;*/
      end;
      mean[num_points] = mean(of outcome[*]);
      var[num_points] = var(of outcome[*]);
      std[num_points] = std(of outcome[*]);
   end;
   print mean best20. var std;
   create data plotdata from [n] mean var std;
quit;

proc sgplot data=plotdata;
   scatter x=n y=mean;
run;

proc optmodel;
   num nmax = 10;
   num h {n in 1..nmax+1} = (if n = 1 then 1 else h[n-1] + 1/n);
   num m {n in 1..nmax} = h[n+1]/(n+1);
   num v {n in 1..nmax} = (sum {i in 1..n+1} (1/i^2))/(n+1)/(n+2) - h[n+1]^2/(n+1)^2/(n+2);
   num s {n in 1..nmax} = sqrt(v[n]);
   print h m v s;
quit;

/* n = 1
integral {x = 0 to 1} max(x,1-x) dx
integral {x = 0 to 1/2} (1-x) dx + integral {x = 1/2 to 1} x dx
{x = 0 to 1/2} (x-x^2/2) + {x = 1/2 to 1} x^2/2
(1/2-1/8)-0 + 1/2-1/8
= 3/4 = h[2]/2
*/
