proc optmodel printlevel=0;
   num n;
   set IJK = {i in 0..n-1, j in 0..n-1, k in 0..n-1: i + j + k = n-1};
   set NODES = 0..card(IJK)-1;
   num id init 0;
   num node_id {IJK};
   num i_node {NODES};
   num j_node {NODES};
   num k_node {NODES};
   str node_label {NODES};
   num x {NODES};
   num y {NODES};

   set EDGES = {u in NODES, v in NODES diff {u}: u < v and (
      i_node[u] = i_node[v] or j_node[u] = j_node[v] or k_node[u] = k_node[v]
   )
   };

   var NumColors integer >= 1 <= card(NODES);
   var Color {NODES} integer >= 0 <= card(NODES)-1;
*   con Alldiff {<i,j> in EDGES}:
      alldiff(Color[i] Color[j]);
   con Alldiff_i {i in 0..n-1}:
      alldiff({u in NODES: i_node[u] = i} Color[u]);
   con Alldiff_j {j in 0..n-1}:
      alldiff({u in NODES: j_node[u] = j} Color[u]);
   con Alldiff_k {k in 0..n-1}:
      alldiff({u in NODES: k_node[u] = k} Color[u]);
/*   min MinMax = NumColors;*/
   con UseColor {u in NODES}:
      Color[u] + 1 <= NumColors;

/*   var Mod {NODES} binary;*/
/*   set STARTS = {u in NODES: u+1 in NODES and i_node[u] = i_node[u+1] and j_node[u] + 1 = j_node[u+1]};*/
*  con ConsecutiveUpCon {u in STARTS}:
      Color[u] + 1 = Color[u+1] + n * Mod[u];
/*   var IsConsecutiveUp {STARTS} binary;*/
/*   con ConsecutiveUpCon {u in STARTS}:*/
/*      reify(IsConsecutiveUp[u], Color[u] + 1 = Color[u+1] + n * Mod[u]);*/
/*   var IsConsecutiveDown {STARTS} binary;*/
/*   con ConsecutiveUpDown {u in STARTS}:*/
/*      reify(IsConsecutiveDown[u], Color[u+1] + 1 = Color[u] + n * Mod[u]);*/
/*   impvar IsConsecutive {u in STARTS} = IsConsecutiveUp[u] + IsConsecutiveDown[u];*/
/*   min NumNotConsecutive = sum {u in STARTS} (1 - IsConsecutive[u]);*/

   num mincount = floor((n+1)/2);
   num maxcount = ceil((n+1)/2);
   con GccCon:
      GCC(Color, setof {k in 0..n-1} <k,mincount,maxcount>);

/*   goptions reset=all;*/
/*   options printerpath=svg animation=start animduration=0.5 animloop=no noanimoverlay nodate nosvgautoplay nobyline;*/
/*   ods printer file='MM1979.svg';*/
/*   ods html close;*/
/*   do n = 1 to 10;*/
/*   do n = 6 to 12 by 2;*/
   do n = 6 to 6;
/*   do n = 8 to 8;*/
      fix NumColors = n;
      put n=;
      id = 0;
      for {<i,j,k> in IJK} do;
         node_id[i,j,k] = id;
         i_node[id] = i;
         j_node[id] = j;
         k_node[id] = k;
         node_label[id] = '('||i||','||j||','||k||')';
         x[id] = (i + 2*j)/2;
         y[id] = sqrt(3)*i/2;
         id = id + 1;
      end;
      unfix Color;
/*      for {u in {9,12}} fix Color[u] = n;*/
      /* fix bottom row */
      for {u in 0..n-1} fix Color[u] = u;
      /* works for odd n */
/*      for {u in NODES} fix Color[u] = mod(j_node[u] + 2*i_node[u], n);*/
/*      for {u in NODES: i_node[u] <= (n-3)/2} fix Color[u] = mod(j_node[u] + 2*i_node[u], n);*/
/*      for {u in NODES: mod(i_node[u],2) = 0 and i_node[u] <= 1} fix Color[u] = mod(j_node[u] + 2*i_node[u], n);*/
/*      for {u in NODES: i_node[u] <= 1} fix Color[u] = mod(j_node[u] + 2*i_node[u], n);*/
      for {u in NODES: i_node[u] <= (n-2)/2 and j_node[u] = 0} do;
/*       put u= i_node[u]= j_node[u]=;*/
/*         fix Color[u] = 2*i_node[u];*/
      end;
      for {u in NODES: i_node[u] > (n-2)/2 and j_node[u] = 0} do;
/*       put u= i_node[u]= j_node[u]=;*/
/*         fix Color[u] = 2*n-1-2*i_node[u];*/
      end;
      for {u in NODES: i_node[u] > n/2 and j_node[u] = 0} do;
/*       put u= i_node[u]= j_node[u]=;*/
/*       fix Color[u] = 2*i_node[u]-n-1;*/
      end;
/*    expand / fix;*/
      solve with CLP / varselect=FIFO allsolns showprogress;
/*      put _NSOL_=;*/
/*      for {s in 1..min(_NSOL_,10)} do;*/
      for {s in 1.._NSOL_} do;
         create data node_data from [node] x y node_label Color[node].sol[s];
   *      create data edge_data from [i j]=EDGES
            x1=x[i] y1=y[i] x2=x[j] y2=y[j]
            drawspace='datavalue' linethickness=1 function='line';
         submit n s;
            title "n = &n, Solution &s";
            proc sgplot data=node_data noautolegend aspect=1;* sganno=edge_data;
               scatter x=x y=y / datalabel=Color group=Color;* markerchar=node;
               xaxis display=none;
               yaxis display=none;
            run;
         endsubmit;
      end;
   end;
/*   options animation=stop;*/
quit;
/*ods printer close;*/
/*ods html;*/
