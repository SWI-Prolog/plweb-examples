<!-- unapproved -->
<!-- review: in the current version, the order of results in a tabled call is the order in which the results were added to the table.  Anyway, the ordering adds little to the argument -->
# Transitive closure over a cyclic relation

The most common use of tabling is computing the transitive closure of a
relation that may contain cycles, such as dependencies between files.
Without the table/1 declaration, `depends_on/2` below loops forever on
the cycle between `parser.pl` and `lexer.pl`.  With tabling, the
left-recursive definition is the natural and efficient one.

```
:- table depends_on/2.

depends_on(File, Dep) :-
    uses(File, Dep).
depends_on(File, Dep) :-
    depends_on(File, Mid),
    uses(Mid, Dep).

uses('main.pl',   'parser.pl').
uses('main.pl',   'utils.pl').
uses('parser.pl', 'lexer.pl').
uses('lexer.pl',  'parser.pl').
uses('lexer.pl',  'utils.pl').
```

The order in which answers are returned from a table is not defined,
so we collect and sort them.

```
?- setof(Dep, depends_on('main.pl', Dep), Deps).
Deps = ['lexer.pl', 'parser.pl', 'utils.pl'].

?- setof(File, depends_on(File, 'utils.pl'), Files).
Files = ['lexer.pl', 'main.pl', 'parser.pl'].
```

A file is part of a cycle if it depends on itself:

```
?- setof(F, depends_on(F, F), Cyclic).
Cyclic = ['lexer.pl', 'parser.pl'].
```
