/*libname lib '.';*/

/* https://math.stackexchange.com/questions/2646563/show-that-a-graph-has-no-hamiltonian-cycle */
data links;
   input from $ to $ @@;
   datalines;
a b  a f  a m  b c  b d  b e  c h  c k  d f  d g  e g
e h  f i  f k  g i  g j  h j  h m  i l  j l  k l  l m
;
%let type = str;

/* https://math.stackexchange.com/questions/1008494/how-to-prove-that-no-hamiltonian-cycle-exists-in-the-graph */
data links;
   input from $ to $ @@;
   datalines;
a b  a c  a d  a e  b f  b g
c f  c g  d f  d g  e f  e g
f g
;
%let type = str;

/* Tutte graph */
data links;
   input from to @@;
   datalines;
0 1  0 2  0 3  1 4  1 26  2 10  2 11  3 18  3 19  4 5  4 33  5 6  5 29  6 7
6 27  7 8  7 14  8 9  8 38  9 10  9 37  10 39  11 12  11 39  12 13  12 35
13 14  13 15  14 34  15 16  15 22  16 17  16 44  17 18  17 43  18 45  19 20
19 45  20 21  20 41  21 22  21 23  22 40  23 24  23 27  24 25  24 32  25 26
25 31  26 33  27 28  28 29  28 32  29 30  30 31  30 33  31 32  34 35  34 38
35 36  36 37  36 39  37 38  40 41  40 44  41 42  42 43  42 45  43 44 
;
%let type = num;

/* Petersen graph */
data links;
   input from to @@;
   datalines;
0 1  0 4  0 5  1 2  1 6  2 3  2 7  3 4  3 8  4 9  5 7  5 8  6 8  6 9  7 9 
;
%let type = num;

/* reduced graph */
data links;
   input from to;
   datalines;
1 3
1 15
1 24
3 6
3 13
12 13
3 22
4 5
4 12
4 21
5 11
5 31
22 31
6 10
6 30
21 30
10 15
10 26
14 26
11 14
11 25
24 25
12 24
14 22
15 21
;
%let type = num;

/* https://math.stackexchange.com/questions/4715427/showing-that-a-specific-graph-is-not-hamiltonian */
data links;
   input from to @@;
   datalines;
1 2  1 3  1 4  1 8  2 5  2 6  3 6  3 7  4 5  4 11
5 9  6 9  6 10  7 8  7 10  8 11  9 11  10 11
;
%let type = num;

/* https://math.stackexchange.com/questions/2060344/prove-that-given-graph-isnt-hamiltonian */
data links;
   input from $ to $ @@;
   datalines;
A B  A J  B C  B K  C D  C H  D E  D J
E F  E K  F H  H I  I J  I K
;
%let type = str;

/* https://math.stackexchange.com/questions/4435745/proving-a-graph-does-not-have-a-hamilton-circuit */
data links;
   input from $ to $ @@;
   datalines;
P Q  Q R  R S  S T  T V  V W  W X  X Y
P V  Q W  R V  R X  S W  S Y  V Y
;
%let type = str;

/* https://math.stackexchange.com/questions/4365999/prove-that-a-graph-is-or-isnt-hamiltonian */
data links;
   input from to @@;
   datalines;
1 2  1 3  1 4  1 5  1 7  2 4  2 6  3 5  3 8
4 6  4 8  5 6  5 8  6 7  6 9  7 8  7 9  8 9
;
%let type = num;

/* https://math.stackexchange.com/questions/3085094/is-this-graph-hamiltonian-and-how-to-prove-it-is-not */
data links;
   input from $ to $ @@;
   datalines;
A C  C E  E G  G I
B D  D K  K F  F L  L H  H J
M N  N O  O P
A B  B M  C D  K N  E F  L O  G H  I J  J P
;
%let type = str;

/* https://puzzling.stackexchange.com/questions/121949/visiting-all-strings-by-swapping */
/* See PuzzlingStackExchange121949.sas */
/*%let type = str;*/

/* https://puzzling.stackexchange.com/questions/127086/largest-sequence-of-adjacent-numbers-less-than-11-such-that-adjacent-number-divi */
data links;
   do from = 0 to 9;
      do to = from+1 to 10;
         if from = 0 or mod(to,from) = 0 then output;
      end;
   end;
run;
%let type = num;

/* https://math.stackexchange.com/questions/5091527/is-brute-force-the-only-known-method-to-rule-out-hamiltonicity */
data links;
   input from to @@;
   datalines;
1 2  1 5  1 10
2 3  2 8  3 4  3 6
4 10  5 6  5 7
6 9  7 8  8 9  9 10
;
%let type = num;
/* no certificate */

proc optmodel;
   set <&type,&type> EDGES;
   read data links into EDGES=[from to];
/*   read data lib.mm2158n31links into EDGES=[from to];*/
/*   EDGES = EDGES diff {<1,8>,<2,7>,<5,20>,<6,19>,<7,9>,<13,23>};*/
   set NODES init union {<i,j> in EDGES} {i,j};
   put (card(NODES))= (card(EDGES))=;

   /* sanity check on Hamiltonicity */
   solve with network / tsp links=(include=EDGES);
   /* should return infeasible */

   set COMPONENTS = 1..card(NODES);

   var RemoveNode {NODES} binary;
   var UseComponent {COMPONENTS} binary;
   var IsNodeComponent {NODES, COMPONENTS} binary;
   impvar NumRemovedNodes = sum {i in NODES} RemoveNode[i];
   impvar NumUsedComponents = sum {c in COMPONENTS} UseComponent[c];
   max Objective = NumUsedComponents - NumRemovedNodes;
   con RemoveOrComponent {i in NODES}:
      sum {c in COMPONENTS} IsNodeComponent[i,c] + RemoveNode[i] = 1;
   con UseComponentImpliesSomeNode {c in COMPONENTS}:
      UseComponent[c] <= sum {i in NODES} IsNodeComponent[i,c]
   suffixes=(block=c);
   /* if i and j adjacent and neither removed, then same component */
*   con SameComponent {<i,j> in EDGES, ci in COMPONENTS, cj in COMPONENTS diff {ci}}:
      (1 - RemoveNode[i]) + (1 - RemoveNode[j]) + IsNodeComponent[i,ci] + IsNodeComponent[j,cj] <= 3;
   var IsSameComponent {EDGES, COMPONENTS} binary;
   con SameComponent1 {<i,j> in EDGES, c in COMPONENTS, k in {i,j}}:
      IsSameComponent[i,j,c] <= IsNodeComponent[k,c]
   suffixes=(block=c);
   con SameComponent2 {<i,j> in EDGES}:
      (1 - RemoveNode[i]) + (1 - RemoveNode[j]) - 1 <= sum {c in COMPONENTS} IsSameComponent[i,j,c];
   con Nontrivial:
      NumRemovedNodes >= 1;

   /* optionally minimize the cardinality of the certificate */
/*   con ObjectiveCut:*/
/*      Objective >= 1;*/
/*   min Secondary = NumRemovedNodes;*/

   solve with milp / decomp;
   put NumRemovedNodes=;
   put ({i in NODES: RemoveNode[i].sol > 0.5})=;
   put NumUsedComponents=;
   put ({c in COMPONENTS: UseComponent[c].sol > 0.5})=;
   print IsNodeComponent;
quit;
