/* College Mathematics Journal, Problem 1249 */

proc optmodel printlevel=0;
   num n = 10;
   set ELEMENTS = 0..n-1;
   set SUBSETS = 0..2^n-1;
   set ELEMENTS_s {s in SUBSETS} = {i in ELEMENTS: band(2^i,s)};
   set SUBSETS_k {k in 1..n} = {s in SUBSETS: card(ELEMENTS_s[s]) = k};

   var A {ELEMENTS};
   con C {k in 1..n}:
      sum {s in SUBSETS_k[k]} prod {i in ELEMENTS_s[s]} (1-A[i]) = 0;

   num kThis;
   min MinZ = sum {s in SUBSETS_k[kThis]} prod {i in ELEMENTS_s[s]} A[i];
   max MaxZ = MinZ;

   num lb {1..n};
   num ub {1..n};
   do kThis = 1 to n;
/*      expand;*/
      put kThis=;
      solve obj MinZ with nlp / ms;
      lb[kThis] = _OBJ_;
      print A;
      solve obj MaxZ with nlp / ms;
      ub[kThis] = _OBJ_;
      print A;
   end;
   print lb ub {k in 1..n} (comb(n,k));
quit;
