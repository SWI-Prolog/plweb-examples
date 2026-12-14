<!-- unapproved -->
<!-- review: explicitly import library(yall), as not doing so leads to very slow code.  We must also explicitly import library(apply) as otherwise we still get slow code -->
# Using partition/4 with a lambda expression

Using library(yall), the test can be written in place.  Variables that
are bound when partition/4 is called, such as `Min` below, can be used
inside the lambda body.

```
pass_fail(Min, Scores, Passed, Failed) :-
    partition([_Name-Score]>>(Score >= Min),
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
