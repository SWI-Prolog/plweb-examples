<!-- unapproved -->
# Using a string as a set of characters

If the index is unbound, `string_code(_, Set, C)` is true when
character C appears in the string Set.  This is a compact way to
write a test against a fixed set of characters.  The example rejects
values that could inject extra lines into a mail or HTTP header:

```
safe_header_value(Value) :-
    \+ ( string_code(_, Value, C),
         string_code(_, "\r\n", C)
       ).
```

```
?- safe_header_value("Hello world").
true.
?- safe_header_value("Hello\r\nBcc: victim@example.com").
false.
```

To test that _all_ characters have some property, combine
string_code/3 with forall/2:

```
?- forall(string_code(_, "max_size", C), code_type(C, csym)).
true.
?- forall(string_code(_, "max-size", C), code_type(C, csym)).
false.
```
