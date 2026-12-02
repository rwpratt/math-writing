proc optmodel;
   num m = 2;
   num alpha {1..m};
   alpha[1] = 2/3;
   alpha[2] = 3/4;
 
/*   var p >= 0 <= 1 init 0.5;*/
   num p = 9/17;
   var k >= 1 integer;
   var n {1..m} >= 1 integer;
/*   min infeas = sum {j in 1..m} (p^n[j] * (1-p)^(k-n[j]) - alpha[j])^2;*/
   con n_ub {j in 1..m}:
      n[j] <= k;
/*   con n_inc {j in 1..m-1}:*/
/*      n[j] + 1 <= n[j+1];*/
   num epsilon = 1e-2;
   con c {j in 1..m}:
/*      p^n[j] * (1-p)^(k-n[j]) = alpha[j];*/
/*      n[j] * log(p) + (k-n[j]) * log(1-p) = log(alpha[j]);*/
      log(alpha[j]) - epsilon
   <= n[j] * log(p) + (k-n[j]) * log(1-p) 
   <= log(alpha[j]) + epsilon;
   expand;

   solve with MILP / logfreq=10000;
   put p= k= n[*]=;
   print c.body c.ub;
/*   print {j in 1..m} (p^n[j] * (1-p)^(k-n[j]));*/
   print {j in 1..m} (exp(c[j].body));
quit;
