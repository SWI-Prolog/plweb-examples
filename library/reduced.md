<!-- unapproved -->
# Skipping most duplicates in large data with reduced/3

`reduced(Witness, Goal, Options)` is like distinct/2, but it limits
the size of its table of witnesses it has seen.  If the table gets
too large, reduced/3 drops it and starts a new one.  So it may return
a duplicate, but its memory use is bounded.  Use it if duplicates are
allowed but costly to process, and the goal has so many distinct
solutions that distinct/2 would need too much memory.

A typical case is processing RDF triples.  Below, cited_paper/1
returns each cited paper, so the expensive work for a paper is not
repeated for every triple that cites it.

Given `papers.ttl`:

```text
@prefix ex: <http://example.org/> .

ex:doc1 ex:cites ex:paperA, ex:paperB .
ex:doc2 ex:cites ex:paperA .
ex:doc3 ex:cites ex:paperA, ex:paperB .
ex:doc4 ex:cites ex:paperC .
```

```
:- use_module(library(semweb/rdf_db)).
:- use_module(library(semweb/turtle)).
:- use_module(library(solution_sequences)).

:- rdf_register_prefix(ex, 'http://example.org/').

cited_paper(Paper) :-
    reduced(Paper, rdf(_, ex:cites, Paper), []).
```

```
?- rdf_load('papers.ttl', [silent(true)]).
true.
?- aggregate_all(count, rdf(_, ex:cites, _), Triples).
Triples = 6.
?- aggregate_all(count, cited_paper(_), Papers).
Papers = 3.
```

By default the table holds 10,000 answers; the option
`size_limit(N)` changes this, and `node_limit(N)` limits the memory
the table uses.  With `size_limit(1)` the table holds only the last
paper, so reduced/3 only skips a paper that is cited twice in a row
(`paperA`, by `doc2` and `doc3`):

```
?- aggregate_all(count,
                 reduced(P, rdf(_, ex:cites, P),
                         [size_limit(1)]),
                 Papers).
Papers = 5.
```

reduced/3 works best when duplicates come close together, as the
triples about one subject do.  `reduced(Goal)` uses the whole goal as
witness, like distinct/1.
