<!-- unapproved -->
# Choosing the most valuable features with weighted_maximum/3

A release can hold at most three features.  Some features need
another one.  weighted_maximum/3 assigns `1` (included) or `0` to
each feature such that the rules hold and the total value is
maximal.  On backtracking it returns all optimal releases.

```prolog
:- use_module(library(clpb)).
:- use_module(library(apply)).
:- use_module(library(pairs)).

feature_value(search,  8).
feature_value(export,  6).
feature_value(sync,    7).
feature_value(offline, 4).
feature_value(sharing, 6).

release([search-Search, export-Export, sync-Sync,
         offline-Offline, sharing-Sharing]) :-
    sat(Offline =< Sync),          % offline needs sync
    sat(Sharing =< Sync),          % sharing needs sync
    sat(~(Search * Offline)),      % no offline search index
    sat(card([0-3], [Search, Export, Sync,
                     Offline, Sharing])).

best_release(Release, Value) :-
    release(Release),
    pairs_keys_values(Release, Features, Vs),
    maplist(feature_value, Features, Weights),
    weighted_maximum(Weights, Vs, Value).
```

```prolog
?- best_release(Release, Value).
Release = [search-1, export-1, sync-1, offline-0, sharing-0],
Value = 21 ;
Release = [search-1, export-0, sync-1, offline-0, sharing-1],
Value = 21.
```

All variables passed to weighted_maximum/3 must be unbound.  If the
rules already fix a feature, leave it out of the list, or it raises
an uninstantiation error.  Negative weights turn the problem into
minimising, for example the cost of the chosen features.
