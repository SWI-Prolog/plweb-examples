<!-- unapproved -->
# Checking product configuration rules with sat/1

Configuration rules are Boolean constraints: an option is `1`
(chosen) or `0` (not chosen), `=<` states that one option requires
another and `~(A*B)` that two options exclude each other.  Each rule
is posted with sat/1, which fails as soon as the rules can no longer
be satisfied.

```prolog
:- use_module(library(clpb)).

laptop(Gpu, BigBattery, Thin, Touch, Pen) :-
    sat(Gpu =< BigBattery),     % GPU needs the big battery
    sat(~(Gpu * Thin)),         % GPU does not fit thin case
    sat(Pen =< Touch).          % pen needs a touch screen
```

The rules are consistent, but a thin laptop with a GPU is not
possible:

```prolog
?- laptop(_, _, _, _, _).
true.

?- laptop(1, _, 1, _, _).
false.
```

A choice propagates to the other options without searching: choosing
the GPU forces the big battery and a normal case.

```prolog
?- laptop(1, Battery, Thin, _, _).
Battery = 1,
Thin = 0.
```

labeling/1 enumerates the remaining configurations, here for a
customer who wants a pen and the big battery:

```prolog
?- laptop(Gpu, 1, Thin, _, 1), labeling([Gpu, Thin]).
Gpu = Thin, Thin = 0 ;
Gpu = 0,
Thin = 1 ;
Gpu = 1,
Thin = 0.
```
