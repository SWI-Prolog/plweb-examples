<!-- unapproved -->
# Finding all occurrences of a substring

If `SubString` is given and `Before` is unbound, sub_string/5
enumerates the occurrences from left to right on backtracking.  Use
once/1 or a cut if you only want the first.

```
?- sub_string("a.b.c", Before, _, After, ".").
Before = 1,
After = 3 ;
Before = 3,
After = 1 ;
false.
```

Combined with aggregate_all/3 this counts occurrences, e.g. the
number of lines in a text:

```
?- aggregate_all(count,
                 sub_string("one\ntwo\nthree\n", _, _, _, "\n"),
                 N).
N = 3.
```

The _last_ occurrence is the one with the smallest `After`.  The
example below uses this to split a dotted name such as a Python
module name into its package and the last component.

```
split_last_dot(Name, Package, Last) :-
    aggregate_all(min(After),
                  sub_string(Name, _, _, After, "."),
                  A),
    sub_string(Name, Before, 1, A, "."),
    sub_string(Name, 0, Before, _, Package),
    sub_string(Name, _, A, 0, Last).
```

```
?- split_last_dot("xml.etree.ElementTree", Package, Module).
Package = "xml.etree",
Module = "ElementTree".

?- split_last_dot("json", Package, Module).
false.
```

For file names, use file_name_extension/3 rather than this code.
