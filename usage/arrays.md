<!-- unapproved -->
# Arrays in Prolog

Prolog has no array type, but several terms and libraries can serve
as one.  A _dense_ array has a value for every index from 1 or 0 up to
its size.  A _sparse_ array has values for a few indices from a large
range, or uses other keys than integers.  Pick the first row that
matches your task:

| Task                                         | Use                    |
|----------------------------------------------|------------------------|
| Dense, fixed size, read only                 | a compound and arg/3   |
| Dense, updated in a recursive loop           | a compound and setarg/3 |
| Dense, updated in a failure-driven loop      | a compound and nb_setarg/3 |
| Dense and large, keep old versions           | a [tree of compounds](</examples/usage/array-tree>) |
| Sparse, keep old versions                    | library(assoc) or library(rbtrees) |
| Sparse, small, mostly read, atom or small integer keys | a dict |
| Sparse, many updates, old versions not needed | library(hashtable)    |
| A set of small natural numbers, combined as a whole | an integer as a [bitmap](</examples/usage/bitmap-sets>) |
| Shared by threads or kept between queries    | dynamic facts, see [keeping data](</examples/usage/keeping-data>) |

The representations differ as follows (N is the size of the array):

| Representation   | Read      | Update     | Old version | Undone on backtracking |
|------------------|-----------|------------|-------------|------------------------|
| List and nth1/3  | O(N)      | O(N)       | kept        | yes                    |
| Compound, copy   | O(1)      | O(N)       | kept        | yes                    |
| Compound, setarg/3 | O(1)    | O(1)       | lost        | yes                    |
| Compound, nb_setarg/3 | O(1) | O(1)       | lost        | no                     |
| Tree of compounds | O(log N) | O(log N)   | kept        | yes                    |
| assoc, rbtrees   | O(log N)  | O(log N)   | kept        | yes                    |
| Dict             | O(log N)  | O(N)       | kept        | yes                    |
| hashtable        | O(1)      | O(1)       | lost        | yes                    |

See [updating an array](</examples/usage/array-update>) for the three
ways to update a compound.

## Lists are not arrays

Called with an index, nth1/3 walks the list from its head to that
position, so reading element I takes time proportional to I.  A loop
that computes an index and then looks up the element, as one would do
with an array, therefore takes time quadratic in the length of the
list.  time/1 does not show this in the inferences, as the walk is a
single inference, but it does in the CPU time:

```wrong
?- numlist(1, 50_000, _L),
   time(forall(between(1, 50_000, I),
               nth1(I, _L, _))).  % unchecked
% 199,999 inferences, 1.719 CPU in 1.723 seconds (100% CPU, 116343 Lips)
true.
```

Called with an unbound index, nth1/3 enumerates the elements with
their index on backtracking.  Each solution continues from the
previous one, so visiting all elements takes linear time:

```
?- numlist(1, 50_000, _L),
   time(forall(nth1(_, _L, _), true)).  % unchecked
% 100,001 inferences, 0.002 CPU in 0.002 seconds (99% CPU, 49138850 Lips)
true.
```

To process every element, walk the list itself, with maplist/2..
or foldl/4, or enumerate it as above.  If you need random access, such
as a binary search or a lookup with a computed index, convert the list
once to a compound and use arg/3:

```
?- compound_name_arguments(Array, a, [x, y, z]),
   arg(2, Array, E).
Array = a(x, y, z),
E = y.
```

The arity of a compound is unbounded, so this works for lists of any
length.

## Sparse arrays

library(assoc) (AVL trees) and library(rbtrees) (red-black trees) are
persistent: an update creates a new tree that shares all but O(log N)
nodes with the old one, which stays valid.  rbtrees offer some
operations that assoc lacks, such as rb_insert_new/4.  Both order the
keys in standard order, so any ground term can be a key.  See
[memory of a toy machine](</examples/library/put_assoc4>) and
[filling a region](</examples/library/rb_insert_new4>).

A dict also keeps its keys sorted and looks them up with a binary
search, but each update copies the whole dict.  Its keys are atoms
or small integers.  See
[a sparse polynomial](</examples/core/put_dict-sparse-array>).

library(hashtable) changes the table in place in constant time, using
setarg/3.  It accepts any term but a variable as key.  See
[detecting a cycle](</examples/library/ht_put_new3>).
