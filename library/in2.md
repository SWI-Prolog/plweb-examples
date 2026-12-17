<!-- unapproved -->
# Domains with gaps and unbounded domains

A shop is open from 9 to 12 and from 14 to 18.  The hours at which an
appointment can start form a domain with a gap, written with `\/`:

```
:- use_module(library(clpfd)).

start_hour(H) :-
    H in 9..11 \/ 14..17.
```

Further constraints remove values from the domain.  The answer
shows what is left:

```
?- start_hour(H), H #> 10.
H in 11\/14..17.

?- start_hour(H), H #\= 15.
H in 9..11\/14\/16..17.
```

ins/2 gives all variables of a list the same domain.  Here three
appointments follow each other in the afternoon:

```
?- [A, B, C] ins 9..11 \/ 14..17,
   A #> 12, A #< B, B #< C,
   label([A, B, C]).
A = 14,
B = 15,
C = 16 ;
A = 14,
B = 15,
C = 17 ;
A = 14,
B = 16,
C = 17 ;
A = 15,
B = 16,
C = 17.
```

The bounds `inf` and `sup` give an unbounded domain.  `X in
inf..sup` adds no restriction, but makes `X` a CLP(FD) variable,
so it can only become an integer:

```
?- X in inf..sup, X #> 0.
X in 1..sup.

?- X in inf..sup, X = a.
ERROR: Type error: `integer' expected, found `a' (an atom)
```
