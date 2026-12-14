<!-- unapproved -->
# Scanning a string by position

string_code/3 accesses one character by its index.  You do not need
to convert the string to a list first.  It fails when the index is
past the end of the string, and you can use that to end a loop.  The
predicate below finds the first character at or after `I0` that is
not white space:

```
skip_white(String, I0, I) :-
    string_code(I0, String, C),
    code_type(C, space),
    !,
    I1 is I0+1,
    skip_white(String, I1, I).
skip_white(_, I, I).
```

```
?- skip_white("   hello", 1, I).
I = 4.
?- skip_white("   ", 1, I).
I = 4.
```

If the index is unbound, string_code/3 enumerates the positions of a
character:

```
?- string_code(I, "a,b,c", 0',).
I = 2 ;
I = 4.
```

Indexes start at 1, so the last character is at the index equal to
the length of the string:

```
?- S = "Hello.", string_length(S, Len),
   string_code(Len, S, Last).
S = "Hello.",
Len = 6,
Last = 46.
```
