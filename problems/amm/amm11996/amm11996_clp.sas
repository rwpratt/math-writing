/* http://oeis.org/A110679 */

/* American Mathematical Monthly Problem 11996 */
/* tile 2-by-n rectangle with unit squares, dominoes, and right trominoes */

proc optmodel;
   num nmax = 10;
   set NSET = 0..nmax;
   /* number of fault-free tilings */
   num b {1..3} = [2,7,8];
   /* number of tilings */
   num a {n in NSET} = 
      (if n = 0 then 1 else sum {k in 1..n} b[min(k,3)]*a[n-k]);
   /* number of unit squares */
   num u {n in NSET} = 
      (if n = 0 then 0
      else if n = 1 then 2
      else 2*(a[n-1] + u[n-1]) 
      + 8*a[n-2] + 7*u[n-2] 
      + 8*sum {k in 3..n} (a[n-k] + u[n-k]));
   /* number of unit tiles */
   num t {n in NSET} = 
      (if n = 0 then 0
      else if n = 1 then 3
      else 3*a[n-1] + 2*t[n-1] 
      + 16*a[n-2] + 7*t[n-2] 
      + 8*sum {k in 3..n} (k*a[n-k] + t[n-k]));
   num a2 {NSET};
   num u2 {NSET};
   num t2 {NSET};

   num n;
   set TILES = /u d1 d2 t1 t2 t3 t4/;
   set RECTANGLE = 1..n cross 1..2;
   /* cells that are covered if top left corner of tile is <0,0> */
   set CELL_PATTERN {tile in TILES} =
      if tile = 'u' then {<0,0>}
      else if tile = 'd1' then {<0,0>,<1,0>}
      else if tile = 'd2' then {<0,0>,<0,1>}
      else if tile = 't1' then {<0,0>,<0,1>,<1,0>}
      else if tile = 't2' then {<0,0>,<0,1>,<1,1>}
      else if tile = 't3' then {<0,0>,<1,0>,<1,1>}
      else if tile = 't4' then {<0,1>,<1,0>,<1,1>}
      else {};
   /* edges <x1,y1,x2,y2> in tile if top left corner of tile is <0,0> */
   set EDGE_PATTERN {tile in TILES} =
      if tile = 'u' then {<0,0,1,0>,<1,0,1,1>,<1,1,0,1>,<0,1,0,0>}
      else if tile = 'd1' then {<0,0,2,0>,<2,0,2,1>,<2,1,0,1>,<0,1,0,0>}
      else if tile = 'd2' then {<0,0,0,2>,<0,2,1,2>,<1,2,1,0>,<1,0,0,0>}
      else if tile = 't1' then {<0,0,2,0>,<2,0,2,1>,<2,1,1,1>,<1,1,1,2>,<1,2,0,2>,<0,2,0,0>}
      else if tile = 't2' then {<0,0,0,2>,<0,2,2,2>,<2,2,2,1>,<2,1,1,1>,<1,1,1,0>,<1,0,0,0>}
      else if tile = 't3' then {<0,0,2,0>,<2,0,2,2>,<2,2,1,2>,<1,2,1,1>,<1,1,0,1>,<0,1,0,0>}
      else if tile = 't4' then {<0,2,2,2>,<2,2,2,0>,<2,0,1,0>,<1,0,1,1>,<1,1,0,1>,<0,1,0,2>}
      else {};
   /* cells that are covered if top left corner of tile is <i,j> */
   set COVERED_CELLS {tile in TILES, <i,j> in RECTANGLE} = 
      setof {<si,sj> in CELL_PATTERN[tile]} <si+i,sj+j>;
   /* edges <x1,y1,x2,y2> in tile if top left corner of tile is <i,j> */
   set EDGES {tile in TILES, <i,j> in RECTANGLE} = 
      setof {<x1,y1,x2,y2> in EDGE_PATTERN[tile]} <x1+i,y1+j,x2+i,y2+j>;

   /* Assign[t,i,j] = 1 if top left corner of tile is <i,j>; 0 otherwise */
   set TIJ = {tile in TILES, <i,j> in RECTANGLE: COVERED_CELLS[tile,i,j] within RECTANGLE};
   var Assign {TIJ} binary;
   con CoverOnce {<ri,rj> in RECTANGLE}:
      sum {<tile,i,j> in TIJ: <ri,rj> in COVERED_CELLS[tile,i,j]} Assign[tile,i,j] = 1;

   set SOLS = 1.._NSOL_;
   set <num,num,num,num> EDGES_s {SOLS} init {};
   do n = NSET;
      put n=;
      solve with clp noobj / findallsolns;
      a2[n] = _NSOL_;
      u2[n] = sum {<'u',i,j>  in TIJ, s in SOLS} Assign['u',i,j].sol[s];
      t2[n] = sum {<tile,i,j> in TIJ, s in SOLS} Assign[tile,i,j].sol[s];
      for {s in SOLS} 
         EDGES_s[s] = union {<tile,i,j> in TIJ: Assign[tile,i,j].sol[s] > 0.5} EDGES[tile,i,j];
      if n in 1..4 then do;
         create data ('soldata'||n) from [s x1 y1 x2 y2]={s in SOLS, <x1,y1,x2,y2> in EDGES_s[s]};
         submit n;
            proc sgpanel data=soldata&n noautolegend;
               panelby s / onepanel noborder noheader skipemptycells;
               vector x=x2 y=y2 / xorigin=x1 yorigin=y1 noarrowheads;
               rowaxis display=none;
               colaxis display=none reverse;
            run;
         endsubmit;
      end;
   end;
   print a a2 u u2 t t2;
quit;

