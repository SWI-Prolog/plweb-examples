# Cheapest order to multiply a chain of matrices

Multiplying a 5×3 matrix by a 3×6 matrix takes 5×3×6 = 90 scalar
multiplications.  For a chain of matrices the result does not depend
on where you put the brackets, but the cost does.  The five matrices
below can be multiplied in 14 orders, costing between 300 and 748
multiplications.

`chain_cost(I, J, Cost-Product)` splits the chain of matrices I..J
at every K, combines the cheapest products of both halves and keeps
the cheapest result: the `min` mode keeps one answer per pair `I`,
`J`.  The answer is a pair, so `min` compares the cost first.  Matrix
I has `dim(I-1)` rows and `dim(I)` columns.

```
:- table chain_cost(_,_,min).

chain_cost(I, I, 0-m(I)).
chain_cost(I, J, Cost-(Left*Right)) :-
    I < J,
    J0 is J-1,
    between(I, J0, K),
    chain_cost(I, K, Best1),
    Best1 = Cost1-Left,
    K1 is K+1,
    chain_cost(K1, J, Best2),
    Best2 = Cost2-Right,
    I0 is I-1,
    dim(I0, Rows),
    dim(K, Mid),
    dim(J, Cols),
    Cost is Cost1+Cost2+Rows*Mid*Cols.

dim(0, 5).
dim(1, 3).
dim(2, 6).
dim(3, 9).
dim(4, 7).
dim(5, 2).
```

```
?- chain_cost(1, 5, Best).
Best = 300-m(1)*(m(2)*(m(3)*(m(4)*m(5)))).

?- chain_cost(1, 4, Best).
Best = 456-m(1)*(m(2)*m(3)*m(4)).
```

A moded argument must be unbound when the predicate is called, so
the recursive calls pass a fresh variable and unify it afterwards.
Without the table, the program enumerates every bracketing, a number
that grows exponentially with the length of the chain.

Adapted from David S. Warren, _Programming in Tabled Prolog_.
