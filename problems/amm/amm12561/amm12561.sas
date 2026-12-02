/* American Mathematical Monthly Problem 12561 */
/* count undirected Hamiltonian cycles in complete tripartite graph K_{p,q,r} */
/* p = q = r: https://oeis.org/A307924 */
/* H(n,n,n,3) https://dml.cz/bitstream/handle/10338.dmlcz/132268/MathSlov_29-1979-1_5.pdf */

proc optmodel printlevel=0;
   num p, q, r;
   set PNODES = 0..p-1;
   set QNODES = p..p+q-1;
   set RNODES = p+q..p+q+r-1;
   set EDGES = (PNODES cross QNODES) union (PNODES cross RNODES) union (QNODES cross RNODES); 

   set PQR = {pp in 1..5, qq in 1..pp, rr in 1..qq};
   num a {PQR};
   for {<pp,qq,rr> in PQR} do;
      p = pp; q = qq; r = rr;
      put p= q= r=;
      solve with network / cycle=(minlength=(p+q+r) maxcycles=all) links=(include=EDGES);
      a[p,q,r] = _OROPTMODEL_NUM_['NUM_CYCLES'];
   end;
   print a;
quit;


proc optmodel printlevel=0;
   num p, q, r;
   set POSITIONS = 0..p+q+r-1;
   set VALUES = 0..2;
   var X {POSITIONS} >= 0 <= 2 integer;
   con Cardinality:
      gcc(X, {<0,p,p>,<1,q,q>,<2,r,r>});
   con NoConsecutive {k in POSITIONS}:
      X[k] ne X[mod(k+1,p+q+r)];

   set PQR = {pp in 1..5, qq in 1..pp, rr in 1..qq};
   num a {PQR};
   for {<pp,qq,rr> in PQR} do;
      p = pp; q = qq; r = rr;
      put p= q= r=;
      solve with clp / findallsolns;
      a[p,q,r] = _NSOL_ * fact(p) * fact(q) * fact(r) / (2 * (p + q + r));
   end;
   print a;
quit;
