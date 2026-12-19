<!-- unapproved -->
# Writing a predicate that takes options

Many predicates take a list of options as last argument.  A
predicate that adds an option to a library predicate typically:

  - removes its own options with select_option/4, which also
    provides a default;
  - adds its own defaults for the options of the library predicate
    with merge_options/3, where the options of the caller win;
  - passes the remaining options on.

The predicate below prints rows as CSV with a semicolon as default
separator, and adds an option `header(Columns)`:

```prolog
:- use_module(library(option)).
:- use_module(library(csv)).

print_table(Rows, Options0) :-
    select_option(header(Header), Options0, Options1, []),
    merge_options(Options1, [separator(0';)], Options),
    (   Header == []
    ->  AllRows = Rows
    ;   HeaderRow =.. [row|Header],
        AllRows = [HeaderRow|Rows]
    ),
    csv_write_stream(current_output, AllRows, Options).
```

```prolog
?- print_table([row(tea, 2), row(milk, 1)], []).
tea;2
milk;1
true.

?- print_table([row(tea, 2), row(milk, 1)],
               [header([product, quantity]), separator(0',)]).
product,quantity
tea,2
milk,1
true.
```

Options may also be written as `Name=Value` or passed as a dict:

```prolog
?- print_table([row(tea, 2)], [header=[product, quantity]]).
product;quantity
tea;2
true.

?- print_table([row(tea, 2)], #{header:[product, quantity]}).
product;quantity
tea;2
true.
```

option/2 and option/3 get the value of an option without removing
it, e.g., `option(timeout(Time), Options, infinite)`.
