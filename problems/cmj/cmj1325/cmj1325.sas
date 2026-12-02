/* The College Mathematics Journal, Problem 1325, March 2026 */
/* https://oeis.org/A005044 */

proc optmodel printlevel=0;
   num n;
   set NODES = 1..n;
   set EDGES = {i in NODES, j in NODES: i < j and not(gcd(i,j) > 1 and mod(j,i) ne 0)};

   var Select {NODES} binary;
   max NumSelected = sum {i in NODES} Select[i];
   con Conflict {<i,j> in EDGES}:
      Select[i] + Select[j] <= 1;

   set SUPPORT = {i in NODES: Select[i].sol > 0.5};
   set NSET = 0..30;
   num a {NSET} init 0;
   do n = NSET;
      if n < 2 then continue;
      put n=;
      solve;
      put SUPPORT=;
      a[n] = _OBJ_;
   end;

   num mod3 {k in NSET} = mod(k-5+2*3,3);
   num mod2 {k in NSET} = mod(k-5+2*3,2);
   num b {k in NSET} = 
      (if mod3[k] > 0 then 1 else if mod3[k] < 0 then -1 else 0)
    - (if mod2[k] > 0 then 1 else if mod2[k] < 0 then -1 else 0);

   num t {nn in NSET} = sum {k in 0..nn} a[k] * b[nn-k];

   put a[*];
   put b[*];
   put t[*];
   print a b t;
quit;

/* a[n] = a[n-4] + 1 for n >= 4, a[0] = a[1] = 0, a[2] = a[3] = 1 */
/* a[n] = floor((n+2)/4) */
/* a[n] has generating function x^2/((1-x)(1-x^4)) */

/* b[n] = 1 if n mod 6 in {1,3}, -1 if n mod 6 in {2}, 0 if n mod 6 in {0,4,5} */
/* b[n] has generating function Sum[(x-x^2+x^3)x^(6k),{k,0,Infinity}] = (x-x^2+x^3)/(1-x^6) */

/* t[n] has generating function x^2/((1-x)(1-x^4)) (x-x^2+x^3)/(1-x^6) = x^3/((1-x^2)(1-x^3)(1-x^4)) */