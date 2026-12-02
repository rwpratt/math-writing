/* generalization of https://puzzling.stackexchange.com/questions/125303/coloring-of-a-5-x-5-chessboard */

proc optmodel printlevel=0;* sessref=sascas1;
   num n;
   set ROWS = 1..n^2+n-1;
   set COLS = ROWS;
   set CELLS = ROWS cross COLS;
   set COLORS = 1..n;
   set RECTANGLES = {i1 in ROWS, i2 in ROWS: i1 < i2} cross {j1 in COLS, j2 in COLS: j1 < j2};

   var IsColor {CELLS, COLORS} binary;

/*   var IsMonochromatic {RECTANGLES} binary;*/
   var IsMonochromatic {RECTANGLES} >= 0 suffixes=(block=0);
   min NumMonochromatic = sum {<i1,i2,j1,j2> in RECTANGLES} IsMonochromatic[i1,i2,j1,j2];
   con ForceMonochromatic {<i1,i2,j1,j2> in RECTANGLES, c in COLORS}:
      sum {<i,j> in {i1,i2} cross {j1,j2}} IsColor[i,j,c] - 4 + 1 <= IsMonochromatic[i1,i2,j1,j2];
/*   var IsMonochromatic {RECTANGLES, COLORS} binary;*/
/*   impvar NumMonochromaticByColor {c in COLORS} = sum {<i1,i2,j1,j2> in RECTANGLES} IsMonochromatic[i1,i2,j1,j2,c];*/
/*   min NumMonochromatic = sum {c in COLORS} NumMonochromaticByColor[c];*/
/*   con ForceMonochromatic {<i1,i2,j1,j2> in RECTANGLES, c in COLORS}:*/
/*      sum {<i,j> in {i1,i2} cross {j1,j2}} IsColor[i,j,c] - 4 + 1 <= IsMonochromatic[i1,i2,j1,j2,c]*/
/*   suffixes=(block=c);*/

   con OneColor {<i,j> in CELLS}:
      sum {c in COLORS} IsColor[i,j,c] = 1;

   set NSET = 2..3;
   num a {NSET};
   num lp {NSET};
   num color {CELLS};
   num NumMonochromaticByColor {c in COLORS} = 
      card({<i1,i2,j1,j2> in RECTANGLES: and {<i,j> in {i1,i2} cross {j1,j2}} (color[i,j] = c)});

/*   _MILP_OPTIONS_ = 'decomp';*/
/*   _MILP_OPTIONS_ = 'distributed=true nthreads=16 maxtime=3600';*/
/*   _MILP_OPTIONS_ = 'benders presolver=none';*/

   do n = NSET;
      put n=;
/*      solve with milp / maxtime=600;*/
/*      solve with milp / benders presolver=none primalin;*/
      solve;
      a[n] = _OBJ_;
      for {<i,j> in CELLS} do;
         for {c in COLORS: IsColor[i,j,c].sol > 0.5} do;
            color[i,j] = c;
            leave;
         end;
      end;
      print color;
      create data soldata from [i j] color;
      submit;
         proc sgplot data=soldata noautolegend aspect=1 noborder;
            heatmapparm x=j y=i colorresponse=color / outline;
            xaxis display=none;
            yaxis display=none reverse;
         run;
      endsubmit;
      print NumMonochromaticByColor;
      fix IsColor[1,1,1] = 1;
      solve relaxint;
      lp[n] = _OBJ_;
      print {<i,j> in CELLS} IsColor[i,j,1];
   end;
   print a lp;
quit;
/* a[2] = 2, a[3] <= 22 */
