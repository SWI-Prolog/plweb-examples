<!-- unapproved -->
# Allowed combinations as a table with tuples_in/2

A shop offers three laptop models, each with a few memory sizes at a
fixed price.  The offers form a table of `[Model, MemoryGB, Price]`
rows.  tuples_in/2 states that a combination must be one of the rows,
while each column can still take part in other constraints.

```prolog
:- use_module(library(clpfd)).

offers([ [1,  8,  650], [1, 16,  720],
         [2, 16,  890], [2, 32,  990],
         [3, 32, 1290], [3, 64, 1490] ]).

laptop(Model, Memory, Price) :-
    offers(Rows),
    tuples_in([[Model, Memory, Price]], Rows).
```

Constraints on one column narrow the others without labeling.  The
residual tuples_in/2 goal shows the rows that are left:

```prolog
?- laptop(Model, Memory, Price), Memory #>= 16, Price #< 1000.
Model in 1..2,
tuples_in([[Model, Memory, Price]], [[1, 16, 720], [2, 16, 890], [2, 32, 990]]),
Memory in 16\/32,
Price in 720\/890\/990.
```

Order two different models for at most 1700 in total, with as much
memory as possible:

```prolog
?- laptop(M1, Mem1, P1), laptop(M2, Mem2, P2),
   M1 #< M2, P1 + P2 #=< 1700,
   once(labeling([max(Mem1+Mem2)], [M1, Mem1, M2, Mem2])).
M1 = 1,
Mem1 = 8,
P1 = 650,
M2 = 2,
Mem2 = 32,
P2 = 990.
```

The prices need no labeling: once the model and memory are known,
only one row is left.  Model 1 with 16 GB and model 2 with 32 GB
would give more memory, but cost 720 + 990 = 1710.
