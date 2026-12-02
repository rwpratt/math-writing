/* Mathematics Magazine Problem 2103 */

/* For n = 4 games, buy minimum number of tickets so that at least one ticket
   contains at least 3 correct predictions of win/lose/tie */

/* each ticket covers at most binom(4,3)*3 - binom(4,4) = 11 outcomes, so need at least ceil(81/11) = 8 tickets */
/* each ticket covers exactly binom(4,3)*2 + binom(4,4) = 9 outcomes, so need at least 81/9 = 9 tickets */

/* n = 2 */
proc optmodel;
   set TICKETS = 0..2 cross 0..2;
   set OUTCOMES = TICKETS;
   
   var Buy {TICKETS} binary;
   min NumberBought = sum {<t1,t2> in TICKETS} Buy[t1,t2];
   con Cover {<o1,o2> in OUTCOMES}:
      sum {<t1,t2> in TICKETS: (t1 = o1) + (t2 = o2) >= 1} Buy[t1,t2] >= 1;

   set SUPPORT = {<t1,t2> in TICKETS: Buy[t1,t2].sol > 0.5};

   solve;
   put SUPPORT=;
   print {<t1,t2> in SUPPORT} Buy;

   num minNumberBought;
   minNumberBought = NumberBought.sol;
   con ObjectiveCut:
      NumberBought <= minNumberBought;
   min SecondaryObjective = sum {<t1,t2> in TICKETS} (3^t1 + t2) * Buy[t1,t2];
   solve with milp / primalin;
   put SUPPORT=;
   print {<t1,t2> in SUPPORT} Buy;

   print {<t1,t2> in SUPPORT, <u1,u2> in SUPPORT: 3^t1 + t2 < 3^u1 + u2} 
      ((t1 = u1) + (t2 = u2));
quit;
/* 3 */

/* n = 3 */
proc optmodel;
   set TICKETS = 0..2 cross 0..2 cross 0..2;
   set OUTCOMES = TICKETS;
   
   var Buy {TICKETS} binary;
   min NumberBought = sum {<t1,t2,t3> in TICKETS} Buy[t1,t2,t3];
   con Cover {<o1,o2,o3> in OUTCOMES}:
      sum {<t1,t2,t3> in TICKETS: (t1 = o1) + (t2 = o2) + (t3 = o3) >= 2} Buy[t1,t2,t3] >= 1;

   set SUPPORT = {<t1,t2,t3> in TICKETS: Buy[t1,t2,t3].sol > 0.5};

   solve;
   put SUPPORT=;
   print {<t1,t2,t3> in SUPPORT} Buy;

   num minNumberBought;
   minNumberBought = NumberBought.sol;
   con ObjectiveCut:
      NumberBought <= minNumberBought;
   min SecondaryObjective = sum {<t1,t2,t3> in TICKETS} (9^t1 + 3^t2 + t3) * Buy[t1,t2,t3];
   solve with milp / primalin;
   put SUPPORT=;
   print {<t1,t2,t3> in SUPPORT} Buy;

   print {<t1,t2,t3> in SUPPORT, <u1,u2,u3> in SUPPORT: 9^t1 + 3^t2 + t3 < 9^u1 + 3^u2 + u3} 
      ((t1 = u1) + (t2 = u2) + (t3 = u3));
quit;
/* 5 */

/* n = 4 */
proc optmodel;
   set TICKETS = 0..2 cross 0..2 cross 0..2 cross 0..2;
   set OUTCOMES = TICKETS;
   
   var Buy {TICKETS} binary;
   min NumberBought = sum {<t1,t2,t3,t4> in TICKETS} Buy[t1,t2,t3,t4];
   con Cover {<o1,o2,o3,o4> in OUTCOMES}:
      sum {<t1,t2,t3,t4> in TICKETS: (t1 = o1) + (t2 = o2) + (t3 = o3) + (t4 = o4) >= 3} Buy[t1,t2,t3,t4] >= 1;

   set SUPPORT = {<t1,t2,t3,t4> in TICKETS: Buy[t1,t2,t3,t4].sol > 0.5};
