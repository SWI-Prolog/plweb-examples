<!-- unapproved -->
# Multi-line strings and text templates

library(strings) adds the quasi quotation `{|string||...|}` for
multi-line text such as SQL queries, messages or code in another
language.  If the text starts on a new line, the common indentation
is removed, so the text can be indented along with the program:

```prolog
:- use_module(library(strings)).

active_users_query(SQL) :-
    SQL = {|string||
           SELECT name
           FROM users
           WHERE active = 1
           |}.
```

```prolog
?- active_users_query(SQL).
SQL = "SELECT name\nFROM users\nWHERE active = 1\n".
```

With arguments, `{|string(Var, ...)||...|}` is a template: `{Var}`
inserts the value of the variable.  A `|` that starts a line marks
the margin explicitly, which makes empty lines and leading spaces
visible.

```prolog
reminder(Name, Count, Text) :-
    Text = {|string(Name, Count)||
            | Dear {Name},
            |
            | You have {Count} unread messages.
            |}.
```

```prolog
?- reminder("Ann", 3, Text).
Text = "Dear Ann,\n\nYou have 3 unread messages.\n".
```

interpolate_string/4 does the same for a template that is only known
at runtime, e.g., read from a file.  The names in the template must
look like Prolog variables.  `{Name,Default}` provides a default; a
name without default and without value raises an error.

```prolog
?- interpolate_string("Hi {Name}, we ship {When,soon}",
                      Text, ['Name'="Ann"], []).
Text = "Hi Ann, we ship soon".

?- interpolate_string("Hello {Name}", Text, [], []).
ERROR: template_var `'Name'' does not exist
```
