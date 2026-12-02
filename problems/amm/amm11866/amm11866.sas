proc optmodel;
   num m = 2;
   num alpha {1..m};
   alpha[1] = 2/3;
   alpha[2] = 3/4;
 
/*   var k >= 1;*/
   num k init 0;
   var p >= 0 <= 1;

   /* binom[i] = (k choose i) */
   num binom {i in 0..k} = comb(k,i);

   /* n[i,j] = number of times i heads are used to represent alpha[j] */
   var n {i in 0..k, j in 1..m} >= 0 <= binom[i];
   con c {j in 1..m}:
      sum {i in 0..k} n[i,j] * p^n[i,j] * (1-p)^(k-n[i,j]) = alpha[j];

/*   fix k = 1;*/
   num max_frac = 
      max {i in 0..k, j in 1..m} abs(n[i,j].sol-round(n[i,j].sol));
   do until (_solution_status_ not in {'INFEASIBLE','FAILED'} and max_frac < 1e-4);
      k = k + 1;
      print binom;
      solve noobj with NLP / ms;
      put p= k= n[*]=;
   end;
   print c.body c.ub;
quit;
