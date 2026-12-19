<!-- unapproved -->
# Calling Python functions

library(janus) embeds Python.  py_call/2 calls a function in a
module, written as `Module:Function(Args...)`, and converts the
result to Prolog.  In an interactive session, the first call adds
the current directory to the Python module search path and says so.  Keyword arguments are written as `Name=Value`.

```prolog
?- py_call(math:sqrt(2), X).
% Interactive session; added `.` to Python `sys.path`
X = 1.4142135623730951.

?- py_call(sorted([3, 1, 2], reverse=true), X).
X = [3, 2, 1].

?- py_call(datetime:date(2026, 12, 24):isoformat(), X).
X = '2026-12-24'.
```

Prolog lists become Python lists and dicts become Python dicts.
Python strings are returned as atoms, tuples as terms `-(...)`,
dicts as dicts tagged `py`, and `None`, `True` and `False` as
`@none`, `@true` and `@false`:

```prolog
?- py_call(json:dumps(#{name:"Ann", tags:[a, b]}), JSON).
JSON = '{"name": "Ann", "tags": ["a", "b"]}'.

?- py_call(json:loads("{\"a\": [1, null, true]}"), X).
X = py{a:[1, @(none), @(true)]}.

?- py_call(divmod(17, 5), X).
X = 3-2.
```

Python exceptions become Prolog exceptions:

```prolog
?- catch(py_call(statistics:mean([]), _),
         error(python_error(Class, _), _),
         true).
Class = 'StatisticsError'.
```

## Keeping a Python object

Results are converted to Prolog where possible.  A `Counter` is a
Python dict, so it is returned as a Prolog dict and its methods are
no longer available:

```prolog
?- py_call(collections:'Counter'("abracadabra"), C).
C = py{a:5, b:2, c:1, d:1, r:2}.
```

With the option `py_object(true)`, py_call/3 returns a reference to
the Python object, on which we can call methods:

```prolog
?- py_call(collections:'Counter'("abracadabra"), _C,
           [py_object(true)]),
   py_call(_C:most_common(2), Top).
Top = [a-5, b-2].
```

The Python object is released when the Prolog reference is garbage
collected.  py_free/1 releases it immediately.
