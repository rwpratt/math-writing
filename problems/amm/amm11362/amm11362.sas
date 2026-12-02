/* 11362. Proposed by David Callan, University of Wisconsin, Madison, WI. A bit string
arc diagram is an undirected graph in which the vertices are the positions in a single
string of bits and the edges are called arcs due to the visual representation in which
they are drawn joining positions in the string. To be a good diagram, arcs must occur
only between unequal bits, and each bit may be the left endpoint of at most one arc.
Thus, the first diagram is good but, for two reasons, the second is not.

1 1 0 0 1 1 0 

1 1 0 0 1 1 0

There are six good diagrams on two bits, four with no arc and two with a single arc.
How many good diagrams are there on n bits? */

/* let a(n) be the number of good diagrams on n bits */
/* a(n) = (n+1)!, which can be obtained by conditioning on bit 1 */
/* first note that bits 2 through n form a good diagram on n - 1 bits
/* if bit 1 is the left endpoint of no arc, then bit 1 can be either 0 or 1,
   so this case yields 2 * a(n-1) good diagrams */
/* if the first bit is the left endpoint of one arc, then the right endpoint of this arc can be any bit 2 through n,
   and the value of bit 1 is completely determined by the value of the right endpoint,
   so this case yields (n-1) * a(n-1) good diagrams */
/* a(1) = 2, and a(n) = 2 * a(n-1) + (n-1) * a(n-1) = (n+1) *  a(n-1) */
/* so a(n) = (n+1)! */

%macro amm(n);
proc clp allsolns out=out&n;
   var (BIT_1-BIT_&n) = [0,1];
   %do i = 1 %to &n-1;
      %do j = &i+1 %to &n;
         var (ARC_&i._&j) = [0,1];
      %end;
   %end;
   /* if ARC_i_j = 1 then BIT_i + BIT_j = 1 */
   /* ARC_i_j + BIT_i + BIT_j <= 2 */
   /* ARC_i_j <= BIT_i + BIT_j */
   %do i = 1 %to &n-1;
      %do j = &i+1 %to &n;
         lincon ARC_&i._&j + BIT_&i + BIT_&j <= 2;
      %end;
   %end;
   %do i = 1 %to &n-1;
      %do j = &i+1 %to &n;
         lincon ARC_&i._&j <= BIT_&i + BIT_&j;
      %end;
   %end;
   /* each bit is endpoint of at most one arc */
   %do i = 1 %to &n;
      lincon 0
      %do j = &i+1 %to &n;
         + ARC_&i._&j
      %end;
      <= 1;
   %end;
run;
%mend;

%amm(1)
/* 2 sols */

%amm(2)
/* 6 sols */

%amm(3)
/* 24 sols */

%amm(4)
/* 120 sols */

data out4_numarcs;
   set out4;
   numarcs = sum(of ARC:);
run;

proc sql;
   select numarcs, count(*)
   from out4_numarcs
   group by numarcs;
quit;


proc sql;
   select sum(of ARC:) as num_arcs, count(*)
   from out4
   group by calculated num_arcs;
quit;

%amm(5)
/* 720 sols */

%amm(6)
/* 5040 sols */

%amm(7)
/* 40320 sols */

%amm(8)
/* 362880 */
