/* College Mathematics Journal Problem 1328 */
/* For s, t positive integers, ﬁnd the maximum possible area for a triangle bounded by the coordinate axes and a line tangent to x^(1/s) + y^(1/t) = 1. */

/* tangent line at (x0, y0):
\frac{1}{s}x_{0}^{\frac{1}{s}-1}x + \frac{1}{t}y_{0}^{\frac{1}{t}-1}y = \frac{1}{s}x_{0}^{\frac{1}{s}} + \frac{1}{t}y_{0}^{\frac{1}{t}} */

/* x-intercept:
x_{0}(1-s/t) + (s/t)x_{0}^(1-1/s) */

/* y-intercept:
y_{0}(1-t/s) + (t/s)y_{0}^(1-1/t) */

%let s = 2;
%let t = 3;

proc optmodel;
   num s = &s, t = &t;
   num guess = 2 * s^s * t^t / (s+t)^(s+t);

   var x0 >= 0, y0 >= 0;
   con x0^(1/s) + y0^(1/t) = 1;
   max area = 0.5 * (x0*(1-s/t) + (s/t)*x0^(1-1/s)) * (y0*(1-t/s) + (t/s)*y0^(1-1/t));

/*    x0.init = (s / (s + t))^s; */
/*    y0.init = (t / (s + t))^t; */

   solve with nlp / ms seed=1;

   print x0 y0 area guess;
   create data SolutionData from x0 y0 area guess;
quit;

data PlotData;
   set SolutionData;
   length id 8;
   keep id pointOrder x y xCurve yCurve xBand yLower yUpper xLine yLine xBase yBase xSide ySide xtangent ytangent yIntercept tangentSlope;

   xIntercept = x0*(1-&s/&t) + (&s/&t)*x0**(1-1/&s);
   yIntercept = y0*(1-&t/&s) + (&t/&s)*y0**(1-1/&t);
   tangentSlope = -yIntercept / xIntercept;
   id = 1;

   pointOrder = 1; x = 0;          y = 0;          output;
   pointOrder = 2; x = xIntercept; y = 0;          output;
   pointOrder = 3; x = 0;          y = yIntercept; output;

   pointOrder = 1; xLine = 0;          yLine = yIntercept; output;
   pointOrder = 2; xLine = xIntercept; yLine = 0;          output;

   pointOrder = 1; xBase = 0;          yBase = 0; output;
   pointOrder = 2; xBase = xIntercept; yBase = 0; output;

   pointOrder = 1; xSide = 0; ySide = 0;          output;
   pointOrder = 2; xSide = 0; ySide = yIntercept; output;

   do pointOrder = 0 to 200;
      x = .;
      y = .;
      xLine = .;
      yLine = .;
      xBase = .;
      yBase = .;
      xSide = .;
      ySide = .;
      xCurve = pointOrder / 200;
      yCurve = (1 - xCurve**(1/&s))**&t;
      xBand = xIntercept * pointOrder / 200;
      yLower = 0;
      yUpper = yIntercept * (1 - pointOrder / 200);
      xtangent = .;
      ytangent = .;
      if pointOrder = 100 then do;
         xtangent = x0;
         ytangent = y0;
      end;
      output;
   end;
run;

proc sort data=PlotData;
   by id pointOrder;
run;

title "Optimal Triangle for s=&s, t=&t";
proc sgplot data=PlotData noautolegend aspect=1;
   series x=xCurve y=yCurve / lineattrs=(thickness=2);
   series x=xLine y=yLine / lineattrs=(thickness=2 color=red);
   series x=xBase y=yBase / lineattrs=(thickness=2 color=red);
   series x=xSide y=ySide / lineattrs=(thickness=2 color=red);
   scatter x=xtangent y=ytangent / markerattrs=(symbol=circlefilled color=red size=9);
   xaxis label="x" min=0;
   yaxis label="y" min=0;
run;
title;