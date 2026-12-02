proc optmodel;
   num m = 2;
   num alpha {1..m};
   alpha[1] = 2/3;
   alpha[2] = 3/4;
   num g = lcm(3,4);
 
   var k >= 1;
   var p >= 0 <= 1;
   var n {1..m} >= 1;
   con n_ub {j in 1..m}:
      n[j] <= k;
   con c {j in 1..m}:
      p^n[j] * (1-p)^(k-n[j]) = alpha[j];

/*   for {kk in 1..100, n1 in 1..kk-1, n2 in n1+1..100} do;*/
   for {kk in 1..100} do;
      for {d in 1..kk-1} do;
         for {n1 in 1..kk-d} do;
            put kk= d= n1=;
            fix k    = kk;
            fix n[1] = n1;
            fix n[2] = n1 + d;
            solve noobj with NLP / ms;
            put p= k= n[*]=;
            if _solution_status_ not in {'INFEASIBLE','FAILED'} then stop;
         end;
      end;
   end;
   print c.body c.ub;
quit;
