<!-- unapproved -->
# Reading data from an XML file

load_xml/3 parses an XML file into a list of
`element(Name, Attributes, Content)` terms.  By default, the white
space used to indent the file is kept as text.  The option
`space(remove)` removes text that is only white space, which is
usually what you want for data files.

Given `books.xml`:

```text
<?xml version="1.0" encoding="UTF-8"?>
<catalog>
  <book year="1986">
    <title>The Art of Prolog</title>
    <author>Leon Sterling</author>
    <author>Ehud Shapiro</author>
  </book>
  <book year="1990">
    <title>The Craft of Prolog</title>
    <author>Richard O'Keefe</author>
  </book>
</catalog>
```

```prolog
?- load_xml('books.xml', [element(catalog, _, [First|_])],
            []).
First = '\n  '.

?- load_xml('books.xml', [element(catalog, _, [_Book|_])],
            [space(remove)]),
   _Book = element(Name, Attributes, _).
Name = book,
Attributes = [year='1986'].
```

library(xpath) extracts the data.  Attribute values are atoms;
`@year(integer)` converts the value to an integer.  Multiple elements
with the same name are collected with findall/3:

```prolog
:- use_module(library(sgml)).
:- use_module(library(xpath)).

book(File, Title, Year, Authors) :-
    load_xml(File, DOM, [space(remove)]),
    xpath(DOM, //book, Book),
    xpath(Book, /self(@year(integer)), Year),
    xpath(Book, title(text), Title),
    findall(Author, xpath(Book, author(text), Author), Authors).
```

```prolog
?- book('books.xml', Title, Year, Authors).
Title = 'The Art of Prolog',
Year = 1986,
Authors = ['Leon Sterling', 'Ehud Shapiro'] ;
Title = 'The Craft of Prolog',
Year = 1990,
Authors = ['Richard O\'Keefe'] ;
false.
```

xpath/3 conditions only test equality.  Any other term is taken as a
path below the element, which does not exist, so the query below
silently fails:

```wrong
?- load_xml('books.xml', _DOM, [space(remove)]),
   xpath(_DOM, //book(@year(integer) > 1987)/title(text),
         Title).
false.
```

Compare in Prolog instead:

```prolog
?- book('books.xml', Title, Year, _),
   Year > 1987.
Title = 'The Craft of Prolog',
Year = 1990 ;
false.
```
