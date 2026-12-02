/* number of equilateral triangles whose vertices are vertices of n-hypercube */
/* https://oeis.org/A344854 */

proc optmodel;
   num n;
   set NODES = 0..2^n-1;
   set PAIRS = {i in NODES, j in NODES: i < j};
   num d {<i,j> in PAIRS} = sqrt(sum {k in 0..n-1} (bxor(band(i,2^k),band(j,2^k))>0)^2);
/*   set TRIANGLES = {i in NODES, j in NODES, k in NODES: i < j < k};*/
/*   set TRIANGLES = {<i,j> in PAIRS, <(j),k> in PAIRS};*/
/*   set EQUILATERAL = {<i,j,k> in TRIANGLES: d[i,j] = d[j,k] and d[i,j] = d[i,k]};*/
   set EQUILATERAL = {<i,j> in PAIRS, <(j),k> in PAIRS: d[i,j] = d[j,k] and d[i,j] = d[i,k]};

   set NSET = 1..9;
   num sum {NSET};
   num a {NSET};
   num b {NSET};
   do n = NSET;
      put n=;
/*      print n;*/
/*      print d;*/
/*      for {<i,j,k> in EQUILATERAL} put i= binary. ' ' j= binary. ' ' k= binary.;*/
      sum[n] = (fact(n)*2^n/6) * sum {k in 1..n/3} (1/(fact(k)^3*fact(n-3*k)));
      a[n] = card(EQUILATERAL);
      b[n] = n*a[n]/8^n;
   end;
   print sum a b;
   print (1/(constant('PI')*3^(3/2)));
   put a[*];
quit;

data indata;
   input n a;
   b = n*a/8**n;
   datalines;
0 0
1 0
2 0
3 8
4 64
5 320
6 2240
7 17920
8 121856
9 831488
10 6215680
11 46069760
12 333639680
13 2468257792
14 18538397696
15 138630955008
16 1038902624256
17 7848847736832
18 59474614157312
19 451122104369152
20 3432752856694784
21 26200670667276288
22 200322520455315456
23 1534319564383322112
;

%let limit = %sysevalf(3**(-3/2)/%sysfunc(constant(PI)));
%put &=limit;

proc sgplot data=indata noautolegend;
   scatter x=n y=b;
   series x=n y=b;
   refline &limit;
run;
