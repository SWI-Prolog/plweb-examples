<!-- unapproved -->
# Declaring how a predicate is called

A mode declaration states, for each argument, whether it is bound
when the predicate is called: `+` (bound), `-` (unbound) or `?` (no
claim).  Place it before the clauses.  Below, `status_code/2` maps
a status to an HTTP code; it is called with the status bound.
`capital/2` is a relation that is used in both directions.

```
:- mode(status_code(+, -)).
:- mode(capital(?, ?)).

status_code(ok, 200).
status_code(not_found, 404).
status_code(server_error, 500).

capital(france, paris).
capital(spain, madrid).
```

Tools read the declaration with predicate_property/2:

```
?- predicate_property(status_code(_, _), mode(Mode)).
Mode = status_code(+, -).

?- predicate_property(capital(_, _), mode(Mode)).
Mode = capital(?, ?).
```

A predicate has one mode.  A second mode/1 for the same predicate
replaces the first, so a relation that is used in both directions
gets `?` for the arguments that may be bound or unbound.  Only `+`,
`-` and `?` are accepted:

```
?- mode(status_code(++, -)).
ERROR: Domain error: `mode' expected, found `++'
```

## Modes and indexing

The just-in-time clause indexing does not consider arguments
declared `-`.  A `-` for an argument that is bound in a call costs
the indexing on that argument.  Here, `http_code/2` maps the other
way, but its first argument is wrongly declared as output.  The
lookup by code no longer selects the clause directly and leaves a
choice point:

```wrong
:- mode(http_code(-, +)).

http_code(200, ok).
http_code(404, not_found).
http_code(500, server_error).
```

```
?- http_code(200, Status).
Status = ok ;
false.
```

Without the declaration, or with `?`, the same query is
deterministic and answers `Status = ok.`

## Modes and tabling

auto_table/0 tables predicates that may recurse forever.  A `+` on
an argument on which a predicate recurses structurally, such as a
list, tells it that the recursion terminates; see [letting Prolog
decide what to table](</examples/core/auto_table>).
