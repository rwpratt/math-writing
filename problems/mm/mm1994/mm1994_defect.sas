proc optmodel;
   num n = 54;
   set STATES = -n..1;
   set ABSORBING_STATES = {-n, 1};
   set ARCS = 
      setof {i in ABSORBING_STATES} <i,i>
      union
      setof {i in STATES diff ABSORBING_STATES} <i,i+1>
      union 
      setof {i in STATES diff ABSORBING_STATES} <i,max(i-2,-n)>
   ;
   /* transition probabilities */
   num p {<i,j> in ARCS} = (if i = j then 1 else 1/2);

   /* absorption probabilities */
   /* Pi[i,j] = probability of reaching state j, starting from state i */
   var Pi {STATES, STATES} >= 0;
   con Recurrence {i in STATES diff ABSORBING_STATES, j in STATES}:
      Pi[i,j] = sum {<(i),k> in ARCS} p[i,k] * Pi[k,j];
   con Absorbing {i in ABSORBING_STATES}:
      Pi[i,i] = 1;
   con SumToOne {i in STATES}:
      sum {j in STATES} Pi[i,j] = 1;

   str solstatus {1..5};

   /* claims infeasible */
   solve;
   solstatus[1] = _solution_status_;
   solve with lp / presolver=aggressive;
   solstatus[2] = _solution_status_;

   /* claims feasible */
   solve with lp / presolver=none;
   solstatus[3] = _solution_status_;
   solve with lp / presolver=basic;
   solstatus[4] = _solution_status_;
   solve with lp / presolver=moderate;
   solstatus[5] = _solution_status_;

   print solstatus;
quit;
