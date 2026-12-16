# Tabling finite automata: minimising a DFA

The subset construction for the regular expression `(a|b)*abb`
yields the deterministic finite automaton (DFA) below, with start
state `q0` and final state `q4`.  It has a redundant state.  Two
states can be merged if no input string is accepted from one and
rejected from the other.

```
:- use_module(library(solution_sequences)).

dfa_move(q0, a, q1).
dfa_move(q0, b, q2).
dfa_move(q1, a, q1).
dfa_move(q1, b, q3).
dfa_move(q2, a, q1).
dfa_move(q2, b, q2).
dfa_move(q3, a, q1).
dfa_move(q3, b, q4).
dfa_move(q4, a, q1).
dfa_move(q4, b, q2).

dfa_final(q4).

dfa_state(S) :-
    distinct(S, dfa_move(S, _, _)).
```

Two states are *distinguishable* if one is final and the other is
not, or if some symbol moves them to distinguishable states.  The
moves contain cycles, such as `q1` to itself on `a`: without the
table, even `distinguishable(q0, q1)` runs out of stack.  Two states
are equivalent if they are not distinguishable, tested with tnot/1,
the negation for tabled goals.  As equivalent/2 is not part of the
recursion, `\+` would work as well.

```
:- table distinguishable/2.

distinguishable(S1, S2) :-
    dfa_final(S1),
    dfa_state(S2),
    \+ dfa_final(S2).
distinguishable(S1, S2) :-
    dfa_final(S2),
    dfa_state(S1),
    \+ dfa_final(S1).
distinguishable(S1, S2) :-
    dfa_move(S1, Sym, T1),
    dfa_move(S2, Sym, T2),
    distinguishable(T1, T2).

equivalent(S1, S2) :-
    dfa_state(S1),
    dfa_state(S2),
    tnot(distinguishable(S1, S2)).

state_class(S, Class) :-
    dfa_state(S),
    setof(S1, equivalent(S, S1), Class).
```

Only `q0` and `q2` are equivalent.  Merging each class into one
state gives the minimal DFA for `(a|b)*abb`, with four states.

```
?- equivalent(S1, S2), S1 @< S2.
S1 = q0,
S2 = q2 ;
false.

?- setof(Class, S^state_class(S, Class), Classes).
Classes = [[q0, q2], [q1], [q3], [q4]].
```

Adapted from David S. Warren, _Programming in Tabled Prolog_.
