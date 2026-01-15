/ whenwords v0.1.0 - Human-friendly time formatting for q/kdb+

\d .ww

/ Constants
MONTHS:`January`February`March`April`May`June`July`August`September`October`November`December;
WEEKDAYS:`Sunday`Monday`Tuesday`Wednesday`Thursday`Friday`Saturday;

/ Helper: Unix timestamp to date dict
ts2d:{[ts]
  d:`date$1970.01.01+ts%86400;
  `year`month`day!(`year$d;`mm$d;`dd$d)
  }

/ Helper: day of week (0=Sun, 1=Mon, ..., 6=Sat)
dow:{[ts]
  d:`date$1970.01.01+ts%86400;
  mod[d+6;7]  / q uses 0=Sat, convert to 0=Sun
  }

/ timeago - relative time string
timeago:{[ts;ref]
  diff:abs delt:ref-ts;
  n:floor 0.5+diff;  / for use in calculations

  res:$[diff<45;"just now";
    diff<90;"1 minute";
    diff<2700;[n:floor 0.5+diff%60;(string n),$[n=1;" minute";" minutes"]];
    diff<5400;"1 hour";
    diff<79200;[n:floor 0.5+diff%3600;(string n),$[n=1;" hour";" hours"]];
    diff<129600;"1 day";
    diff<2246400;[n:floor 0.5+diff%86400;(string n),$[n=1;" day";" days"]];
    diff<3974400;"1 month";
    diff<27648000;[n:floor 0.5+diff%2628000;(string n),$[n=1;" month";" months"]];
    diff<47347200;"1 year";
    [n:floor 0.5+diff%31536000;(string n),$[n=1;" year";" years"]]
  ];

  $[res~"just now";res;delt<0;"in ",res;res," ago"]
  }

/ duration - format seconds as human duration
duration:{[secs;opts]
  if[secs<0;'`negative_duration];
  compact:$[99h=type opts;$[`compact in key opts;opts`compact;0b];0b];
  maxu:$[99h=type opts;$[`max_units in key opts;opts`max_units;2];2];

  / Unit sizes and names
  units:31536000 2592000 86400 3600 60 1;
  names:("year";"month";"day";"hour";"minute";"second");

  / Calculate unit values
  v:6#0;r:secs;
  v[0]:floor r%units 0;r-:v[0]*units 0;
  v[1]:floor r%units 1;r-:v[1]*units 1;
  v[2]:floor r%units 2;r-:v[2]*units 2;
  v[3]:floor r%units 3;r-:v[3]*units 3;
  v[4]:floor r%units 4;r-:v[4]*units 4;
  v[5]:r;

  / Zero case
  if[0=sum v;:$[compact;"0s";"0 seconds"]];

  / Non-zero units (limit to maxu without padding)
  nz:(maxu&count nz)#nz:where 0<v;

  / Format with pluralization
  parts:{[val;nm;cpt]
    $[cpt;
      (string val),first nm;
      (string val)," ",nm,$[val=1;"";"s"]
    ]
    }'[v[nz];names[nz];count[nz]#compact];

  ($[compact;" ";", "])sv parts
  }

/ parse_duration - parse string to seconds
parse_duration:{[s]
  s:trim s;
  if[0=count s;'`empty_string];
  s:lower s;

  / Colon notation (h:mm or h:mm:ss)
  if[":"in s;
    p:"J"$":"vs s;
    $[3=count p;:(p[0]*3600)+(p[1]*60)+p 2;
      2=count p;:(p[0]*3600)+p[1]*60;
      '`invalid_colon]
  ];

  / Unit multipliers
  umult:1 1 1 1 1 60 60 60 60 60 3600 3600 3600 3600 3600 86400 86400 86400 604800 604800 604800 604800 604800;
  ukeys:`s`sec`secs`second`seconds`m`min`mins`minute`minutes`h`hr`hrs`hour`hours`d`day`days`w`wk`wks`week`weeks;

  / Clean string
  s:ssr[ssr[ssr[s;" and ";" "];" , ";" "];",";" "];

  / Split concatenated units (e.g., "2h30m" -> "2h 30m")
  i:0;result:"";
  while[i<count s;
    c:s i;
    result,:enlist c;
    / If current char is a letter and next is a digit or minus, add space
    if[(i+1<count s)and(c within("a";"z"))and(s[i+1]in"0123456789-");
      result,:enlist" "
    ];
    i+:1;
  ];
  s:result;

  / Parse number-unit pairs
  total:0f;i:0;words:(" "vs s)except enlist"";

  while[i<count words;
    w:words i;
    / Check if starts with digit
    if[(0<count w)and first[w]in"0123456789.";
      / Find where number ends
      numEnd:first where not w in"0123456789.";
      numEnd:$[null numEnd;count w;numEnd];
      num:"F"$numEnd#w;
      unit:numEnd _ w;

      / If no unit in same word, check next word
      if[(0=count unit)and i+1<count words;i+:1;unit:words i];
      if[0=count unit;'`bare_number];

      unitSym:`$unit;
      if[not unitSym in ukeys;'`unknown_unit];
      total+:num*umult ukeys?unitSym;
    ];
    i+:1;
  ];

  if[total<=0;'`invalid_duration];
  `long$total
  }

/ human_date - contextual date string
human_date:{[ts;ref]
  td:`date$1970.01.01+ts%86400;
  rd:`date$1970.01.01+ref%86400;
  dd:`int$rd-td;  / Days from ts to ref (positive = ts is in past)

  $[0=dd;"Today";
    1=dd;"Yesterday";
    -1=dd;"Tomorrow";
    (dd>=2)and dd<=6;"Last ",string WEEKDAYS dow ts;
    (dd>=-6)and dd<=-2;"This ",string WEEKDAYS dow ts;
    / Calendar format
    [dt:ts2d ts;rdt:ts2d ref;
     m:MONTHS dt[`month]-1;
     y:string dt`year;ry:string rdt`year;
     $[y~ry;string[m]," ",string dt`day;string[m]," ",string[dt`day],", ",y]
    ]
  ]
  }

/ date_range - smart date range formatting
date_range:{[start;end]
  / Swap if needed
  if[start>end;tmp:start;start:end;end:tmp];

  / Get components
  sd:ts2d start;ed:ts2d end;
  sDate:`date$1970.01.01+start%86400;
  eDate:`date$1970.01.01+end%86400;
  sm:MONTHS sd[`month]-1;
  em:MONTHS ed[`month]-1;

  / Format based on span
  $[sDate=eDate;
    string[sm]," ",string[sd`day],", ",string sd`year;
    (sd[`month]=ed`month)and sd[`year]=ed`year;
    string[sm]," ",string[sd`day],"–",string[ed`day],", ",string sd`year;
    sd[`year]=ed`year;
    string[sm]," ",string[sd`day]," – ",string[em]," ",string[ed`day],", ",string sd`year;
    string[sm]," ",string[sd`day],", ",string[sd`year]," – ",string[em]," ",string[ed`day],", ",string ed`year
  ]
  }

\d .
