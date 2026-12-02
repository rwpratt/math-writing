/* Mathematics Magazine 87 (December 2014), Problem 1959 */
/* n = positive integer
   S = n-subsets of {1,...,2n}
   undirected graph with vertex set S
   edge {A,B} if B = {1,...,2n} \ A or B = {2n + 1 - i: i in A}
   how many connected components?
*/
/* seems to agree with http://oeis.org/A045723 */

proc optmodel;
   num nmax = 8;
   set NSET = 1..nmax;
   num n;
   set ELEMENTS = 1..2*n;

   /* each subset of ELEMENTS corresponds to a binary number */
   set SUBSETS = 0..2^card(ELEMENTS)-1;
   /* ELEMENTS_s[s] = elements in subset s */
   set ELEMENTS_s {s in SUBSETS} = {k in ELEMENTS: band(s,2^(k-1))};
   set NODES = {s in SUBSETS: card(ELEMENTS_s[s]) = n};
   set EDGES = {i in NODES, j in NODES: i < j and
      (
      ((card(ELEMENTS_s[i] inter ELEMENTS_s[j]) = 0 and card(ELEMENTS_s[i] union ELEMENTS_s[j]) = 2*n))
      or
      card(ELEMENTS_s[i] symdiff setof {k in ELEMENTS_s[j]} (2*n+1-k)) = 0
      or
      card(ELEMENTS_s[j] symdiff setof {k in ELEMENTS_s[i]} (2*n+1-k)) = 0
      )
      };
   num numnodes {NSET};
   num numedges {NSET};
   num numcomps {NSET};
   num a {nn in NSET} = (comb(2*nn,nn) + (if mod(nn,2) = 0 then comb(nn,nn/2)) + 2^nn) / 4;

   do n = NSET;
      put n=;
/*      for {i in NODES} put i ' ' i binary10. ' ' ELEMENTS_s[i];*/
/*      for {<i,j> in EDGES} put ELEMENTS_s[i] ELEMENTS_s[j];*/
      solve with network / concomp links=(include=EDGES);
      numnodes[n] = card(NODES);
      numedges[n] = card(EDGES);
      numcomps[n] = _OROPTMODEL_num_['NUM_COMPONENTS']; 
   end;
   print numnodes numedges numcomps a;
quit;
