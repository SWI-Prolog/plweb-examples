<!-- unapproved -->
# Counting satisfied preferences with reification

A team meeting gets a day (1 is Monday, 5 is Friday) and a start
hour.  Each member has a preference.  `#<==>` reflects whether it
holds in a 0/1 variable, and `#\/` and `#/\` combine conditions:

```
:- use_module(library(clpfd)).
:- use_module(library(apply)).

preference(_Day-Hour, ann, B) :- B #<==> Hour #< 12.
preference(Day-_Hour, bob, B) :- B #<==> Day #\= 1.
preference(Day-Hour, carol, B) :-
    B #<==> (Day #= 5 #\/ Hour #>= 14).
preference(Day-Hour, dave, B) :-
    B #<==> (Day #= 1 #/\ Hour #< 10).

slot_satisfied(Day-Hour, Members, Count) :-
    Day in 1..5,
    Hour in 9..16,
    Day #= 5 #==> Hour #=< 12,
    maplist(preference(Day-Hour), Members, Bs),
    sum(Bs, #=, Count).
```

The office closes early on Friday.  This hard rule is written with
`#==>`.  It propagates both ways: a late hour excludes Friday.

```
?- slot_satisfied(5-Hour, [], _).
Hour in 9..12.

?- slot_satisfied(Day-14, [], _).
Day in 1..4.
```

Labeling with `max(Count)` finds a slot that pleases most members:

```
?- slot_satisfied(Day-Hour, [ann, bob, carol, dave], Count),
   once(labeling([max(Count)], [Day, Hour])).
Day = 5,
Hour = 9,
Count = 3.
```

Reification works in both directions.  Asking for a slot that
pleases everybody makes all four preferences true, which fails:
Bob does not want Monday and Dave only wants Monday.

```
?- slot_satisfied(Slot, [ann, bob, carol, dave], 4).
false.
```
