<!-- unapproved -->
# Counting in a term with setarg/3

A compound term can serve as an array: arg/3 reads an element in
constant time and setarg/3 replaces it.  Below, a term with 26
arguments counts the letters of a text.  compound_name_arguments/3
creates it with all counts set to 0:

```
:- use_module(library(apply)).

letter_counts(Text, Counts) :-
    length(Zeros, 26),
    maplist(=(0), Zeros),
    compound_name_arguments(Counts, counts, Zeros),
    string_codes(Text, Codes),
    maplist(count_letter(Counts), Codes).

count_letter(Counts, Code) :-
    (   between(0'a, 0'z, Code)
    ->  I is Code - 0'a + 1,
        arg(I, Counts, N0),
        N is N0 + 1,
        setarg(I, Counts, N)
    ;   true
    ).

letter_count(Text, Letter, Count) :-
    letter_counts(Text, Counts),
    char_code(Letter, Code),
    I is Code - 0'a + 1,
    arg(I, Counts, Count).
```

```
?- letter_count("banana bread", a, N).
N = 4.
```

setarg/3 changes the term in place, but backtracking undoes the
change, as it undoes a binding.  The first count below is undone by
`fail`, so `C` is again 0:

```
?- T = counter(0),
   (   setarg(1, T, 1), fail
   ;   arg(1, T, C)
   ).
T = counter(0),
C = 0.
```

For the same reason, letter_counts/2 uses maplist/2 rather than
forall/2: forall/2 backtracks after each step, which would undo every
count.  Use nb_setarg/3 if the value must survive backtracking.

A pure alternative to the counts term is msort/2 and clumped/2 from
library(lists), or a library(assoc) map from letter to count.  These
are often fast enough and are easier to reason about.
