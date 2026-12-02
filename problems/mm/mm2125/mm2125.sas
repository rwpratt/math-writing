/* Mathematics Magazine problem 2125 (June 2021) */

data links;
	input i j;
	datalines;
2 7
2 9
3 8
3 9
4 7
4 8
5 6
7 9
;

proc optmodel sessref=sascas1;
	set NODES = 0..9;
	set <num,num> LINKS;
	read data links into LINKS=[i j];
	set VALUES = 1..100-card(NODES);
	set NODE_PAIRS = {i in NODES, j in NODES: i < j};

	var Assign {NODES, VALUES} binary;
	con OneValuePerNode {i in NODES}:
		sum {v in VALUES} Assign[i,v] = 1;
	impvar AssignedValue {i in NODES} = sum {v in VALUES} v * Assign[i,v];
	con ValueSum:
		sum {i in NODES} AssignedValue[i] = 100;
/*	con GCD {<i,j> in NODE_PAIRS, vi in VALUES, vj in VALUES}:*/
/*		Assign[i,vi] * Assign[j,vj] = ((<i,j> in LINKS) = (gcd(vi,vj) > 1));*/
	var GCDSlack {<i,j> in LINKS, vi in VALUES, vj in VALUES: gcd(vi,vj) = 1} >= 0;
	con GCD {<i,j> in LINKS, vi in VALUES, vj in VALUES: gcd(vi,vj) = 1}:
		Assign[i,vi] + Assign[j,vj] <= 1 + GCDSlack[i,j,vi,vj];
	var GCD2Slack {<i,j> in NODE_PAIRS diff LINKS, vi in VALUES, vj in VALUES: gcd(vi,vj) > 1} >= 0;
	con GCD2 {<i,j> in NODE_PAIRS diff LINKS, vi in VALUES, vj in VALUES: gcd(vi,vj) > 1}:
		Assign[i,vi] + Assign[j,vj] <= 1 + GCD2Slack[i,j,vi,vj];
	
	min Infeasibility = 
		sum {<i,j> in LINKS, vi in VALUES, vj in VALUES: gcd(vi,vj) = 1} GCDSlack[i,j,vi,vj]
	 + sum {<i,j> in NODE_PAIRS diff LINKS, vi in VALUES, vj in VALUES: gcd(vi,vj) > 1} GCD2Slack[i,j,vi,vj];

	solve with milp / concurrent=true nthreads=16;
	print AssignedValue;
	print {<i,j> in LINKS, vi in VALUES, vj in VALUES: gcd(vi,vj) = 1 and GCDSlack[i,j,vi,vj].sol > 0.5} GCDSlack;
	print {<i,j> in NODE_PAIRS diff LINKS, vi in VALUES, vj in VALUES: gcd(vi,vj) > 1 and GCD2Slack[i,j,vi,vj].sol > 0.5} GCD2Slack;
quit;
