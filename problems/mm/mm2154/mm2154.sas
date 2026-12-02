/* Mathematics Magazine Problem 2154 */
/* find number of ordered partitions of n such that all parts are odd */

proc optmodel printlevel=0;
   num n, k;
   set SIZES = 1..n by 2;
   set POSITIONS = 1..k;

   var X {SIZES, POSITIONS} binary;
   con OneSizePerPosition {p in POSITIONS}:
      sum {s in SIZES} X[s,p] = 1;
   con Partition:
      sum {s in SIZES, p in POSITIONS} s * X[s,p] = n;

   set NSET = 1..10;
   num a {NSET} init 0;
   do n = NSET;
      do k = 1..n;
         put n= k=;
         solve with clp / findallsolns;
         a[n] = a[n] + _NSOL_;
      end;
      create data outdata from [n] a;
      submit;
         data _null_;
            file 'summary.dat';
            set outdata;
            put n a;
         run;
      endsubmit;
   end;
   put a[*];
quit;

/* 1 1 2 3 5 8 13 21 34 55 */
