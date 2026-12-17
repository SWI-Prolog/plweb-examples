<!-- unapproved -->
# Taking terms apart and building them

Prolog has several predicates to inspect and create terms whose name
or arity is only known at runtime.  They overlap: pick the first row
that matches your task.

| Task                                       | Use                           |
|--------------------------------------------|-------------------------------|
| The name and arity of a term               | functor/3                     |
| One argument                               | arg/3                         |
| The position of an argument                | arg/3 with an unbound index   |
| The same argument of many terms            | `maplist(arg(N), Terms, Args)` |
| A term with fresh arguments                | functor/3                     |
| All arguments as a list, or the reverse    | compound_name_arguments/3     |
| Process name and arguments as one list     | `=../2`                       |
| Call a goal with extra arguments           | call/N                        |
| Change an argument in place                | setarg/3                      |
| Same name and arity as another term        | same_functor/2                |
| Map a predicate over the arguments         | mapargs/3                     |
| Map a predicate over all subterms          | mapsubterms/3                 |

The examples below use this program:

```
:- use_module(library(apply)).
:- use_module(library(terms)).
:- use_module(library(yall)).
```

## Atoms, numbers and compounds without arguments

The predicates differ in what they accept besides normal compound
terms.  functor/3 and `=../2` treat an atom or a number as a term
without arguments.  compound_name_arity/3 and
compound_name_arguments/3 only accept compound terms, including
SWI-Prolog's compounds without arguments such as `point()`:

| Term       | functor/3    | compound_name_arity/3 | `=../2`        |
|------------|--------------|-----------------------|----------------|
| `f(a)`     | `f`, 1       | `f`, 1                | `[f, a]`       |
| `foo`      | `foo`, 0     | type error            | `[foo]`        |
| `42`       | `42`, 0      | type error            | `[42]`         |
| `point()`  | domain error | `point`, 0            | domain error   |

Use functor/3 and `=../2` for terms that may be atomic.  Use the
`compound_name_` predicates in code that must handle any compound,
for example generic term traversal.  functor/4 covers all cases: its
fourth argument tells an atom from a compound without arguments:

```
?- functor(T1, point, 0, atom),
   functor(T2, point, 0, compound).
T1 = point,
T2 = point().
```

## Calling goals: no need for =..

Building a goal with `=../2` before calling it is slower and harder
to read than call/N, which adds the arguments for you:

```wrong
?- G0 = format("~w~n"),
   G0 =.. L0, append(L0, [[hello]], L), G =.. L,
   call(G).
hello
G0 = format("~w~n"),
L0 = [format, "~w~n"],
L = [format, "~w~n", [hello]],
G = format("~w~n", [hello]).
```

```
?- G0 = format("~w~n"), call(G0, [hello]).
hello
G0 = format("~w~n").
```

Likewise, to get only the name of a term, use functor/3: `=../2`
creates a list of all arguments that is then thrown away.

## Same name and arity, and mapping over arguments

library(terms) provides shorthands for common combinations:

```
?- same_functor(point(1, 2), P).
P = point(_, _).
?- mapargs(succ, point(1, 2), P).
P = point(2, 3).
?- mapsubterms([X, Y]>>(atom(X), upcase_atom(X, Y)),
               line(a, f(b)), T).
T = line('A', f('B')).
```
