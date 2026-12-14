<!-- unapproved -->
# Using partition/4 with a lambda expression

Using library(yall), the test can be written in place.  Import
library(apply) and library(yall) explicitly.  The compiler then
translates the lambda into a helper predicate.  Variables of the
clause that are used inside the lambda body, such as `Min` below,
must be declared using `{Free}/Lambda`: only these and the parameters
are passed to the helper predicate.

```
:- use_module(library(apply)).
:- use_module(library(yall)).

pass_fail(Min, Scores, Passed, Failed) :-
    partition({Min}/[_Name-Score]>>(Score >= Min),
              Scores, Passed, Failed).
```

```
?- pass_fail(60, [ann-72, bob-45, cyd-60, dan-59],
             Passed, Failed).
Passed = [ann-72, cyd-60],
Failed = [bob-45, dan-59].
```

Without the imports, partition/4 and `>>` are autoloaded and the
lambda is copied and interpreted on every call.  That is several times
slower, and the semantics differ: the copy shares the variables of the
clause that are bound at the moment of the call.  Without `{Min}`,
pass_fail/4 then happens to work, but stops working once the lambda is
compiled.  With `{Min}`, both give the same result.

Any unary test can be used, e.g., splitting a list into ground and
non-ground terms:

```
?- partition(ground, [f(a), g(X), b, h(_)], Ground, NonGround).
Ground = [f(a), b],
NonGround = [g(X), h(_)].
```
