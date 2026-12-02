/* find number of inequivalent edge colorings of wheel with p+1 nodes and 2p edges, with p > 3 prime and k colors */

proc optmodel printlevel=0;
   num n;
   num k;
   set EDGES = 0..2*n-1; /* 0..n-1 inner spokes, n..2*n-1 outer cycle */
   set COLORS = 1..k;

   var Color {EDGES} >= 1 <= k integer;
   con Rotation {j in 0..n-1}:
      lexico(Color <= {i in 0..n-1} (+Color[mod(i+j,n)]) {i in n..2*n-1} (+Color[mod(i-n+j,n)+n]));
   con Reflection {j in 0..n-1}:
      lexico(Color <= {i in 0..n-1} (+Color[mod(n-(i+j)-j+2*n,n)]) {i in n..2*n-1} (+Color[mod(n-1-(i-n+j)-j+2*n,n)+n]));

   set NSET = {5,7};
   set KSET = 0..3;
   num a {NSET, KSET};
/*   num b {nn in NSET, kk in KSET} = (kk^2/2) * (1+kk^(nn-1));*/
   num b {nn in NSET, kk in KSET} = (1/2)*(((nn-1)*kk^2+kk^(2*nn))/nn + kk^(nn+1)); /* OEIS A161221 gives k = 2, n not necessarily prime */
   num diff {nn in NSET, kk in KSET} = a[nn,kk] - b[nn,kk];
   do n = NSET;
      put n=;
      do k = KSET;
         put n= k=;
/*         expand;*/
         solve noobj with clp / findallsolns;
         a[n,k] = _NSOL_;
/*         for {s in 1.._NSOL_} do;*/
/*            put s= @;*/
/*            for {i in EDGES} put Color[i].sol[s] @;*/
/*            put;*/
/*         end;*/
         create data ('soldata'||n||'_'||k) from [s]=(1.._NSOL_) {i in EDGES} <col('c'||i)=Color[i].sol[s]>;
      end;
   end;
   print a b diff;
quit;
