# Dividing work hours with sum/3

sum/3 constrains the sum of a list of finite domain variables.  Here
the hours of a project are divided over a team, where each member
works between 10 and 20 hours:

```
:- use_module(library(clpfd)).
:- use_module(library(pairs)).

team([ann, bob, cem, dan]).

hours_plan(Total, Plan) :-
    team(Members),
    pairs_keys_values(Plan, Members, Hours),
    Hours ins 10..20,
    sum(Hours, #=, Total).
```

Without any search, the constraint narrows each amount to what is
still possible.  With 75 hours, the other three can do at most 60,
so everybody works at least 15:

```
?- hours_plan(75, Plan).
Plan = [ann-_A, bob-_B, cem-_C, dan-_D],
_A in 15..20,
_A+_B+_C+_D#=75,
_B in 15..20,
_C in 15..20,
_D in 15..20.
```

A total that cannot be reached fails at once:

```
?- hours_plan(90, Plan).
false.
```

The total may also be unknown.  Leaving it open gives the range of
totals the team can handle:

```
?- hours_plan(Total, Plan).
Plan = [ann-_A, bob-_B, cem-_C, dan-_D],
_A in 10..20,
_A+_B+_C+_D#=Total,
_B in 10..20,
_C in 10..20,
_D in 10..20,
Total in 40..80.
```

For a sum of integers, use sum_list/2.  sum/3 is for lists that
contain variables, and the relation can be any of `#=`, `#\=`, `#<`,
`#>`, `#=<` or `#>=`.
