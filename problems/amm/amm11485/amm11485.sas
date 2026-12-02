proc optmodel;
   num amax = 11;
   num bmax = 4;
   num consec;
   num numtrials = 1e6;
   set TRIALS = 1..numtrials;
   num x {TRIALS};
   num y {TRIALS};
   num a;
   num b;
   num r;
   str s;
   for {t in TRIALS} do;
      a = amax;
      b = bmax;
      x[t] = 0;
      y[t] = 0;
      consec = 0;
      s = '';
      do until (consec = 3);
         r = ranuni(1);
         if r <= a / (a + b) then do;
            /* white */
            s = s||'W';
            a = a - 1;
            consec = consec + 1;
         end;
         else do;
            /* black */
            s = s||'B';
            b = b - 1;
            if      consec = 2 then x[t] = x[t] + 1;
            else if consec = 1 then y[t] = y[t] + 1;
            consec = 0;
         end;
      end;
/*    put s= x[t]= y[t]=;*/
   end;
   num ex = (sum {t in TRIALS} x[t]) / numtrials;
   num ey = (sum {t in TRIALS} y[t]) / numtrials;
   put ex=;
   put (bmax/(amax+1))=;
   put ey=;
   put (bmax*(amax+bmax+1)/((amax+1)*(amax+2)))=;
quit;

proc optmodel;
   num amax = 21;
   num bmax = 9;
   /* condition on number of initial whites: B, WB, WWB, WWW */
   num ex {a in 0..amax, b in 0..bmax} =
     (if b >= 1            then (b/(a+b))*ex[a,b-1]) 
   + (if a >= 1 and b >= 1 then (a/(a+b))*(b/(a+b-1))*ex[a-1,b-1])
   + (if a >= 2 and b >= 1 then (a/(a+b))*((a-1)/(a+b-1))*(b/(a+b-2))*(1+ex[a-2,b-1]))
   + 0;
   num ex_rhs {a in 0..amax, b in 0..bmax: a >= 2*b+3} = b/(a+1);
   print ex ex_rhs;

   num ey {a in 0..amax, b in 0..bmax} =
     (if b >= 1            then (b/(a+b))*ey[a,b-1]) 
   + (if a >= 1 and b >= 1 then (a/(a+b))*(b/(a+b-1))*(1+ey[a-1,b-1]))
   + (if a >= 2 and b >= 1 then (a/(a+b))*((a-1)/(a+b-1))*(b/(a+b-2))*ey[a-2,b-1])
   + 0;
   num ey_rhs {a in 0..amax, b in 0..bmax: a >= 2*b+3} = b*(a+b+1)/((a+1)*(a+2));
   print ey ey_rhs;
quit;
