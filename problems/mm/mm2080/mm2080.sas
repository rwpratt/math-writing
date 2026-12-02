/* find number of edge colorings of wheel with n+1 nodes and 2n edges, with k colors and no monochromatic triangles */

proc optmodel printlevel=0;
   num n;
   num k;
   set EDGES = 0..2*n-1; /* 0..n-1 inner spokes, n..2*n-1 outer cycle */
   set TRIANGLES = 0..n-1+(n = 3);
   set EDGES_t {t in TRIANGLES} = (if t < n then {t,mod(t+1,n),mod(t+n,2*n)} else if n = 3 then 3..5 else {});
   set COLORS = 1..k;

   var Color {EDGES} >= 1 <= k integer;
   con NoMonochromaticTriangle {t in TRIANGLES}:
      gcc({i in EDGES_t[t]} Color[i], setof {c in COLORS} <c,0,2>);

   set NSET = 3..6;
   set KSET = 0..4;
   num a {NSET, KSET};
   num d {nn in NSET} = nn + (nn = 3);
   num b {nn in NSET, kk in KSET} = (
      if      nn = 3 
      then comb(d[nn],0)*kk^6 - comb(d[nn],1)*kk*kk^(6-3) + comb(d[nn],2)*kk*kk - comb(d[nn],3)*kk + comb(d[nn],4)*kk
/*      else if nn = 4 */
/*      then comb(d[nn],0)*kk^8 - comb(d[nn],1)*kk*kk^(8-3) + (nn*kk*kk^(8-5) + 2*kk^2*kk^(8-6)) - comb(d[nn],3)*kk*kk + comb(d[nn],4)*kk*/
/*      else if nn = 5 */
/*      then comb(d[nn],0)*kk^10 - comb(d[nn],1)*kk*kk^(10-3) + (nn*kk*kk^(10-5) + 5*kk^2*kk^(10-6)) - (5*kk*kk^3 + 5*kk^2*kk^2) + comb(d[nn],4)*kk*kk - comb(d[nn],5)*kk*/
/*      else sum {j in 0..nn-1} (-1)^j * comb(nn,j) * kk^(2*nn-2*j) + (-1)^nn * kk*/
      else (kk^2-1)^nn + (-1)^nn*(kk-1)
   );
   /* inclusion-exclusion with j monochromatic triangles
     sum_(j=0)^(n-1) (-1)^j binomial(n,j) k^j * k^(2n-3j) + (-1)^n binomial(n,n) k
   = sum_(j=0)^(n-1) (-1)^j binomial(n,j) k^(2n-2j) + (-1)^n k
   = sum_(j=0)^n (-1)^j binomial(n,j) (k^2)^(n-j) - (-1)^n + (-1)^n k
   = (k^2 - 1)^n + (k - 1) (-1)^n
   = (k^2-1)(k^2-1)^(n-1) + (k-1)(-1)^n
   = (k-1)[(k+1)(k^2-1)^(n-1) + (-1)^n]
   = (k-1)[(k+1)(k^2-1)^(n-1) + (-1)^n]

   k choices for first spoke,
      then (k^2-1)^(n-1),
      if last spoke different than first spoke then k outer else k-1 outer

   k^3-1 choices for first triangle,
      then (k^2-1)^(n-2), 
      if last spoke different than first triangle then k outer else k-1 outer
   (k^3-1)(k^2-1)^(n-2)((k-1)*k + (k^2-k)*(k-1)) ???
   */
   num diff {nn in NSET, kk in KSET} = a[nn,kk] - b[nn,kk];
   do n = NSET;
      put n=;
      put d[n]=;
      for {t in TRIANGLES} put EDGES_t[t]=;
      do k = KSET;
         put n= k=;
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
