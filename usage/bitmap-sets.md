<!-- unapproved -->
# Sets of numbers as bitmaps

An integer can serve as an array of bits: bit I is 1 if I is in the
set.  SWI-Prolog integers are unbounded, so the set can be large.
The bitwise operators then work on the whole set at once: `/\` is
the intersection, `\/` the union and `\` the complement.  Below,
each word of a small document collection maps to the set of
documents that contain it:

```
:- use_module(library(aggregate)).
:- use_module(library(lists)).

doc(0, "the cat sat on the mat").
doc(1, "the dog sat").
doc(2, "a cat and a dog").
doc(3, "the mat").

word_docs(Word, Set) :-
    aggregate_all(sum(1<<Id),
                  ( doc(Id, Text),
                    split_string(Text, " ", "", Words),
                    memberchk(Word, Words)
                  ),
                  Set).

set_members(0, []) :-
    !.
set_members(Set, [I|Is]) :-
    I is lsb(Set),
    Set1 is Set /\ \(1<<I),
    set_members(Set1, Is).
```

Documents with "cat" and "sat", and with "the" but not "cat":

```
?- word_docs("cat", Cat), word_docs("sat", Sat),
   Both is Cat /\ Sat,
   set_members(Both, Docs).
Cat = 5,
Sat = 3,
Both = 1,
Docs = [0].
?- word_docs("the", The), word_docs("cat", Cat),
   NoCat is The /\ \Cat,
   set_members(NoCat, Docs).
The = 11,
Cat = 5,
NoCat = 10,
Docs = [1, 3].
```

getbit/2 tests one element and popcount/1 counts the elements:

```
?- word_docs("the", The),
   InDoc3 is getbit(The, 3),
   Count is popcount(The).
The = 11,
InDoc3 = 1,
Count = 3.
```

Bitmaps pay off for sets of many small numbers that are combined as a
whole: the operators process 64 elements per machine word.  An
integer cannot be changed, so adding one element creates a new
integer.  Build a large set once, not one element at a time in a long
loop.  Compare with the
[other array representations](</examples/usage/arrays>).
