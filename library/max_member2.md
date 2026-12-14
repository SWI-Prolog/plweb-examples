<!-- unapproved -->
<!-- review: use max_list/2 for lists holding numbers as SWI-Prolog defines standard order of mixed type numbers differently than ISO. -->
<!-- review: refer to `@=</2` to get a predicate link -->
# Finding the element with the highest score

max_member/2 uses the standard order of terms.  As `Key-Value` pairs are
compared on the key first, the element with the highest score is found
by making the score the key.

```
best_player(Scores, Player) :-
    max_member(_Score-Player, Scores).
```

```
?- best_player([12-ann, 31-bob, 7-cyd, 31-amy], Player).
Player = bob.
```

If two pairs have the same key, the pair with the larger value wins:
`31-bob` is larger than `31-amy` in the standard order of terms.

Because the standard order compares numbers by value, max_member/2
also works for lists of mixed integers and floats, but atoms
are compared alphabetically:

```
?- max_member(X, [3, 2.5, 10]).
X = 10.

?- max_member(X, ['3', '25', '10']).
X = '3'.
```

Use max_member/3 to compare using a different ordering, for example by
the length of a string.  Like `@=<`, the comparison predicate must succeed
if its first argument is not larger than its second:

```
shorter_or_equal(S1, S2) :-
    string_length(S1, L1),
    string_length(S2, L2),
    L1 =< L2.
```

```
?- max_member(shorter_or_equal, Longest,
              ["pear", "banana", "fig"]).
Longest = "banana".
```
