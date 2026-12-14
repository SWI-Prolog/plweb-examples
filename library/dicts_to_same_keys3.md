<!-- unapproved -->
# Completing records that miss some fields

Records that come from JSON often leave out fields.  Before such
records can be shown as a table, every record needs every column.
dicts_to_same_keys/3 adds the missing keys and calls the `OnEmpty`
closure for each added value.  The closure receives the key, so each
column can have its own default:

```
:- use_module(library(dicts)).

complete_products(Products0, Products) :-
    dicts_to_same_keys(Products0, default_value, Products).

default_value(Key, _Product, Value) :-
    (   default(Key, Value0)
    ->  Value = Value0
    ;   Value = null
    ).

default(stock, 0).
default(description, "").
```

```
?- complete_products([ #{sku:"A1", price:9.5},
                       #{sku:"B2", stock:3},
                       #{sku:"C3", description:"Cable"}
                     ], Products),
   dicts_same_keys(Products, Columns).
Products = [#{description:"", price:9.5, sku:"A1", stock:0}, #{description:"", price:null, sku:"B2", stock:3}, #{description:"Cable", price:null, sku:"C3", stock:0}],
Columns = [description, price, sku, stock].
```

After completion, dicts_same_keys/2 gives the column names.  To fill
all columns with the same value, use dict_fill/4 as `OnEmpty`; to
raise an error for incomplete records, use dict_no_fill/3.
