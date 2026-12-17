<!-- unapproved -->
# Rules for a shift roster

A roster assigns each day a shift: 0 (off), 1 (day) or 2 (night).
Two rules hold: nobody works more than two nights in a row, and a
night is never followed by a day shift.  Such rules on sequences are
easy to state as an automaton.  The states remember the recent
nights; a shift without an arc from the current state is forbidden.

```prolog
:- use_module(library(clpfd)).

% Shifts: 0 = off, 1 = day, 2 = night
shifts(Days) :-
    automaton(Days, [source(rested), sink(rested),
                     sink(night1), sink(night2)],
              [ arc(rested, 0, rested),
                arc(rested, 1, rested),
                arc(rested, 2, night1),
                arc(night1, 0, rested),
                arc(night1, 2, night2),
                arc(night2, 0, rested)
              ]).
```

It checks a given roster:

```prolog
?- shifts([1, 2, 2, 0, 2, 2, 0]).
true.

?- shifts([2, 2, 2, 0]).
false.
```

As a constraint, it fills in what follows from the rules.  After a
night on Monday and before a day shift on Wednesday, Tuesday must be
a day off:

```prolog
?- shifts([2, Tue, 1]).
Tue = 0.
```

Combined with other constraints, it finds rosters.  Here, four
nights in five days:

```prolog
?- length(Days, 5),
   shifts(Days),
   global_cardinality(Days, [0-_, 1-_, 2-4]),
   label(Days).
Days = [2, 2, 0, 2, 2].
```
