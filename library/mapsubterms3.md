<!-- unapproved -->
# Rewriting an HTML document with mapsubterms/3

load_html/3 and load_xml/3 return a document as a nested term.
mapsubterms/3 rewrites such a term at any depth: where the mapping
predicate succeeds it replaces the subterm, elsewhere it descends into
the term.  Below, all links in a page are made absolute by rewriting
every `href=URL` attribute:

```
:- use_module(library(sgml)).
:- use_module(library(terms)).
:- use_module(library(uri)).

absolute_links(Base, DOM0, DOM) :-
    mapsubterms(absolute_link(Base), DOM0, DOM).

absolute_link(Base, href=URL0, href=URL) :-
    uri_resolve(URL0, Base, URL).
```

```
?- load_html(string("<p>See <a href='/about'>about</a>.</p>"),
             DOM0, []),
   absolute_links('https://example.org/', DOM0, DOM).
DOM0 = [element(p, [], ['See ', element(a, [href='/about'], [about]), '.'])],
DOM = [element(p, [], ['See ', element(a, [href='https://example.org/about'], [about]), '.'])].
```

Only the attribute is replaced.  The rest of the document, including
the elements around it, is copied unchanged.  absolute_link/3 fails
for every other subterm, so mapsubterms/3 descends into it.  When it
succeeds, mapsubterms/3 does not descend into the result.

To collect information from a term rather than rewrite it, use
foldsubterms/4.
