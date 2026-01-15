/ qUnit - Minimal testing framework for q
/ Based on xUnit patterns, simplified for whenwords

\d .qu

/ Global test state
PASSED:0
FAILED:0
ERRORS:0
RESULTS:()

/ Reset test counters
reset:{`PASSED`FAILED`ERRORS set'(0;0;0);`RESULTS set ()}

/ Assert helpers
assertEquals:{[expected;actual;msg]
  $[expected~actual;
    [PASSED+::1;RESULTS,:enlist"PASS: ",msg];
    [FAILED+::1;RESULTS,:enlist"FAIL: ",msg,": expected ",(.Q.s1 expected)," but got ",(.Q.s1 actual)]
  ]
  }

assertTrue:{[condition;msg]
  $[condition;
    [PASSED+::1;RESULTS,:enlist"PASS: ",msg];
    [FAILED+::1;RESULTS,:enlist"FAIL: ",msg,": expected true but got false"]
  ]
  }

assertError:{[f;msg]
  passed:@[{x[];0b};f;{1b}];
  $[passed;
    [PASSED+::1;RESULTS,:enlist"PASS: ",msg];
    [FAILED+::1;RESULTS,:enlist"FAIL: ",msg,": expected error but none raised"]
  ]
  }

/ Run a single test with error handling
runTest:{[testFn;testName]
  result:@[{x[];`OK};testFn;{[e]"ERROR:",e}];
  $[`OK~result;
    [];
    [ERRORS+::1;RESULTS,:enlist"ERROR: ",string[testName],": ",result]
  ]
  }

/ Run all tests in current namespace
runAll:{[testFns;testNames]
  reset[];
  {[fn;nm]runTest[fn;nm]}'[testFns;testNames];
  printReport[];
  }

/ Print test report
printReport:{
  -1"";
  -1"Test Results";
  -1"============";
  -1"Passed: ",string PASSED;
  -1"Failed: ",string FAILED;
  -1"Errors: ",string ERRORS;
  -1"Total:  ",string PASSED+FAILED+ERRORS;
  -1"";
  if[0<count RESULTS;{-1 x}each RESULTS];
  $[0=FAILED+ERRORS;
    [-1"All tests passed!";1b];
    [-1"Some tests failed.";0b]
  ]
  }

\d .
