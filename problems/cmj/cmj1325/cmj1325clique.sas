proc optmodel printlevel=0;
   num n;
   set NODES = 1..n;
   set EDGES = {i in NODES, j in NODES: i < j and not(gcd(i,j) > 1 and mod(j,i) ne 0)};
   set CLIQUES init {};
   set NODES_c {CLIQUES} init {};
   set <num,num> ID_NODE;

   var Select {NODES} >= 0 integer;
   max NumSelected = sum {i in NODES} Select[i];
   con Clique {c in CLIQUES}:
      sum {i in NODES_c[c]} Select[i] <= 1;

   set SUPPORT = {i in NODES: Select[i].sol > 0.5};
   set NSET = 0..30;
   num a {NSET} init 0;
   do n = NSET;
      if n < 2 then continue;
      put n=;
      for {c in CLIQUES} NODES_c[c] = {};
      CLIQUES = {};
      solve with network / clique=(maxcliques=all) links=(include=EDGES) out=(cliques=ID_NODE);
      for {<c,i> in ID_NODE} do;
         CLIQUES = CLIQUES union {c};
         NODES_c[c] = NODES_c[c] union {i};
      end;
      for {c in CLIQUES} NODES_c[c] = NODES inter NODES_c[c];
      expand;
      solve relaxint;* with lp / algorithm=ip crossover=0;
      print Select;
      put SUPPORT=;
      print Clique.dual;
/*      for {c in CLIQUES: Clique[c].dual > 1e-3} put NODES_c[c];*/
      for {c in CLIQUES} put Clique[c].dual NODES_c[c];
      a[n] = _OBJ_;
   end;

   put a[*];
quit;


/* dual formulation */
proc optmodel printlevel=0;
   num n;
   set NODES = 1..n;
   set EDGES = {i in NODES, j in NODES: i < j and not(gcd(i,j) > 1 and mod(j,i) ne 0)};
   set CLIQUES init {};
   set NODES_c {CLIQUES} init {};
   set CLIQUES_i {NODES} init {};
   set <num,num> ID_NODE;

   var SelectClique {CLIQUES} >= 0 integer;
   min NumCliques = sum {c in CLIQUES} SelectClique[c];
   con Cover {i in NODES}:
      sum {c in CLIQUES_i[i]} SelectClique[c] >= 1;

   set SUPPORT = {c in CLIQUES: SelectClique[c].sol > 0.5};
   set NSET = 0..30;
   num a {NSET} init 0;
   do n = NSET;
      if n < 2 then continue;
      put n=;
      for {c in CLIQUES} NODES_c[c] = {};
      CLIQUES = {};
      for {i in NODES} CLIQUES_i[i] = {};
      solve with network / clique=(maxcliques=all) links=(include=EDGES) out=(cliques=ID_NODE);
      for {<c,i> in ID_NODE} do;
         CLIQUES = CLIQUES union {c};
         NODES_c[c] = NODES_c[c] union {i};
         CLIQUES_i[i] = CLIQUES_i[i] union {c};
      end;
      for {c in CLIQUES} NODES_c[c] = NODES inter NODES_c[c];
/*      expand;*/
      solve relaxint;* with lp / algorithm=ip crossover=0;
      print SelectClique;
      put SUPPORT=;
      /* for {c in SUPPORT} put NODES_c[c]=; */
      for {c in CLIQUES} put SelectClique[c] NODES_c[c]=;
/*      print Cover.dual;*/
/*      for {i in NODES} put Cover[i].dual;*/
      a[n] = _OBJ_;
   end;

   put a[*];
quit;
