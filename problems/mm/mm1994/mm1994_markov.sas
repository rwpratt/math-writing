proc optmodel;
   num m init 0;
   num leftmost = -20;
/*   num leftmost = -60;*/
   num rightmost = m+1;
   set STATES = leftmost..rightmost;
   set ABSORBING_STATES = {leftmost, rightmost};
   set ARCS = 
      setof {i in ABSORBING_STATES} <i,i>
      union
      setof {i in STATES diff ABSORBING_STATES} <i,min(i+1,rightmost)>
      union 
      setof {i in STATES diff ABSORBING_STATES} <i,max(i-2,leftmost)>
   ;
   /* transition probabilities */
   num p {<i,j> in ARCS} = (if i = j then 1 else 1/2);
/*   print p;*/

   /* absorption probabilities */
   /* Pi[i,j] = probability of reaching state j, starting from state i */
   var Pi {STATES, STATES} >= 0 <= 1;
   con Recurrence {i in STATES diff ABSORBING_STATES, j in STATES}:
      Pi[i,j] = sum {<(i),k> in ARCS} p[i,k] * Pi[k,j];
   con Absorbing {i in ABSORBING_STATES}:
      Pi[i,i] = 1;
   con SumToOne {i in STATES}:
      sum {j in STATES} Pi[i,j] = 1;

/*   expand;*/
   solve;
/*   print Pi;*/
   print {i in STATES, j in ABSORBING_STATES} Pi[i,j];
   /* p0 = 1 - lim {leftmost->-infinity} Pi[0,1] */
   print (1 - Pi[0,1]);
   print ((3-sqrt(5))/2);

   m = 1;
   solve;
   print {i in STATES, j in ABSORBING_STATES} Pi[i,j];
   /* p1 = 1 - lim {leftmost->-infinity} Pi[0,2] */
   print (1 - Pi[0,2]);
   print ((-1+sqrt(5))/2);

   num GoldenRatio = (1+sqrt(5))/2;
   put GoldenRatio=;
   num guess {mm in 0..10} = 1-GoldenRatio^(-(mm+1));
   num guess2 {mm in 0..10} = 1-((-1+sqrt(5))/2)^(mm+1);
   print guess guess2;

   /* simulate probability of ever reaching m+1 */
   num qhat {0..10};
   num phat {mm in 0..10} = 1 - qhat[mm];
   num t;
   num tmax = 1e5;
   num ii;
   num r;
   num count;
   for {mm in 0..10} do;
      m = mm;
      count = 0;
      do t = 1 to tmax;
         ii = 0;
         do while (1);
            r = rand('UNIFORM');
            if r < 1/2 then do;
               ii = min(ii + 1, rightmost);
            end;
            else do;
               ii = ii - 2;
            end;
            if ii = rightmost then do;
               count = count + 1;
               leave;
            end;
            else if ii < leftmost then do;
               leave;
            end;
         end;
      end;
      qhat[mm] = count / tmax;
   end;
   print guess guess2 phat;
quit;
