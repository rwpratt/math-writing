libname lib '.';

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

proc optmodel;
   set <&type,&type> EDGES;
/*   read data links into EDGES=[from to];*/
   read data lib.mm2158n31links into EDGES=[from to];
   EDGES = EDGES diff {<1,8>,<2,7>,<5,20>,<6,19>,<7,9>,<13,23>};
   set NODES init union {<i,j> in EDGES} {i,j};
   put (card(NODES))= (card(EDGES))=;

   var UseNode {NODES} binary;
   max NumUsedNodes = sum {i in NODES} UseNode[i];
   con Independent {<i,j> in EDGES}:
      UseNode[i] + UseNode[j] <= 1;

   solve;
   put ({i in NODES: UseNode[i].sol > 0.5})=;
quit;
/* if > n/2, then not Hamiltonian */
/* 15 <= 31/2, so no conclusion */
