<!-- unapproved -->
# Checking the arguments of a predicate

must_be/2 raises the standard ISO error if an argument does not have
the expected type.  The caller then gets a clear message instead of a
failure or a confusing error deep inside the code.  The predicates in
library(error), such as existence_error/2, raise the other standard
errors.

```prolog
:- use_module(library(error)).

:- dynamic volume/1.

track(intro, 'music/intro.mp3').
track(theme, 'music/theme.ogg').

set_volume(Level) :-
    must_be(between(0, 100), Level),
    retractall(volume(_)),
    assertz(volume(Level)).

track_file(Track, File) :-
    must_be(atom, Track),
    (   track(Track, File)
    ->  true
    ;   existence_error(track, Track)
    ).
```

An unbound argument raises an instantiation error, a value of the
wrong type a type error and an integer out of range a domain error:

```prolog
?- set_volume(_).
ERROR: Arguments are not sufficiently instantiated

?- set_volume(loud).
ERROR: Type error: `between(0,100)' expected, found `loud' (an atom)

?- set_volume(150).
ERROR: Domain error: `between(0,100)' expected, found `150'
```

An existence error tells the caller that the value is valid, but
there is no such object:

```prolog
?- track_file(theme, File).
File = 'music/theme.ogg'.

?- track_file(outro, File).
ERROR: track `outro' does not exist
```

Use is_of_type/2 to test a type without raising an error:

```prolog
?- is_of_type(list(integer), [1, 2, a]).
false.
```
