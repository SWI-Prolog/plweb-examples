<!-- unapproved -->
# Getting the last element of a list

A typical use of last/2 is to pick the last part after splitting a
text, such as the last component of a dotted name:

```
?- split_string("xml.etree.ElementTree", ".", "", Parts),
   last(Parts, Last).
Parts = ["xml", "etree", "ElementTree"],
Last = "ElementTree".
```

last/2 fails on the empty list.  Note that the argument order differs
between Prolog systems; some define `last(Last, List)`.
