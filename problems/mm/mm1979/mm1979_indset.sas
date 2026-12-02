%let n = 4;

proc optmodel printlevel=0;
   num n = &n;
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
   set <num,num> ID_NODE;
   set COMPLEMENT = {u in NODES, v in NODES diff {u}: u < v} diff EDGES;
   solve with network / clique links=(include=COMPLEMENT) out=(cliques=ID_NODE);
   put _OROPTMODEL_NUM_['NUM_CLIQUES']=;
   put ID_NODE=;
   create data node_data from [id node]=ID_NODE x[node] y[node];
   create data edge_data from [i j]=EDGES
      x1=x[i] y1=y[i] x2=x[j] y2=y[j]
      drawspace='datavalue' linethickness=1 function='line';
quit;

proc sgplot data=node_data noautolegend aspect=1;* sganno=edge_data;
   by id;
   scatter x=x y=y / datalabel=node;
   xaxis display=none min=0 max=%eval(&n-1);
   yaxis display=none min=0 max=%eval(&n-1);
run;

