<!-- unapproved -->
# Counting valid configurations with sat_count/2

A program has six build options, so there are 2^6 = 64
combinations.  sat_count/2 counts how many of them satisfy the
rules, without enumerating them.  `+[1|Vs]` is a formula that is
always true and contains all variables `Vs`, so the count is over
all options.

```prolog
:- use_module(library(clpb)).
:- use_module(library(pairs)).
:- use_module(library(apply)).
:- use_module(library(lists)).

build_options(#{cache:Cache, compress:Compress,
                encrypt:Encrypt, log:Log,
                debug:Debug, trace:Trace}) :-
    sat(Compress =< Cache),
    sat(Trace =< Debug),
    sat(Debug =< Log),
    sat(~(Encrypt * Debug)).

valid_builds(Fixed, Count) :-
    build_options(Options),
    Fixed :< Options,
    dict_pairs(Options, _, Pairs),
    pairs_values(Pairs, Vs),
    sat_count(+[1|Vs], Count).
```

The second argument fixes some options before counting.

```prolog
?- valid_builds(#{}, Count).
Count = 18.

?- valid_builds(#{encrypt:1}, Count).
Count = 6.
```

The count is computed from the BDD, so it stays fast when
enumerating is no longer possible.  Below, each of `N` plugins comes
in a light and a full variant, of which at most one can be
installed.

```prolog
plugin_installs(N, Count) :-
    length(Plugins, N),
    maplist(one_variant, Plugins),
    pairs_keys_values(Plugins, Light, Full),
    append(Light, Full, Vs),
    sat_count(+[1|Vs], Count).

one_variant(Light-Full) :-
    sat(~(Light * Full)).
```

```prolog
?- plugin_installs(40, Count).
Count = 12157665459056928801.
```

That is 3^40: enumerating these with labeling/1 is not an option.
