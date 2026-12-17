<!-- unapproved -->
# Selecting columns of CSV rows with arg/3

csv_read_file/2 returns each line of a CSV file as a `row(...)` term,
the first line being the header.  arg/3 selects a field by its
position, without converting the row to a list.  The rows below are
what csv_read_file/2 returns for a small file:

```
:- use_module(library(apply)).

rows([ row(name, city, age),
       row(ann, paris, 31),
       row(bob, rome, 25),
       row(cyd, paris, 42)
     ]).

column(Name, Values) :-
    rows([Header|Rows]),
    arg(I, Header, Name),
    !,
    maplist(arg(I), Rows, Values).
```

With an unbound index, arg/3 enumerates the arguments, so
`arg(I, Header, Name)` finds the position of a column by its name.
`maplist(arg(I), Rows, Values)` then takes that argument from every
row:

```
?- column(city, Cities).
Cities = [paris, rome, paris].
?- column(age, Ages), sum_list(Ages, Total).
Ages = [31, 25, 42],
Total = 98.
?- column(email, Emails).
false.
```

arg/3 takes constant time, whatever the position.  nth1/3 on a list
must walk to the element.  Fixed-size records with many fields are
therefore best kept as compound terms.
