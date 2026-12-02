proc optmodel;
   num m = 2;
   num alpha {1..m};
   alpha[1] = 2/3;
   alpha[2] = 3/4;
 
/*   var p >= 0 <= 1 init 0.5;*/
   num p = 0.5;
/*   var k >= 1 integer;*/
   num k = 12;

   /* n[i,j] = number of times i heads are used to represent alpha[j] */
   var n {i in 0..k, j in 1..m} >= 0 <= comb(k,i) integer;
   con c {j in 1..m}:
      sum {i in 0..k} n[i,j] * p^n[i,j] * (1-p)^(k-n[i,j]) = alpha[j];
/*      sum {i in 0..k} n[i,j] = 2^k * alpha[j];*/
/*   min infeas = sum {j in 1..m} (sum {i in 0..k} n[i,j] * p^n[i,j] * (1-p)^(k-n[i,j]) - alpha[j])^2;*/
/*   min infeas = sum {j in 1..m} (sum {i in 0..k} n[i,j] - 2^k * alpha[j])^2;*/

   solve with LSO;
/*   solve with QP relaxint;*/
   put p= k= n[*]=;
   print c.body c.ub;
quit;

%macro varlist(k,m);
   p
   %do i = 0 %to &k;
      %do j = 1 %to &m;
         , n_&i._&j
      %end;
   %end;
%mend varlist;

%macro accumulate(k,m);
   %do j = 1 %to &m;
      sj = -alpha[&j];
      %do i = 0 %to &k;
         sj = sj + n_&i._&j * p**n_&i._&j * (1-p)**(&k-n_&i._&j);
      %end;
      s = s + sj**2;
   %end;
%mend accumulate;

%macro define_obj(k,m);
   proc fcmp outlib=sasuser.myfuncs.test;
      function infeas(%varlist(&k,&m));
         array alpha{&m} / nosym;
         rc = read_array('alphadata',alpha);
         s = 0;
         sj = 0;
         %accumulate(&k,&m)
         return (s);
      endsub;
   run;
%mend define_obj;

%macro define_vars(k,m);
   data vardata(drop=i j);
      format _id_ $8.;
      /* var p >= 0 <= 1; */
      _type_ = 'C';
      _lb_ = 0;
      _ub_ = 1;
/*      _lb_ = 0.5;*/
/*      _ub_ = 0.5;*/
      _id_ = 'p';
      output;
      /* var n {i in 0..k, j in 1..m} >= 0 <= comb(k,i) integer; */
      _type_ = 'I';
      _lb_ = 0;
      do i = 0 to &k;
         _ub_ = comb(&k,i);
         do j = 1 to &m;
            _id_ = compress('n_'||put(i,best.)||'_'||put(j,best.));
            output;
         end;
      end;
   run;
%mend define_vars;

data objdata;
   _id_       = 'f';
   _function_ = 'infeas';
   _sense_    = 'min';
run;

options cmplib=sasuser.myfuncs;

%macro solve(k,m);
   %define_vars(&k,&m);
   %define_obj(&k,&m);
   proc optlso
   /*   popsize=1000 nglobal=100*/
      variables=vardata
      objective=objdata
      primalout=primalout&k;
      readarray alphadata;
   run;
%mend solve;

%macro solve_loop(m);
   %let k = 0;
   %do %until (%sysevalf(&obj < 1e-8));
      %let k = %eval(&k+1);
      %solve(&k,&m);
      data _null_;
         set primalout&k(obs=1);
         call symputx('obj',_value_);
      run;
      %put k=&k obj=&obj;
   %end;
%mend solve_loop;

data alphadata;
   alpha = 2/3;
run;
%solve_loop(1);

data alphadata;
   alpha = 3/4;
run;
%solve_loop(1);

data alphadata;
   alpha = 2/3;
   output;
   alpha = 3/4;
   output;
run;
%solve_loop(2);


/* no objective but nonlinear constraint */
data nlincondata;
   _id_ = 'infeas';
   _lb_ = 0;
   _ub_ = 0;
run;

proc optlso
/*   popsize=1000 nglobal=100*/
   variables=vardata
   nlincon=nlincondata
   primalout=primalout;
   readarray alphadata;
run;
