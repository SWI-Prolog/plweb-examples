<!-- unapproved -->
# Rules with single sided unification: `=>/2`

A rule `Head, Guard => Body` is selected only if the call is an
instance of `Head`: head unification never binds a variable of the
call.  If `Guard` succeeds, the rule commits as if there were a cut.
If no rule matches, the call raises an error instead of failing.
This suits predicates that compute something from their input, such
as this evaluator of arithmetic expressions over named values:

```
eval(N, _, Value), number(N) =>
    Value = N.
eval(Name, Env, Value), atom(Name) =>
    Value = Env.Name.
eval(X+Y, Env, Value) =>
    eval(X, Env, VX),
    eval(Y, Env, VY),
    Value is VX+VY.
eval(X*Y, Env, Value) =>
    eval(X, Env, VX),
    eval(Y, Env, VY),
    Value is VX*VY.
```

```
?- eval(x*(y+1), #{x:2, y:3}, Value).
Value = 8.
```

An unsupported operator or a missing input is an error.  With `:-`
clauses, the first would fail silently and the second would make
eval/3 generate expressions forever:

```
?- catch(eval(x-y, #{x:2, y:3}, _), error(E, _), true).
E = existence_error(matching_rule, eval(x-y, #{x:2, y:3}, _)).
?- catch(eval(_, #{x:2}, _), error(E, _), true).
E = existence_error(matching_rule, eval(_, #{x:2}, _)).
```

Unify output arguments in the body, after `=>`.  An output in the
head makes the rule match only calls in which that argument is
already bound to the same value as the input.  Below, the first rule
does not match `M`, so the second gives the wrong answer:

```wrong
max_wrong(X, Y, X), X >= Y => true.
max_wrong(_, Y, M) => M = Y.
```

```wrong
?- max_wrong(5, 2, M).
M = 2.
```

```
max_of(X, Y, M), X >= Y => M = X.
max_of(_, Y, M) => M = Y.
```

```
?- max_of(5, 2, M).
M = 5.
?- max_of(5, 2, 2).
false.
```

A predicate uses either `:-` or `=>` for all its clauses.  To fail
silently when no rule matches, add a last rule `eval(_, _, _) =>
fail.`  For generating text, see [`==>/2` DCG
rules](</examples/core/ssu-dcg>); to check that a predicate
succeeds exactly once, see [det/1](</examples/core/det1>).
