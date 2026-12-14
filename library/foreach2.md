<!-- unapproved -->
# Adding a constraint for each clash with foreach/2

A conference has three time slots.  Talks by the same speaker must
be in different slots.  The clashes are found by a goal, and each
clash adds a constraint between two slot variables.  foreach/2
keeps all these constraints, so labeling finds a valid schedule.

```
:- use_module(library(aggregate)).
:- use_module(library(clpfd)).
:- use_module(library(pairs)).

talk(intro,   ann).
talk(tabling, ann).
talk(clpfd,   bob).
talk(dcgs,    bob).
talk(web,     ann).

clash(T1, T2) :-
    talk(T1, Speaker),
    talk(T2, Speaker),
    T1 @< T2.

apart(T1, T2, Slots) :-
    memberchk(T1-S1, Slots),
    memberchk(T2-S2, Slots),
    S1 #\= S2.

schedule(N, Slots) :-
    findall(Talk-_, talk(Talk, _), Slots),
    pairs_values(Slots, Vars),
    Vars ins 1..N,
    foreach(clash(T1, T2), apart(T1, T2, Slots)),
    once(label(Vars)).
```

Ann gives three talks, so two slots are not enough:

```
?- schedule(2, Slots).
false.
?- schedule(3, Slots).
Slots = [intro-1, tabling-2, clpfd-1, dcgs-2, web-3].
```

forall/2 undoes the bindings of each call, and with them the
constraints.  The schedule below puts all talks in slot 1:

```wrong
schedule_forall(N, Slots) :-
    findall(Talk-_, talk(Talk, _), Slots),
    pairs_values(Slots, Vars),
    Vars ins 1..N,
    forall(clash(T1, T2), apart(T1, T2, Slots)),
    once(label(Vars)).
```

```wrong
?- schedule_forall(2, Slots).
Slots = [intro-1, tabling-1, clpfd-1, dcgs-1, web-1].
```
