/* construct two m-sided dice to minimize probability that Alice's sum equals Bob's sum */

proc optmodel printlevel=0;* sessref=sascas1;
   set DICE = 1..2;
   num m;
   num numSides {DICE} = m;
   set SIDES {d in DICE} = 1..numSides[d];
   set TOTALS = 2..2*m;
   
   var P {d in DICE, SIDES[d]} >= 0;

   con SumToOne {d in DICE}:
      sum {s in SIDES[d]} P[d,s] = 1;

   impvar ProbTotal {t in TOTALS} = 
      sum {s1 in 1..numSides[1]: t-s1 in 1..numSides[2]} P[1,s1] * P[2,t-s1];

   min ProbSameTotal = sum {t in TOTALS} ProbTotal[t]^2;

   set MSET = 1..10;
   num guess {mm in MSET} = (if mm = 1 then 1 else 3/(6*mm-4));
   num nlp {MSET};
   num blackbox {MSET};
   do m = MSET;
      put m=;
      solve with nlp / ms;
      nlp[m] = _OBJ_;
      print P fract.;
      print ProbTotal fract.;
      solve with blackbox / nabsfconv=100;
      blackbox[m] = _OBJ_;
      print P fract.;
      print ProbTotal fract.;
   end;
   print guess nlp blackbox;
quit;
