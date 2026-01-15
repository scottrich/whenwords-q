# CLAUDE.md - Essential q/kdb+ Agent Guidance

> Full reference: Q_STYLE_GUIDE.md

## Core Ethos
- **Right-to-left evaluation** (like APL)
- **Array-first thinking** - vectorize, avoid loops
- **Concise but clear** - one good line beats five verbose lines
- **Minimal abstraction** - solve the problem at hand

## CRITICAL: Arithmetic Parenthesization

```q
/ WRONG: Right-to-left gives 2*(3600+(30*60)) = 10800
p[0]*3600+p[1]*60

/ CORRECT: Explicit parentheses
(p[0]*3600)+p[1]*60  / 9000

/ ALWAYS parenthesize when mixing * and +
```

## Date Arithmetic (Common Bug Source)

```q
/ q uses 0=Saturday (not Sunday!)
d mod 7                              / 0=Sat,1=Sun,2=Mon...

/ Convert Unix timestamp to date
d:`date$1970.01.01+ts%86400

/ Extract components (NOT d.year!)
`year$d; `mm$d; `dd$d                / Cast syntax

/ Convert 0=Sat to 0=Sun
mod[d+6;7]
```

## Optional Dict Parameters

```q
/ ALWAYS type-check before access
val:$[99h=type opts;$[`key in key opts;opts`key;default];default];
```

## Essential Operators

```q
%     / division          ,  / join           $  / conditional/cast
@     / apply/index       ?  / find           #  / take
_     / drop              !  / key/enum       &  / min/where
|     / max/or            '  / each/error     sv / join strings
vs    / split strings
```

## File Operations

**NEVER use bash for files:**
- ❌ cat/head/tail/sed/awk/echo/grep/find → ✅ Use Read/Edit/Write/Grep/Glob tools
- ✅ Use bash ONLY for: git, `q script.q`, system commands

## Testing
```q
q tests.q -q  / Run tests
```

## Common Gotchas
1. **Missing parentheses** - Right-to-left surprises
2. **d.field syntax** - Use `` `year$d`` not d.year
3. **Dict access** - Type-check before accessing keys
4. **0=Saturday not Sunday** - Convert with mod[d+6;7]

## Quick Syntax

```q
/ Conditional
$[cond;true;false]

/ Type casting
`int$3.5; `date$2024.01.15; "F"$"3.14"

/ String ops
trim" x "; lower"X"; ":"vs"2:30"; ","sv("a";"b")

/ List ops
where 0<v; v[where 0<v]; (max&count x)#x
```

## Namespace

```q
\d .ns    / Enter namespace
func:...  / Define
\d .      / Exit to root
.ns.func[args]  / Call
```

## Environment
- q binary: `/Users/scotrich/.kx/bin/q` | Quiet: `q script.q -q` | Project: `q/` subdir
