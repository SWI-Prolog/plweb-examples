# Addition as a simple relation using plus/3

```
?- plus(1,2,X).
X = 3.
?- plus(1,X,3).
X = 2.
?- plus(X,2,3).
X = 1.
```

@see library(clpfd) to create a constraint if more than one argument is unknown
