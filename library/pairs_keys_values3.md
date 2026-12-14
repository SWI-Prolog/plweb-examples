<!-- unapproved -->
<!-- review: Use `@>=/2` to have a link -->
<!-- review: findall(..., member(...), ...) is pretty much always bad style.  It copies values, which makes it show and possibly misbehaving on variables and constraints.  Use maplist, include, etc. instead.  For this example you can put the data in a database.  That makes findall/3 ok -->
# Sorting one list by the values of another

pairs_keys_values/3 combines two lists of the same length into a list of
`Key-Value` pairs, and splits such a list again.  Together with the
sorting predicates this allows reordering a list according to a second
list.  Here we rank tags by the number of times they are used.

```
rank_tags(Tags, Counts, Ranked) :-
    pairs_keys_values(Pairs, Counts, Tags),
    sort(1, @>=, Pairs, Sorted),
    pairs_values(Sorted, Ranked).
```

```
?- rank_tags([prolog, lisp, haskell, c], [12, 3, 7, 12],
             Ranked).
Ranked = [prolog, c, haskell, lisp].
```

Note that sort/4 with `@>=` keeps duplicate keys and their original order.
If the keys are computed from the values, map_list_to_pairs/3 is often
simpler.

The other direction splits a list of pairs, for example the result of
findall/3 collecting two things at once:

```
?- findall(Name-Age,
           member(person(Name, Age),
                  [person(ann, 31), person(bob, 25)]),
           Pairs),
   pairs_keys_values(Pairs, Names, Ages).
Pairs = [ann-31, bob-25],
Names = [ann, bob],
Ages = [31, 25].
```
