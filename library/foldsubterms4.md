<!-- unapproved -->
# Collecting data from a document with foldsubterms/4

foldsubterms/4 walks over all subterms of a term and passes a state
along, as foldl/4 does for a list.  Where the predicate succeeds, it
updates the state and the walk does not descend into the subterm.
Where it fails, the walk descends.  Below, the state is a difference
list that collects the targets of all links in an HTML page, in
document order:

```
:- use_module(library(sgml)).
:- use_module(library(terms)).

page_links(DOM, Links) :-
    foldsubterms(link, DOM, Links, []).

link(element(a, Attributes, _), [Link|Links], Links) :-
    memberchk(href=Link, Attributes).
```

```
?- load_html(string("<ul><li><a href='a.html'>A</a></li>\c
                         <li><a name='x'>X</a></li>\c
                         <li><a href='b.html'>B</a></li></ul>"),
             _DOM, []),
   page_links(_DOM, Links).
Links = ['a.html', 'b.html'].
```

The `a` element without `href` makes link/3 fail, so the walk looks
inside it and finds nothing.  The state can be anything, for example
a count, an assoc or, as here, the open tail of a list.

To rewrite a term rather than collect from it, use mapsubterms/3, or
foldsubterms/5 to do both in one walk.
