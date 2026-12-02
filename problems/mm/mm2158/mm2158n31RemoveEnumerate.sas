libname lib '.';

proc optmodel printlevel=0;
   set <num,num> EDGES;
   read data lib.mm2158n31links into EDGES=[from to];
   EDGES = EDGES diff {<6,19>,<1,8>};
   set NODES init union {<i,j> in EDGES} {i,j};
   NODES = 1..card(NODES);
   set NODES_THIS;

   option nonotes;
/*   for {i in NODES} do;*/
/*      put i=;*/
/*      NODES_THIS = NODES diff {i};*/
/*      solve with network / concomp links=(include=EDGES) subgraph=(nodes=NODES_THIS);*/
/*      if _OROPTMODEL_NUM_['NUM_COMPONENTS'] > 1 then do;*/
/*         put _OROPTMODEL_NUM_['NUM_COMPONENTS']=;*/
/*         leave;*/
/*      end;*/
/*   end;*/
/*   for {i1 in NODES, i2 in NODES: i1 < i2} do;*/
/*      put i1= i2=;*/
/*      NODES_THIS = NODES diff {i1,i2};*/
/*      solve with network / concomp links=(include=EDGES) subgraph=(nodes=NODES_THIS);*/
/*      if _OROPTMODEL_NUM_['NUM_COMPONENTS'] > 2 then do;*/
/*         put _OROPTMODEL_NUM_['NUM_COMPONENTS']=;*/
/*         leave;*/
/*      end;*/
/*   end;*/
/*   for {i1 in NODES, i2 in NODES, i3 in NODES: i1 < i2 < i3} do;*/
/*      put i1= i2= i3=;*/
/*      NODES_THIS = NODES diff {i1,i2,i3};*/
/*      solve with network / concomp links=(include=EDGES) subgraph=(nodes=NODES_THIS);*/
/*      if _OROPTMODEL_NUM_['NUM_COMPONENTS'] > 3 then do;*/
/*         put _OROPTMODEL_NUM_['NUM_COMPONENTS']=;*/
/*         leave;*/
/*      end;*/
/*   end;*/
/*   for {i1 in NODES, i2 in NODES, i3 in NODES, i4 in NODES: i1 < i2 < i3 < i4} do;*/
/*      put i1= i2= i3= i4=;*/
/*      NODES_THIS = NODES diff {i1,i2,i3,i4};*/
/*      solve with network / concomp links=(include=EDGES) subgraph=(nodes=NODES_THIS);*/
/*      if _OROPTMODEL_NUM_['NUM_COMPONENTS'] > 4 then do;*/
/*         put _OROPTMODEL_NUM_['NUM_COMPONENTS']=;*/
/*         leave;*/
/*      end;*/
/*   end;*/
/*   for {i1 in NODES, i2 in NODES, i3 in NODES, i4 in NODES, i5 in NODES: i1 < i2 < i3 < i4 < i5} do;*/
/*      NODES_THIS = NODES diff {i1,i2,i3,i4,i5};*/
/*      solve with network / concomp links=(include=EDGES) subgraph=(nodes=NODES_THIS);*/
/*      if _OROPTMODEL_NUM_['NUM_COMPONENTS'] > 5 then do;*/
/*         put i1= i2= i3= i4= i5=;*/
/*         put _OROPTMODEL_NUM_['NUM_COMPONENTS']=;*/
/*         leave;*/
/*      end;*/
/*   end;*/
/*   for {i1 in NODES, i2 in NODES, i3 in NODES, i4 in NODES, i5 in NODES, i6 in NODES: i1 < i2 < i3 < i4 < i5 < i6} do;*/
/*      NODES_THIS = NODES diff {i1,i2,i3,i4,i5,i6};*/
/*      solve with network / concomp links=(include=EDGES) subgraph=(nodes=NODES_THIS);*/
/*      if _OROPTMODEL_NUM_['NUM_COMPONENTS'] > 6 then do;*/
/*         put i1= i2= i3= i4= i5= i6=;*/
/*         put _OROPTMODEL_NUM_['NUM_COMPONENTS']=;*/
/*         leave;*/
/*      end;*/
/*   end;*/
/*   for {i1 in NODES, i2 in NODES, i3 in NODES, i4 in NODES, i5 in NODES, i6 in NODES, i7 in NODES: i1 < i2 < i3 < i4 < i5 < i6 < i7} do;*/
/*      NODES_THIS = NODES diff {i1,i2,i3,i4,i5,i6,i7};*/
/*      solve with network / concomp links=(include=EDGES) subgraph=(nodes=NODES_THIS);*/
/*      if _OROPTMODEL_NUM_['NUM_COMPONENTS'] > 7 then do;*/
/*         put i1= i2= i3= i4= i5= i6= i7=;*/
/*         put _OROPTMODEL_NUM_['NUM_COMPONENTS']=;*/
/*         leave;*/
/*      end;*/
/*   end;*/
   for {i1 in NODES, i2 in NODES, i3 in NODES, i4 in NODES, i5 in NODES, i6 in NODES, i7 in NODES, i8 in NODES: i1 < i2 < i3 < i4 < i5 < i6 < i7 < i8} do;
      NODES_THIS = NODES diff {i1,i2,i3,i4,i5,i6,i7,i8};
      solve with network / concomp links=(include=EDGES) subgraph=(nodes=NODES_THIS);
      if _OROPTMODEL_NUM_['NUM_COMPONENTS'] > 8 then do;
         put i1= i2= i3= i4= i5= i6= i7= i8=;
         put _OROPTMODEL_NUM_['NUM_COMPONENTS']=;
         leave;
      end;
   end;
   option notes;
quit;
