<!-- unapproved -->
# Spreading cache files over directories with term_hash/2

term_hash/2 computes a number from a ground term.  The number is the
same on every platform and in every version of SWI-Prolog, so it can
be used for names that persist.  Below, a download cache stores each
URL in a file named after its hash.  The first two hexadecimal digits
select a subdirectory, so no directory gets too many files:

```
cache_file(URL, File) :-
    term_hash(URL, Hash),
    format(atom(Hex), '~16r', [Hash]),
    sub_atom(Hex, 0, 2, _, Dir),
    format(atom(File), 'cache/~w/~w', [Dir, Hex]).
```

```
?- cache_file('https://www.swi-prolog.org/', File).
File = 'cache/f6/f66dafad'.
```

Different terms can have the same hash.  A cache must therefore also
store the key, and compare it when reading the file.  For a hash that
is practically unique, use variant_sha1/2 or library(crypto).

If the term is not ground, term_hash/2 leaves the hash unbound:

```
?- term_hash(point(X, 1), Hash).
true.
```
