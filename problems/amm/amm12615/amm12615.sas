/* American Mathematical Monthly, Problem 12615 */
/* Every polynomial can be expressed as a sum of at most three palindromic polynomials. */

proc optmodel;
   num n init 7; /* Degree of the polynomial */
   num a {0..n}; /* Coefficients of the polynomial */
   /* Random coefficients for the polynomial */
/*   for {i in 0..n} a[i] = rand('UNIFORM',-10,10);*/
/*    for {i in 0..n} a[i] = rand('INTEGER',-10,10); */
    for {i in 0..n} a[i] = rand('INTEGER',-1,1);
   n = max {i in 0..n: a[i]} i;
   put n=;
   print a;

   set POLYNOMIALS = 1..3; /* Number of palindromic polynomials */
   set DEGREES = 0..n;

   /* Coefficients of the palindromic polynomials */
   var C {POLYNOMIALS, DEGREES} >= -100 <= 100;

   var IsPolynomial {POLYNOMIALS} binary;

   /* C[p,d] ne 0, equivalently, C[p,0] ne 0 */
   /* Indicator variables for the sign of constant for each palindromic polynomial */
   var IsPositive {POLYNOMIALS} binary;
   var IsNegative {POLYNOMIALS} binary;
   con Sign {p in POLYNOMIALS}:
      IsPositive[p] + IsNegative[p] = IsPolynomial[p];
   num eps = 1e-3;
   con Positive {p in POLYNOMIALS}:
      IsPositive[p] = 1 implies C[p,0] >= eps;
   con Negative {p in POLYNOMIALS}:
      IsNegative[p] = 1 implies C[p,0] <= -eps;

   /* Indicator variables for the degree of each palindromic polynomial */
   var IsDegree {POLYNOMIALS, DEGREES} binary;
   con OneDegree {p in POLYNOMIALS}:
      sum {d in DEGREES} IsDegree[p,d] = IsPolynomial[p];

   con MaxDegree {p in POLYNOMIALS, d in DEGREES, i in d+1..n}:
      IsDegree[p,d] = 1 implies C[p,i] = 0;

   /* Make the polynomials palindromic */
   con Palindromic {p in POLYNOMIALS, d in DEGREES, i in 0..ceil(d/2)-1}:
      IsDegree[p,d] = 1 implies C[p,i] = C[p,d-i];

   con Unused {p in POLYNOMIALS, i in 0..n}:
      IsPolynomial[p] = 0 implies C[p,i] = 0;

   /* Sum of the palindromic polynomials equals the original polynomial */
   con Sum {i in 0..n}:
      sum {p in POLYNOMIALS} C[p,i] = a[i];
   
   /* expand; */

   impvar Degree {p in POLYNOMIALS} = sum {d in DEGREES} d * IsDegree[p,d];

   con Symmetry {p in POLYNOMIALS: p+1 in POLYNOMIALS}:
      Degree[p] >= Degree[p+1];

   /* construct primalin */
   /* first palindromic polynomial matches top half of given polynomial */
   for {i in n..ceil(n/2) by -1} do;
      fix C[1,i]   = a[i];
      fix C[1,n-i] = C[1,i];
   end;
   /* find largest term x^m that does not match */
   /* if all match, then original was already palindromic */
   /* otherwise, polynomial 2 will be degree m, 
      and polynomial 3 will be degree (at most?) m-1 */
   num m init .;
   for {i in n..0 by -1} do;
      if C[1,i] ne a[i] then do;
         m = i;
         leave;
      end;
   end;
   put m=;
   for {i in m..ceil(m/2) by -1} do;
      put i=;
      fix C[2,i] = a[i] - C[1,i] - C[3,i];
      put C[2,i]=;
      put a[i]= (sum {p in POLYNOMIALS} C[p,i]);
      if m > 0 then do;
         fix C[2,m-i] = C[2,i];
         put C[2,m-i]=;
         fix C[3,m-i] = a[m-i] - C[1,m-i] - C[2,m-i];
         put C[3,m-i]=;
         /* this might be 0, leading to C[3,0] = 0 but some other C[3,i] ne 0 */
         if C[3,m-i] = 0 then do;
            put 'CORRECTION!!!!!!!!!!!!!!!!';
            C[3,m-i] = C[2,m-i]/2;
            C[2,m-i] = C[3,m-i];
            C[2,i] = C[2,m-i];
            put C[2,m-i]= C[3,m-i]=;
         end;
         put a[m-i]= (sum {p in POLYNOMIALS} C[p,m-i]);
         fix C[3,i-1] = C[3,m-i];
         put C[3,i-1]=;
      end;
   end;
   print a {i in 0..n} (sum {p in POLYNOMIALS} C[p,i]);

   /* min DegreeSum = sum {p in POLYNOMIALS} Degree[p]; */
   /* min DegreeSum = sum {p in {2}} Degree[p]; */
   min DegreeSum = sum {p in POLYNOMIALS} 100^-p * Degree[p];
   solve with milp / relobjgap=0 absobjgap=0;

/*    min AbsSum = sum {p in POLYNOMIALS, d in DEGREES} abs(C[p,d]); */
/*    solve linearize; */

   print Degree IsPositive IsNegative IsPolynomial;
   print {d in DEGREES, p in POLYNOMIALS} C[p,d];
quit;
