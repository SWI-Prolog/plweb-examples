<!-- unapproved -->
<!-- review: in addition to being slower, the semantics differ for variables shared with the body -->
# Using partition/4 with a lambda expression

Using library(yall), the test can be written in place.  Variables
from the clause that are used inside the lambda body, such as `Min`
below, must be declared using `{Free}/Lambda`.

Import library(apply) and library(yall) explicitly.  The compiler then
translates the lambda into a helper predicate.  If the predicates are
autoloaded, the lambda is copied and interpreted on each call, which is
several times slower.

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

Any unary test can be used, e.g., splitting a list into ground and
non-ground terms:

```
?- partition(ground, [f(a), g(X), b, h(_)], Ground, NonGround).
Ground = [f(a), b],
NonGround = [g(X), h(_)].
```
