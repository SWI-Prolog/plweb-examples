# Dynamic programming with tabling: edit distance

The edit distance between two words is the number of insertions,
deletions and substitutions needed to turn one into the other.  The
recursive definition below compares the first letters and tries all
three edits.  On its own it is exponential: the same pairs of
suffixes are solved over and over.  The table/1 directive makes
Prolog solve each pair of suffixes once, turning the definition into
the classic dynamic programming algorithm without an explicit matrix.

```
:- use_module(library(aggregate)).

:- table edit_distance/3.

edit_distance([], Ys, D) :-
    length(Ys, D).
edit_distance([X|Xs], [], D) :-
    length([X|Xs], D).
edit_distance([X|Xs], [Y|Ys], D) :-
    edit_distance(Xs, Ys, D0),
    edit_distance([X|Xs], Ys, D1),
    edit_distance(Xs, [Y|Ys], D2),
    (   X == Y
    ->  Cost = 0
    ;   Cost = 1
    ),
    D is min(D0+Cost, min(D1+1, D2+1)).

word_distance(Word1, Word2, D) :-
    atom_chars(Word1, Chars1),
    atom_chars(Word2, Chars2),
    edit_distance(Chars1, Chars2, D).
```

```
?- word_distance(kitten, sitting, D).
D = 3.

?- word_distance(characterisation, misrepresentation, D).
D = 10.
```

Without the table, `kitten` and `sitting` already need 29,737 calls
and two words of ten letters need over 12 million.  With the table,
Prolog creates one table per pair of suffixes: 56 and 121.  The
second query above does not finish in minutes without tabling.

A typical use is suggesting the closest word from a word list:

```
word(accommodate).
word(accumulate).
word(commodity).

closest_word(Word, Closest) :-
    aggregate_all(min(D, W),
                  ( word(W), word_distance(Word, W, D) ),
                  min(_, Closest)).
```

```
?- closest_word(acommodate, Word).
Word = accommodate.
```

The tables stay after the query.  If the program compares many
words, clear them when done:

```
?- abolish_table_subgoals(edit_distance(_, _, _)).
true.
```
