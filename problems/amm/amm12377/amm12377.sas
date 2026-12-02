proc optmodel printlevel=0;
   num n, i;

   var D {1..n} >= 0 <= 9 integer;
   con Leading:
      D[1] >= 1;
   con Prefix {j in 1..i-1}:
      D[j] <= D[j+1];
   con Drop:
      D[i] > D[i+1];
   con Suffix {j in i+1..n-1}:
      D[j] <= D[j+1];

   set NSET = 2..3;
   num a {nn in NSET, 1..nn-1} init 0;
   num b {nn in NSET, ii in 1..nn-1} = sum {j in 1..9, k in 0..j-1} comb(ii+j-2,ii-1)*comb(nn-ii-1+9-k,nn-ii-1);
   do n = NSET;
      put n=;
      do i = 1..n-1;
         solve with clp / findallsolns;
         put _NSOL_=;
         for {s in 1.._NSOL_} do;
            for {j in 1..n} put D[j].sol[s] @;
            put;
         end;
         a[n,i] = _NSOL_;
      end;
      create data outdata from [n i] a b;
      submit;
         data _null_;
            file 'summary.dat';
            set outdata;
            put n i a b;
         run;
      endsubmit;
   end;
   put a[*];
quit;
