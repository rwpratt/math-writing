proc optmodel;
   num nmax = 200;
   set NSET = 0..nmax;
   num f {NSET};
   num n;

   var a >= 1 integer;
   var b >= 1 integer;
   var c >= 1 integer;
   con Partition:
      2*a + b + c = n;
   con Distinct:
      alldiff(a b c);
   con LessThan:
      b < c;

   do n = NSET;
      solve with clp / findallsolns;
      f[n] = _NSOL_;
   end;
   print f;
   create data fdata from [n] f;
quit;

data fdata;
   set fdata;
   diff = f - lag(f);
run;
