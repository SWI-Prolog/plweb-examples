<!-- unapproved -->
# Loading and querying RDF data

library(semweb/rdf11) stores RDF triples and queries them with
rdf/3.  rdf_load/2 loads a file; library(semweb/turtle) adds support
for the Turtle format.  Use rdf11, not the older
library(semweb/rdf_db): rdf11 represents literals in a more natural
way and converts typed literals such as numbers to Prolog values.

Given `books.ttl`:

```text
@prefix ex:  <http://example.org/> .
@prefix dcterms: <http://purl.org/dc/terms/> .
@prefix xsd: <http://www.w3.org/2001/XMLSchema#> .

ex:art_of_prolog
    dcterms:title "The Art of Prolog"@en ;
    dcterms:date "1986"^^xsd:gYear ;
    ex:pages 427 ;
    dcterms:creator ex:sterling, ex:shapiro .

ex:craft_of_prolog
    dcterms:title "The Craft of Prolog"@en ;
    ex:pages 387 ;
    dcterms:creator ex:okeefe .
```

```prolog
:- use_module(library(semweb/rdf11)).
:- use_module(library(semweb/turtle)).
:- use_module(library(semweb/rdf_portray)).

:- rdf_register_prefix(ex, 'http://example.org/').
```

```prolog
?- rdf_load('books.ttl', [graph(books), silent(true)]).
true.
```

In queries, IRIs can be written as `Prefix:Local`.
library(semweb/rdf_portray) makes the toplevel print them that way
too.  Strings with a
language tag are `String@Lang` and other literals `Value^^Type`:

```prolog
?- rdf(Book, dcterms:title, Title@en).
Book = ex:art_of_prolog,
Title = "The Art of Prolog" ;
Book = ex:craft_of_prolog,
Title = "The Craft of Prolog".

?- rdf(ex:art_of_prolog, dcterms:creator, Author).
Author = ex:sterling ;
Author = ex:shapiro.
```

Typed literals hold Prolog values, but the object is still the
`Value^^Type` term.  Write the comparison in `{}` to apply it to the
value:

```wrong
?- rdf(Book, ex:pages, Pages), Pages > 400.
ERROR: Arithmetic: `xsd:integer/0' is not a function
```

```prolog
?- rdf(Book, ex:pages, Pages), {Pages > 400}.
Book = ex:art_of_prolog,
Pages = 427^^xsd:integer ;
false.
```

rdf_assert/4 adds a triple to a graph.  Numbers and strings are
converted to typed literals:

```prolog
?- rdf_assert(ex:craft_of_prolog, ex:year, 1990, books),
   rdf(ex:craft_of_prolog, ex:year, Year).
Year = 1990^^xsd:integer.
```
