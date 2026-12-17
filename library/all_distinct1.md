<!-- unapproved -->
# all_distinct/1 versus all_different/1

Both constraints state that a list of variables takes pairwise
different values.  They differ in how much they deduce before
labeling.  Assign each speaker a different time slot:

```
:- use_module(library(clpfd)).
:- use_module(library(pairs)).

% free(Speaker, Slots): the time slots a speaker can make
free(ann,  1..2).
free(bob,  1..2).
free(carl, 1..3).
free(dora, 1\/4).

schedule(AllDiff, Schedule) :-
    findall(S-Dom, free(S, Dom), Free),
    pairs_keys_values(Free, Speakers, Doms),
    maplist(in, Slots, Doms),
    call(AllDiff, Slots),
    pairs_keys_values(Schedule, Speakers, Slots).
```

Ann and Bob share slots 1 and 2, so Carl must take slot 3 and Dora
slot 4.  all_distinct/1 finds this; all_different/1 deduces nothing:

```
?- schedule(all_distinct, S).
S = [ann-_A, bob-_B, carl-3, dora-4],
_A in 1..2,
all_distinct([_A, _B, 3, 4]),
_B in 1..2.

?- schedule(all_different, S).
S = [ann-_A, bob-_B, carl-_C, dora-_D],
_A in 1..2,
all_different([_A, _B, _C, _D]),
_B in 1..2,
_C in 1..3,
_D in 1\/4.
```

all_different/1 only acts when a variable gets a value, removing
that value from the others:

```
?- schedule(all_different, S), S = [ann-1|_].
S = [ann-1, bob-2, carl-3, dora-4].
```

The same holds for failure.  Three speakers cannot fit in two slots,
which all_distinct/1 detects without labeling:

```
?- [A,B,C] ins 1..2, all_distinct([A,B,C]).
false.
```

```wrong
?- [A,B,C] ins 1..2, all_different([A,B,C]).
A in 1..2,
all_different([A, B, C]),
B in 1..2,
C in 1..2.
```

all_different/1 reports the conflict only during labeling.  In a
large search that can be very late, so prefer all_distinct/1.
