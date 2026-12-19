<!-- unapproved -->
# Reading CSV files that are not comma separated

Spreadsheets in many countries export CSV with a semicolon as
separator, because the comma is the decimal separator.  Use the
option `separator`.  `functor` sets the name of the row terms and
`strip(true)` removes white space around the fields.

Given `customers.csv`:

```text
id;name;zip;balance
1;Ann Smith;01234;12,50
2; Bob ;"9;9";7
```

```prolog
?- csv_read_file('customers.csv', [Header|Rows],
                 [ separator(0';),
                   functor(customer),
                   strip(true)
                 ]).
Header = customer(id, name, zip, balance),
Rows = [customer(1, 'Ann Smith', 1234, '12,50'),
        customer(2, 'Bob', '9;9', 7)].
```

Fields are returned as atoms, or as numbers if they look like a
number.  This loses the leading zero of the zip code `01234`.  The
option `convert(false)` keeps all fields as atoms, so you can
convert the columns that hold numbers yourself:

```prolog
:- use_module(library(csv)).

customer(File, Id, Name, Zip) :-
    csv_read_file(File, [_Header|Rows],
                  [ separator(0';),
                    strip(true),
                    convert(false)
                  ]),
    member(row(IdAtom, Name, Zip, _), Rows),
    atom_number(IdAtom, Id).
```

```prolog
?- customer('customers.csv', Id, Name, Zip).
Id = 1,
Name = 'Ann Smith',
Zip = '01234' ;
Id = 2,
Name = 'Bob',
Zip = '9;9'.
```

All rows must have the same number of fields.  Otherwise
csv_read_file/3 raises an error, unless `match_arity(false)` is
given.
