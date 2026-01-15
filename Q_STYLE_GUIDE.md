# CLAUDE.md - q/kdb+ Project Principles

## Overview
This project uses q/kdb+, a high-performance columnar database and time-series system with an array-oriented programming language. Code prioritizes performance, memory efficiency, and vectorized operations.

## The q Programming Ethos

q inherits from APL's array-oriented tradition and values **directness, transparency, and economy of expression**. Good q code is:

### Concise Without Being Cryptic
- Embrace terseness as a feature, not a bug
- Use q's symbolic operators naturally: `%` for division, `&` for min/where, `|` for max/or
- Balance conciseness with clarity - aim for dense but readable code
- A one-liner that's transparent beats five lines of verbose code

```q
/ GOOD: Direct, uses q idioms naturally
vwap:{sum[x*y]%sum y}

/ AVOID: Unnecessarily verbose
calculateVolumeWeightedAveragePrice:{[priceVector;volumeVector]
  weightedSum:sum priceVector*volumeVector;
  totalVolume:sum volumeVector;
  result:weightedSum%totalVolume;
  :result
  }
```

### Array-First Thinking
- Think in whole arrays, not element-by-element
- Let q's implicit vectorization do the work
- Avoid loops - if you're using `each`, question whether you need it
- Trust that operations on vectors are the natural way

```q
/ GOOD: Array thinking
select avgprice:avg price, vol:sum size by sym from trades

/ AVOID: Loop thinking
{[s] (avg;sum)@\:(price;size)from trades where sym=s}each distinct exec sym from trades
```

### Minimal Abstraction
- Solve the problem at hand, not hypothetical future problems
- Prefer inline code over premature functions
- Create abstractions only when patterns genuinely repeat (3+ times)
- Don't build frameworks - write direct solutions

```q
/ GOOD: Direct solution
trades:update vwap:size wavg price by sym from trades

/ AVOID: Over-abstraction
applyGroupedAggregation:{[tbl;grpCols;aggCol;wtCol;aggFunc]
  / ...elaborate function framework...
  }
trades:applyGroupedAggregation[trades;enlist`sym;`price;`size;wavg]
```

### Performance as Default
- Performance isn't optimization, it's the baseline
- Choose the fast way by default: attributes, right types, vectorization
- Profile when in doubt (`\ts`), but trust q's primitives
- Slow code is usually doing unnecessary work

### Transparency Over Cleverness
- Code should reveal intent immediately
- Prefer built-in operators over custom functions for common operations
- Comment the why, not the what (the what should be clear)
- Complex logic deserves comments, simple array operations don't

```q
/ GOOD: Intent is clear
notional:price*size

/ AVOID: Obscuring simple operations
calculateNotional:{[p;s]p*s}
notional:calculateNotional[price;size]
```

### Read Right-to-Left
- Embrace q's evaluation order as natural
- Chain operations right-to-left: data flows through transformations
- Use parentheses sparingly - only when needed for precedence

```q
/ GOOD: Natural right-to-left flow
avg deltas asc exec time by date from trades

