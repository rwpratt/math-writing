libname lib '.';

proc optmodel printlevel=0;
   set <num,num> EDGES;
   read data lib.mm2158n31links into EDGES=[from to];
   EDGES = EDGES diff {<6,19>,<1,8>};
   set NODES init union {<i,j> in EDGES} {i,j};
   NODES = 1..card(NODES);
   set COMPONENTS = 1..card(NODES);

   var RemoveNode {NODES} binary;
   var UseComponent {COMPONENTS} binary;
   var IsNodeComponent {NODES, COMPONENTS} binary;
   impvar NumRemovedNodes = sum {i in NODES} RemoveNode[i];
   impvar NumUsedCOMPONENTS = sum {c in COMPONENTS} UseComponent[c];
   max Objective = NumUsedCOMPONENTS - NumRemovedNodes;
   con RemoveOrComponent {i in NODES}:
      sum {c in COMPONENTS} IsNodeComponent[i,c] + RemoveNode[i] = 1;
   con UseComponentImpliesSomeNode {c in COMPONENTS}:
      UseComponent[c] <= sum {i in NODES} IsNodeComponent[i,c];
   /* if i and j adjacent and neither removed, then same component */
   con SameComponent {<i,j> in EDGES, ci in COMPONENTS, cj in COMPONENTS diff {ci}}:
      (1 - RemoveNode[i]) + (1 - RemoveNode[j]) + IsNodeComponent[i,ci] + IsNodeComponent[j,cj] <= 3;
   con Nontrivial:
      NumRemovedNodes >= 1;

   solve;
   put ({i in NODES: RemoveNode[i].sol > 0.5})=;
   put ({c in COMPONENTS: UseComponent[c].sol > 0.5})=;
   print IsNodeComponent;
quit;
