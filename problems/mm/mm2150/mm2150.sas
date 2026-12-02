proc optmodel;
   set POINTS = 1..3;
   var R {POINTS} >= 0;
   var Theta {POINTS} >= 0 <= 2*constant('PI');
   set PAIRS = {i in POINTS, j in POINTS: i < j};
   max Area = (1/2) * sum {<i,j> in PAIRS} (-1)^(j-i+1) * abs(R[i] * R[j]) * sin(Theta[j]-Theta[i]);
   con Cardioid {i in POINTS}:
      R[i] = 1 + cos(Theta[i]);

   solve with nlp / ms;
   print R Theta;
   create data points from [i]=POINTS function='text' drawspace='datavalue'
      label=('P'||i) x1=(R[i]*cos(Theta[i])) y1=(R[i]*sin(Theta[i])); 
quit;

data cardioid;
   do theta = 0 to 2*constant('PI') by 0.01;
      r = 1 + cos(theta);
      x = r * cos(theta);
      y = r * sin(theta);
      output;
   end;
run;

data polygon;
   length function $8.;
   set points;
   if _N_ = 1 then function = 'polygon';
   else function = 'polycont';
   display = 'all';
   linecolor = 'red';
   fillcolor = 'red';
   transparency = 0.5;
run;

data sganno;
   length function $8.;
   set points polygon;
run;

proc sgplot data=cardioid sganno=sganno aspect=1;
   series x=x y=y;
run;