/ AVOID: Fighting the evaluation order with excessive grouping
avg(deltas(asc(exec time by date from trades)))
```

## Language Characteristics

### q Language Fundamentals
- **Right-to-left evaluation**: Expressions evaluate from right to left (e.g., `2+3*4` = `2+(3*4)` = 14)
- **Array-oriented**: Operations apply to entire lists/arrays by default
- **Implicit iteration**: Most functions automatically vectorize over lists
- **Terse syntax**: q favors concise expression over verbosity
- **Type system**: Strongly typed with atoms, lists, dictionaries, and tables

### Core Data Types
```q
/ Atoms: single values with type indicators
1i           / int (4-byte)
1.5          / float (8-byte)
1.5e         / real (4-byte)
1j           / long (8-byte) - default integer type
`symbol      / symbol (interned string)
"string"     / character list
2024.01.15   / date
12:30:00.000 / time

/ Lists: homogeneous collections
1 2 3j               / long list
`abc`def`ghi         / symbol list
(1;2.5;`a)           / generic list (mixed types)

/ Dictionaries and tables
`a`b`c!1 2 3         / dictionary
([]a:1 2 3;b:4 5 6)  / table
```

## Code Style and Conventions

### Naming Conventions
- **Functions**: lowercase, prefer short names `vwap`, `load`, `calc` over `calculate_volume_weighted_average_price`
- **Functions with multiple words**: use underscores sparingly `load_data`, `parse_msg`
- **Global variables**: UPPERCASE `TRADES`, `QUOTES`, `CONFIG`
- **Local variables**: short and descriptive `x`, `y`, `p` (price), `q` (qty), `s` (sym)
- **Namespaces**: dot notation `.util.log`, `.data.load`

### Function Definitions
```q
/ Simple functions: use implicit args (x,y,z)
vwap:{sum[x*y]%sum y}
dbl:{2*x}

/ Complex functions: use explicit args with minimal docs
calc_returns:{[prices;periods]
  / Calculate returns over multiple periods
  / prices: float list; periods: int list
  {[p;n] 1^(p%prev[n;p])-1}'[prices;periods]
  }

/ Avoid verbose documentation for obvious code
/ GOOD:
deltas prices

/ AVOID: Adding unnecessary comments
deltas prices  / calculates the differences between consecutive elements
```

### When to Name vs Inline

```q
/ Named when: used multiple times, non-obvious logic
returns:{1^(x%prev x)-1}
update ret:returns price by sym from trades

/ Inline when: used once, self-evident
update ret:1^(price%prev price)-1 by sym from trades

/ Create function after 3rd use, not before
```

### Comments and Documentation
- Comment the **why** and the **invariant**, not the obvious what
- Document units, constraints, assumptions
- No need to comment standard q idioms

```q
/ GOOD: Comments add value
update wp:size wavg price by sym,5 xbar time.minute from trades  / 5-min VWAP

/ GOOD: Explain non-obvious constraint
if[not`s~attr prices`sym;'`prices_must_be_sorted_by_sym]

/ AVOID: Stating the obvious
x+y  / add x and y
```

### Whitespace and Layout
- Use spaces around binary operators when it aids clarity: `x + y`, `a,b,c`
- No space after unary operators: `neg x`, `not b`
- No space before `[]` or `()` in function calls: `sum[x]`, `f[x;y]`
- Line breaks: after `;` in multi-statement expressions
- Indent: 2 spaces (not tabs)

```q
/ GOOD: Clean layout
f:{[x;y;z]
  a:x+y;
  b:a*z;
  b%sum b
  }

/ GOOD: Single-line for simple functions
f:{[x;y]x+y}
```

## Performance Principles

### Vectorization is Critical
```q
/ GOOD: Vectorized operation (fast)
sum prices * sizes

/ BAD: Explicit loops (slow)
sum each prices *' sizes
{x+y}/[0;prices*sizes]
```

### Memory Efficiency
- **Attributes**: Use sorted `s#`, unique `u#`, parted `p#`, grouped `g#` attributes
- **Types**: Use smallest appropriate type (int vs long, real vs float)
- **Symbols**: Prefer symbols over strings for repeated values (automatically interned)
- **Projection**: Use function projection to avoid recreating closures

```q
/ Apply sorted attribute for binary search performance
trades:update `s#time from trades

/ Use appropriate numeric types
qty:100i      / int sufficient for quantities < 2B
price:99.5e   / real sufficient for prices with 6-7 digit precision
```

### Query Optimization
```q
/ GOOD: Functional select/exec with where clauses
select from trades where sym=`AAPL, size>100

/ GOOD: Use exec for single column (returns list, not table)
exec price from trades where sym=`AAPL

/ BAD: Filtering after loading full dataset
trades where trades[`sym]=`AAPL

/ GOOD: Use qsql with proper indexing
select vwap:size wavg price by sym from trades

/ Understand select vs exec vs update
/ select: returns table
/ exec: returns lists/dicts/atoms
/ update: modifies table in place or returns modified copy
```

## Common Patterns

### Error Handling
```q
/ Use protected evaluation with error trapping
.[func;args;{[err] -2"Error: ",err; default_value}]

/ Trap with @[func;args;error_handler]
result:@[{x+y};(1;2);{[e] -2"Error: ",e; 0N}]
```

### Conditional Logic
```q
/ Use $ for conditionals
result:$[condition;true_value;false_value]

/ Vector conditional with ?
result:?[condition_vector;true_values;false_values]
```

### Iteration (When Necessary)
```q
/ Prefer over (/) for accumulation
sum_result:0+/numbers         / reduce with over

/ Use each (') when vectorization impossible
results:func each list

/ scan (\) for intermediate results
running_sum:0+\1 2 3 4        / returns 1 3 6 10
```

### Table Joins
```q
/ left join (lj)
trades lj `sym xkey quotes

/ as-of join (aj) for point-in-time lookups
aj[`sym`time;trades;quotes]

/ inner join (ij)
trades ij quotes

/ union join (uj) for combining tables
trades uj more_trades
```

## File Operations

### Loading and Saving
```q
/ Binary format (fastest)
`:data/trades/ set trades         / save
trades:get `:data/trades/         / load

/ CSV
trades:("SFDII";enlist csv)0: `:data/trades.csv   / load with types
`:data/out.csv 0: csv 0: trades   / save

/ Splayed tables (columnar on disk)
`:data/trades/ set .Q.en[`:.;trades]   / enumerate and save
trades:get `:data/trades/              / load

/ Partitioned databases
.Q.dpft[`:db;2024.01.15;`sym;`trades]  / save partitioned
```

## Development Environment

### q/kdb+ Installation

Before starting development, ensure q/kdb+ is installed and accessible:

```bash
# Verify q is installed
which q

# Test q works
q -c 2 2  # Should print 4 and exit
```

If q is not installed, install KDB-X (latest release):
1. Get free license from [KX Developer Center](https://developer.kx.com/products/kdb-x/install)
2. Run: `curl -sLO https://portal.dl.kx.com/assets/raw/kdb-x/install_kdb/~latest~/install_kdb.sh && bash install_kdb.sh --b64lic <Your-License-Key>`

### Working Directory

Projects should be developed with q in the PATH. Test by running `q` from your project directory.

## Testing Approaches

### Testing Framework: qUnit

qUnit is the recommended testing framework for q projects. It follows xUnit/jUnit patterns and provides assertion-based testing.

**Key features:**
- Assertion functions: `assertEquals`, `assertTrue`, `assertError`
- Test execution with error handling
- Setup/teardown lifecycle support
- Simple test result reporting

**Basic usage:**
```q
/ Load qUnit
\l qunit.q

/ Write tests
test_add:{
  .qu.assertEquals[5;2+3;"addition works"];
  }

test_error:{
  .qu.assertError[{`symbol+1};"type error caught"];
  }

/ Run tests
.qu.runAll[value each `.test_add`.test_error;`test_add`test_error]
```

**Test organization:**
- Name test functions with `test_` prefix for clarity
- Group related tests in namespaces
- Use assertions to verify behavior
- Handle expected errors with `assertError`

### Manual Testing Patterns

For quick validation without a framework:

```q
/ Simple assertion
assert:{[condition;msg] if[not condition;'msg]}
assert_close:{[actual;expected;tol] assert[abs[actual-expected]<tol;"Values not close"]}

/ Test function
test_calc_vwap:{
  prices:10 20 30f;
  sizes:1 2 3j;
  expected:23.33333;
  actual:calc_vwap[prices;sizes];
  assert_close[actual;expected;0.0001];
  }
```

### Integration Testing
- Test with realistic data volumes
- Profile with `\ts` to measure time and space
- Use `\t:N expr` to benchmark N iterations

```q
/ Benchmark example
\t:1000 sum 1000000?100f   / time 1000 iterations

/ Measure single execution time and space
\ts calc_vwap[1000000?100f;1000000?1000j]
```

## Common Pitfalls

### Type Confusion
```q
/ Be explicit about types
1 + 2        / long (2j)
1.0 + 2      / float (3f)
1 + 2.0      / float (3f)

/ Watch for null handling
0N = 0N      / 0b (nulls don't equal themselves)
null 0N      / 1b (use null function)
```

### Operator Precedence
```q
/ Remember right-to-left evaluation
2*3+4        / 2*(3+4) = 14, not (2*3)+4 = 10

/ Use parentheses for clarity
(2*3)+4      / 10
```

### Accidental Evaluation
```q
/ Function vs evaluation
f:sum          / f is the sum function
f:sum[1 2 3]   / f is 6 (evaluated)

/ Use identity or project to preserve functions
f:sum@         / f is sum function (identity)
```

### List vs Atom Operations
```q
/ Watch for enlisted results
,1             / enlisted: (,1)
enlist 1       / enlisted: (,1)
1              / atom: 1

/ This matters for table operations
([]a:,1)       / one-row table
([]a:1)        / error (atom, not list)
```

### String Building Performance
```q
/ AVOID: Character-by-character concatenation in loops (O(n²))
result:"";
while[i<count s;
  result,:enlist s i;  / Creates new string each iteration
  i+:1
];

/ BETTER: Build list then join (O(n))
chars:{x}each s;      / Or other collection approach
result:"" sv chars;

/ For small inputs (<100 chars), the difference is negligible
/ For parsing typical user input, imperative approach is acceptable if logic is complex
```

### Right-to-Left Arithmetic Gotchas
```q
/ CRITICAL: Parenthesize arithmetic carefully
p:2 30  / hours, minutes for "2:30"

/ WRONG: This evaluates as 2 * (3600 + (30 * 60))
p[0]*3600+p[1]*60    / 10800 (3 hours!)

/ CORRECT: Explicit parentheses
(p[0]*3600)+p[1]*60  / 9000 (2.5 hours)

/ The right-to-left evaluation applies to ALL operators
/ Always parenthesize when mixing * and + with multiple terms
```

### Optional Dictionary Parameters
```q
/ Type-safe checking for optional dict parameters
myFunc:{[x;opts]
  / CORRECT: Check if opts is a dict (99h) before accessing
  compact:$[99h=type opts;
    $[`compact in key opts;opts`compact;0b];
    0b
  ];

  / AVOID: Direct access without type check
  / compact:opts`compact  / Fails if opts is ()!() or not a dict

  / Pattern: (type check) ? (key check) ? (value) : (default) : (default)
  }
```

### Date Arithmetic in q
```q
/ q's date mod 7 uses 0=Saturday, but you might need 0=Sunday
d:2024.01.01  / Monday
d mod 7       / 2 (Mon in q's 0=Sat system)

/ Convert 0=Sat to 0=Sun
dow:{mod[(`date$1970.01.01+x%86400)+6;7]}  / x is Unix seconds

/ Date components from q dates
d:`date$2024.01.15
`year$d       / 2024i
`mm$d         / 1i (month)
`dd$d         / 15i (day)

/ NOT: d.year, d.month, d.day (these don't exist)
```

## Project Structure

```
project/
├── q/                  # q source files
│   ├── init.q         # initialization script
│   ├── config.q       # configuration
│   ├── util.q         # utility functions
│   ├── data/          # data loading and processing
│   ├── analytics/     # analytical functions
│   └── tests/         # test scripts
├── data/              # data files
│   ├── raw/          # raw input data
│   ├── processed/    # processed data
│   └── db/           # kdb+ databases
├── logs/              # log files
└── README.md
```

## Debugging and Introspection

```q
/ Type and structure inspection
type x           / type number (-6 = int, 7 = long, 9 = float, etc.)
meta table       / table metadata (columns, types, attributes)

/ Function inspection
value func       / show function definition

/ Simple print debugging
-1"Debug value: ",string value;

/ Check attributes
attr each cols table
```

## q Style Patterns and Anti-Patterns

### Use Built-ins Over Custom Code
```q
/ GOOD: Use built-in deltas
deltas prices

/ AVOID: Reimplementing built-ins
{x-prev x}prices

/ GOOD: Use wavg for weighted average
size wavg price

/ AVOID: Manual calculation when built-in exists
sum[size*price]%sum size
```

### Prefer qSQL Over Functional Forms (Usually)
```q
/ GOOD: Readable qSQL for straightforward queries
select vwap:size wavg price by sym,5 xbar time.minute from trades

/ Use functional form when: building dynamic queries, metaprogramming
qry:?[`trades;enlist(=;`sym;enlist`AAPL);0b;`price`size!`price`size]
```

### Avoid Unnecessary Assignments
```q
/ GOOD: Direct composition
avg each (price;size)

/ AVOID: Intermediate variables for simple operations
p:price;
s:size;
avgPrice:avg p;
avgSize:avg s;
result:(avgPrice;avgSize)
```

### Embrace Null Handling with ^
```q
/ GOOD: Fill nulls naturally
0^prices                    / null prices become 0
prev[prices]^prices         / null prices become previous price
1^price%prev price          / handle division by null/zero

/ AVOID: Explicit null checking
{$[null x;0;x]}each prices
```

### Use where Naturally
```q
/ GOOD: where returns indices
i:where price>100
largeOrders:trades i

/ GOOD: Boolean operations with where
i:where (price>100)&size>1000

/ AVOID: Filtering then extracting
exec i from trades where price>100, size>1000
```

### Table Updates: In-place vs Functional
```q
/ For single updates: use update
trades:update vwap:size wavg price by sym from trades

/ For multiple related updates: combine
trades:update spread:ask-bid, mid:(ask+bid)%2 from trades

/ For complex transformations: consider functional form
![`trades;();0b;`col1`col2!expression]
```

### Keep Dictionary and Table Operations Simple
```q
/ GOOD: Direct dictionary access
config`host

/ GOOD: Use keyed tables naturally
quotes:([sym:`ABC`DEF]bid:10 20;ask:10.1 20.1)
quotes`ABC  / returns (bid:10;ask:10.1)

/ AVOID: Overly complex dictionary structures when tables suffice
```

### Avoid Over-using each
```q
/ GOOD: Vectorized by default
prices*sizes

/ each only when truly needed: different length lists, non-uniform operations
{sum x*y}each flip(prices;sizes)  / if prices/sizes are nested differently

/ AVOID: each when vectorization works
{x*y}'[prices;sizes]  / unnecessary each
```

### Use Adverbs Idiomatically
```q
/ Over (/) for reduction
sum prices ←→ 0+/prices

/ Scan (\) for running operations
sums prices ←→ 0+\prices

/ Each-both (') for element-wise on lists
1 2 3,'4 5 6  / (1 4;2 5;3 6)

/ Each-prior for deltas-like operations
{x-y}':prices  / deltas

/ Each-left and each-right (/:, \:) for outer products
1 2 3+/:4 5 6  / add each-right
```

## Common q Idioms

```q
/ Check if list is sorted
{x~asc x}

/ Remove duplicates preserving order
{x where not prev null x?x}

/ Binning/bucketing
5 xbar time.minute        / 5-minute buckets
10 xbar prices           / bucket prices by 10s

/ Moving windows
mavg[10;prices]          / 10-period moving average
msum[5;sizes]            / 5-period moving sum

/ Group by with multiple operations
select count i, avg price, sum size by sym,date from trades

/ Conditional aggregation
select sum size where price>100 by sym from trades

/ As-of joins for point-in-time
aj[`sym`time;trades;quotes]

/ First/last by group
select first price, last price by sym from trades
```

## Anti-Patterns to Avoid

```q
/ AVOID: Explicit return statements (rarely needed)
f:{[x] :x+1}           / unnecessary :
f:{[x] x+1}            / implicit return

/ AVOID: Semicolons without purpose
x:1;y:2;z:x+y;z        / last ; is unnecessary

/ AVOID: Over-parenthesizing
((x+y)*z)              / excessive
(x+y)*z                / sufficient

/ AVOID: Creating temporary tables
t1:select from trades where sym=`AAPL;
t2:select from t1 where price>100;
/ BETTER: Single query
select from trades where sym=`AAPL, price>100

/ AVOID: String manipulation when symbols work
"symbol" vs `symbol    / use symbols for identifiers

/ AVOID: Generic lists when typed lists suffice
(1;2;3) vs 1 2 3       / prefer typed list 1 2 3

/ AVOID: Recomputing stable values in loops
{[i] expensive_calc[] + i} each til 1000
/ BETTER:
base:expensive_calc[];
{[i] base + i} each til 1000
```

## Performance Checklist

- [ ] Use vectorized operations over loops
- [ ] Apply appropriate attributes (s#, u#, p#, g#)
- [ ] Use smallest sufficient data types
- [ ] Prefer symbols over strings for categorical data
- [ ] Use functional qsql for queries
- [ ] Profile with `\ts` before optimizing
- [ ] Consider splayed/partitioned tables for large datasets
- [ ] Avoid unnecessary type conversions
- [ ] Use exec instead of select for single columns
- [ ] Pre-allocate or use accumulator patterns for building lists

## Key Principles Summary

When writing q code:
1. **Be direct** - solve the problem at hand, not future hypotheticals
2. **Be concise** - embrace terse expression when transparent
3. **Think arrays** - vectorize by default, avoid loops
4. **Trust built-ins** - use q's primitives, they're fast and correct
5. **Minimize abstraction** - inline over functions, functions over frameworks
6. **Performance is default** - use attributes, right types, and vectorization from the start

## Resources

- **Official Documentation**: [code.kx.com](https://code.kx.com)
- **Style Guide**: [qbists/style](https://github.com/qbists/style) - detailed q style conventions
- **Reference Card**: q reference card - quick syntax lookup
- **Q for Mortals**: Comprehensive tutorial book
- **Performance**: White papers on kdb+ architecture and optimization
