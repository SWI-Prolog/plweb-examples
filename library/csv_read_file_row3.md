<!-- unapproved -->
# Processing a large CSV file row by row

csv_read_file/3 reads the whole file into a list.  For large files,
csv_read_file_row/3 is better: it backtracks over the rows and
reads them as it goes, so memory use does not grow with the size of
the file.  The option `line(Line)` gives the number of the row, which is the
line number unless a quoted field spans multiple lines.

Given `orders.csv`:

```text
product,quantity
tea,2
coffee,many
milk,1
cocoa,
```

```prolog
:- use_module(library(csv)).

invalid_quantity(File, Line, Product) :-
    csv_read_file_row(File, row(Product, Quantity),
                      [line(Line)]),
    Line > 1,
    \+ integer(Quantity).

total_quantity(File, Total) :-
    aggregate_all(sum(Qty),
                  ( csv_read_file_row(File, row(_, Qty), []),
                    integer(Qty)
                  ),
                  Total).
```

```prolog
?- invalid_quantity('orders.csv', Line, Product).
Line = 3,
Product = coffee ;
Line = 5,
Product = cocoa ;
false.

?- total_quantity('orders.csv', Total).
Total = 3.
```
