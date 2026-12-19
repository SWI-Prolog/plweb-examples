<!-- unapproved -->
# Converting between JSON text and dicts

atom_json_dict/3 converts JSON text held in an atom or string, for
example a message or a database field, to a dict and back.

```prolog
?- atom_json_dict('{"id":7, "name":"Ann", "admin":true}',
                  Dict, []).
Dict = #{admin:true, id:7, name:"Ann"}.
```

In the other direction, use `as(string)` to get a string and
`width(0)` to write it on a single line.  Both strings and atoms are
written as JSON strings, except for `true`, `false` and `null`:

```prolog
?- atom_json_dict(Text,
                  #{name:"Ann", role:admin, active:true},
                  [as(string), width(0)]).
Text = "{\"active\":true,\"name\":\"Ann\",\"role\":\"admin\"}".
```

A string with the text `true` is not the same as the JSON constant.
This matters when comparing values read from JSON:

```prolog
?- atom_json_dict('{"a":true, "b":"true", "c":null}', Dict, []),
   Dict.a == true,
   Dict.b == "true".
Dict = #{a:true, b:"true", c:null}.
```

Values that have no JSON counterpart, such as compound terms, raise a
type error:

```prolog
?- atom_json_dict(Text, #{point:p(1,2)}, []).
ERROR: Type error: `json_term' expected, found `p(1,2)' (a compound)
```

The option `value_string_as(atom)` reads string values as atoms,
which is convenient if the values are used as identifiers:

```prolog
?- atom_json_dict('{"status":"done"}', Dict,
                  [value_string_as(atom)]),
   Dict.status == done.
Dict = #{status:done}.
```
