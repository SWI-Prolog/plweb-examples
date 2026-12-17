<!-- unapproved -->
# Converting between a term and a list with =../2

`=../2` ("univ") converts a term to a list of its name followed by its
arguments, and back.  It is useful when the name of a term is computed
at runtime or the name and the arguments are processed together.
Below, command-line style options such as `"--port=8080"` become
option terms such as `port(8080)`:

```
:- use_module(library(apply)).

option_term(String, Option) :-
    string_concat("--", Spec, String),
    split_string(Spec, "=", "", [NameS, ValueS]),
    atom_string(Name, NameS),
    term_string(Value, ValueS),
    Option =.. [Name, Value].

options(Strings, Options) :-
    maplist(option_term, Strings, Options).
```

```
?- options(["--port=8080", "--host=localhost"], Options).
Options = [port(8080), host(localhost)].
```

The reverse is just as easy:

```
?- port(8080) =.. [Name, Value].
Name = port,
Value = 8080.
```

`=../2` also accepts an atom or a number, as a term without
arguments: `foo =.. L` gives `L = [foo]` and `T =.. [foo]` gives
`T = foo`.  For compounds without arguments, such as `foo()`, use
compound_name_arguments/3.

## When not to use it

To call a goal with extra arguments, use call/N rather than building
the goal with `=../2` and append/3.  To get only the name and arity,
use functor/3.  To get a single argument, use arg/3.  These do not
create a list.

A common mistake is to use `=../2` to build a term whose arguments are
not yet known.  The list must be a proper list:

```wrong
?- T =.. [point|Args].
ERROR: Arguments are not sufficiently instantiated
```

Use functor/3 to create a term with fresh arguments:

```
?- functor(T, point, 2).
T = point(_, _).
```