/*   solve with lp relaxint;*/

   solve;
   put SUPPORT=;
   print {<t1,t2,t3,t4> in SUPPORT} Buy;

   num minNumberBought;
   minNumberBought = NumberBought.sol;
   con ObjectiveCut:
      NumberBought <= minNumberBought;
   min SecondaryObjective = sum {<t1,t2,t3,t4> in TICKETS} (27^t1 + 9^t2 + 3^t3 + t4) * Buy[t1,t2,t3,t4];
   solve with milp / primalin;
   put SUPPORT=;
   print {<t1,t2,t3,t4> in SUPPORT} Buy;

   print {<t1,t2,t3,t4> in SUPPORT, <u1,u2,u3,u4> in SUPPORT: 27^t1 + 9^t2 + 3^t3 + t4 < 27^u1 + 9^u2 + 3^u3 + u4} 
      ((t1 = u1) + (t2 = u2) + (t3 = u3) + (t4 = u4));
quit;
/* 9 */

/* n = 5 */
proc optmodel;
   set TICKETS = 0..2 cross 0..2 cross 0..2 cross 0..2 cross 0..2;
   set OUTCOMES = TICKETS;
   
   var Buy {TICKETS} binary;
   min NumberBought = sum {<t1,t2,t3,t4,t5> in TICKETS} Buy[t1,t2,t3,t4,t5];
   con Cover {<o1,o2,o3,o4,o5> in OUTCOMES}:
      sum {<t1,t2,t3,t4,t5> in TICKETS: (t1 = o1) + (t2 = o2) + (t3 = o3) + (t4 = o4) + (t5 = o5) >= 4} Buy[t1,t2,t3,t4,t5] >= 1;

   set SUPPORT = {<t1,t2,t3,t4,t5> in TICKETS: Buy[t1,t2,t3,t4,t5].sol > 0.5};
/*   solve with lp relaxint;*/

   solve;
   put SUPPORT=;
   print {<t1,t2,t3,t4,t5> in SUPPORT} Buy;

   num minNumberBought;
   minNumberBought = NumberBought.sol;
   con ObjectiveCut:
      NumberBought <= minNumberBought;
   num value {<t1,t2,t3,t4,t5> in TICKETS} = 81^t1 + 27^t2 + 9^t3 + 3^t4 + t5;
   min SecondaryObjective = sum {<t1,t2,t3,t4,t5> in TICKETS} value[t1,t2,t3,t4,t5] * Buy[t1,t2,t3,t4,t5];
   solve with milp / primalin;
   put SUPPORT=;
   print {<t1,t2,t3,t4,t5> in SUPPORT} Buy;

   print {<t1,t2,t3,t4,t5> in SUPPORT, <u1,u2,u3,u4,u5> in SUPPORT: value[t1,t2,t3,t4,t5] < value[u1,u2,u3,u4,u5]} 
      ((t1 = u1) + (t2 = u2) + (t3 = u3) + (t4 = u4) + (t5 = u5));
quit;
/* 27 */

proc optmodel printlevel=0 sessref=sascas1;
   num n;

   /* use CLP solver to generate all possible tickets */
   var X {1..n} integer >= 0 <= 2;
   problem GenerateAllTickets include X;
   
   set TICKETS = 1..3^n;
   str str {TICKETS};
   set OUTCOMES = TICKETS;
   
   /* use MILP solver to minimize number of tickets bought to match >= n - 1 games */
   var Buy {TICKETS} binary;
   min NumberBought = sum {t in TICKETS} Buy[t];
   con Cover {o in OUTCOMES}:
      sum {t in TICKETS: card({k in 1..n: char(str[t],k) = char(str[o],k)}) >= n - 1} Buy[t] >= 1;
   problem SetCover include Buy NumberBought Cover;

   set SUPPORT = {t in TICKETS: Buy[t].sol > 0.5};
/*   solve with lp relaxint;*/

   set NSET = 2..6;
   num opt {NSET};
   do n = NSET;
      put n=;
      use problem GenerateAllTickets;
      solve noobj with clp / findallsolns;
      for {s in 1.._NSOL_} str[s] = cat(of X[*].sol[s]);
      use problem SetCover;
      solve with milp / distributed=true nthreads=16 maxtime=7200;
      opt[n] = _OBJ_;
      put SUPPORT=;
      print {t in SUPPORT} str;
   end;
   put opt[*]=;
   print opt;
quit;

/* https://oeis.org/A004044 */
