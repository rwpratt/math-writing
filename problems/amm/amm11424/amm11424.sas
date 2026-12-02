/* Find the number of bit strings of length n in which the number of 00 substrings
is equal to the number of 11 substrings. For example, when n = 4 we have 4 such bit
strings: 0011, 0101, 1010, and 1100. */

/* count() does not work correctly for overlaps
proc optmodel;
   set <str> STRINGS;
   for {n in 5..5} do;
      put n=;
      STRINGS = {''};
      for {1..n} STRINGS = union {s in STRINGS} {s||0, s||1};
      for {s in STRINGS} put s (count(s,'00'))= (count(s,'11'))=;
      STRINGS = {s in STRINGS: count(s,'00') = count(s,'11')};
      put STRINGS=;
      put (card(STRINGS))=;
   end;
quit;
*/

proc optmodel;
   set <str> STRINGS;
   num count00 {STRINGS};
   num count11 {STRINGS};
   for {n in 1..10} do;
      put n=;
      STRINGS = {''};
      for {1..n} STRINGS = union {s in STRINGS} {s||0, s||1};
      for {s in STRINGS} do;
         count00[s] = 0;
         count11[s] = 0;
         for {p in 1..n-1} do;
            if substr(s,p,2) = '00' then
               count00[s] = count00[s] + 1;
            else if substr(s,p,2) = '11' then
               count11[s] = count11[s] + 1;
         end;
      end;
      *print count00 count11;
      STRINGS = {s in STRINGS: count00[s] = count11[s]};
      put STRINGS=;
      put (card(STRINGS))=;
      put (2*comb(n-2,floor(n/2-1)))=;
   end;
quit;

proc optmodel;
   num n;
   set <str> STRINGS;
   num count00 {s in STRINGS} = card({p in 1..n-1: substr(s,p,2) = '00'});
   num count11 {s in STRINGS} = card({p in 1..n-1: substr(s,p,2) = '11'});
   do n=1..10;
      put n=;
      STRINGS = {''};
      for {1..n} STRINGS = union {s in STRINGS} {s||0, s||1};
      *print count00 count11;
      STRINGS = {s in STRINGS: count00[s] = count11[s]};
      put STRINGS=;
      put (card(STRINGS))=;
      put (2*comb(n-2,floor(n/2-1)))=;
   end;
quit;
