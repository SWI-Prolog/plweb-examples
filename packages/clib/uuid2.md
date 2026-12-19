<!-- unapproved -->
# Creating unique identifiers with UUIDs

A UUID is a 128-bit identifier that can be created without a
central registry, e.g., for database records or messages.  uuid/1
creates a version 1 UUID, which contains the time and the network
(MAC) address of the machine.  If that should not be revealed, ask
for a random version 4 UUID:

```prolog
?- uuid(_Id, [version(4)]),
   uuid_property(_Id, version(Version)).
Version = 4.
```

Versions 3 and 5 compute the UUID from a name, so the same name
always gives the same UUID.  The name is qualified by a namespace:
`dns`, `url`, `oid` or `x500`.  Version 5 uses SHA-1 and is
preferred over version 3, which uses MD5.

```prolog
?- uuid(Id, [version(5), dns('www.swi-prolog.org')]).
Id = 'e5f6b3bb-4ff4-5f5a-91fe-d5291a856fc1'.

?- uuid(Id, [version(5), url('https://www.swi-prolog.org/')]).
Id = '4d80f80d-2fd8-5754-85bd-dcb1eeaf53e4'.
```

is_uuid/1 tests whether a text is a valid UUID:

```prolog
?- is_uuid('e5f6b3bb-4ff4-5f5a-91fe-d5291a856fc1').
true.

?- is_uuid('e5f6b3bb-4ff4').
false.
```

Versions 1, 3 and 5 need SWI-Prolog built with the OSSP UUID library.
Without it, only version 4 is available.
