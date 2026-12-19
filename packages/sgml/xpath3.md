<!-- unapproved -->
# Extracting data from an HTML page

load_html/3 parses HTML, also if it is not well formed, into a list
of `element(Name, Attributes, Content)` terms.  xpath/3 finds
elements in this structure.

Given `products.html`:

```text
<html>
<head><title>Products</title></head>
<body>
<h1>Products</h1>
<table id="products">
  <tr><th>Name</th><th>Price</th></tr>
  <tr><td><a href="/p/1">Kettle</a></td>
      <td class="price">24.50</td></tr>
  <tr><td><a href="/p/2">Toaster</a></td>
      <td class="price"> 39.95 </td></tr>
  <tr class="sold-out"><td><a href="/p/3">Mixer</a></td>
      <td class="price">89.00</td></tr>
</table>
</body>
</html>
```

The predicate below enumerates the products that are not sold out.
It selects the table by its `id` and walks over its rows.  Each
further query starts from the row, so the name and price come from
the same row.  The header row has no `td` cells and is skipped
because these queries fail on it.

```prolog
:- use_module(library(sgml)).
:- use_module(library(xpath)).

available_product(File, Name, Price) :-
    load_html(File, DOM, []),
    xpath(DOM, //table(@id=products)/tr, Row),
    \+ xpath(Row, /self(@class='sold-out'), _),
    xpath(Row, td(1)/a(normalize_space), Name),
    xpath(Row, td(@class=price, number), Price).
```

The function `number` converts the text of the cell, ignoring the
white space around it:

```prolog
?- available_product('products.html', Name, Price).
Name = 'Kettle',
Price = 24.5 ;
Name = 'Toaster',
Price = 39.95 ;
false.
```

Use xpath_chk/3 if only the first match is needed.  `//` searches
the whole document:

```prolog
?- load_html('products.html', _DOM, []),
   xpath_chk(_DOM, //title(text), Title),
   findall(URL, xpath(_DOM, //a(@href), URL), URLs).
Title = 'Products',
URLs = ['/p/1', '/p/2', '/p/3'].
```
