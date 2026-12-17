<!-- unapproved -->
# Proving circuits equivalent with taut/2

taut/2 decides whether a formula is always true (`T = 1`), never
true (`T = 0`) or neither (it fails).  To prove that two formulas are
equivalent, check that `F1 =:= F2` is always true.  Below, a half
adder written with XOR and AND is compared with the same circuit
built from NAND gates only.

```prolog
:- use_module(library(clpb)).

half_adder(A, B, A#B, A*B).

nand(X, Y, ~(X*Y)).

nand_half_adder(A, B, Sum, Carry) :-
    nand(A, B, N),
    nand(A, N, N1),
    nand(B, N, N2),
    nand(N1, N2, Sum),
    nand(N, N, Carry).

same_adders(T) :-
    half_adder(A, B, S1, C1),
    nand_half_adder(A, B, S2, C2),
    taut((S1 =:= S2) * (C1 =:= C2), T).
```

```prolog
?- same_adders(T).
T = 1.
```

taut/2 also takes the posted constraints into account, so it tells
whether a rule follows from the rules posted with sat/1.  If a GPU
needs the big battery and the big battery does not fit a thin case,
a thin laptop cannot have a GPU.  That a laptop with a normal case
must have a GPU does not follow, nor does its negation, so the last
query fails.

```prolog
?- sat(Gpu =< Battery), sat(~(Battery * Thin)),
   taut(~(Gpu * Thin), T).
T = 1,
sat(1#Battery*Thin),
sat(Gpu=:=Gpu*Battery).

?- sat(Gpu =< Battery), sat(~(Battery * Thin)),
   taut(~Thin =< Gpu, T).
false.
```

Atoms are universally quantified: a formula over atoms only is
satisfiable only if it holds for all values.  taut/2 therefore says
`T = 0` for a formula that is merely not always true.  Use variables
to get the three answers described above.

```wrong
?- taut(a =< b, T).
T = 0.
```

```prolog
?- taut(A =< B, T).
false.
```
