<!-- unapproved -->
# Choosing where to keep data

Prolog offers many places to keep data that changes.  They differ in
whether backtracking undoes a change, which threads see the data, and
whether the data is copied.  Pick the first row that matches your
task:

| Task                                        | Use                      |
|---------------------------------------------|--------------------------|
| State of a computation                      | arguments: [state as arguments](</examples/usage/state-as-arguments>) |
| Context for deeply nested calls or hooks    | b_setval/2               |
| A value of one call that survives backtracking | nb_setarg/3 on a local term |
| A set or map of terms of one call that survives backtracking | trie_new/1, trie_insert/2,3 |
| The position in a generator, to resume later | an engine: engine_next/2 |
| A value of a thread that survives backtracking | nb_setval/2           |
| A counter shared by all threads             | flag/3                   |
| State shared by threads, updated by requests | an engine: engine_post/3 |
| A setting, typed and inherited by threads   | create_prolog_flag/3     |
| A documented setting, saved in a file       | library(settings)        |
| Facts shared by all threads                 | dynamic/1                |
| Update several shared facts at once         | transaction/1            |
| Facts private to a thread                   | thread_local/1           |
| Facts that survive a restart                | library(persistency)     |
| Remember results of a computation           | table/1                  |

The places differ as follows:

| Place               | Undone on backtracking | Seen by           | Copied |
|---------------------|------------------------|-------------------|--------|
| Argument            | yes                    | the computation   | no     |
| b_setval/2          | yes                    | the thread        | no     |
| setarg/3            | yes                    | holders of the term | no   |
| nb_setarg/3         | no                     | holders of the term | yes  |
| Trie                | no                     | holders of the handle | yes |
| Engine              | no                     | holders of the handle | yes |
| nb_setval/2         | no                     | the thread        | yes    |
| flag/3              | no                     | all threads       | holds only atomic values |
| Prolog flag         | no                     | the thread and threads it creates later | yes |
| dynamic/1           | no                     | all threads       | yes    |
| thread_local/1      | no                     | the thread        | yes    |

The examples below use this program:

```
:- dynamic item/1.
```

## Prefer arguments

Data passed as arguments needs no declarations and no cleanup, and
code that uses it is reentrant and thread-safe.  Use the other places
when arguments do not work: when the data must survive backtracking,
must be seen by code that you do not call directly, or must be shared
between threads or with later queries.

## Copying

Except for b_setval/2 and setarg/3, storing a term makes a copy.
Copying costs time in proportion to the size of the term, and the
copy has fresh variables: later bindings are not seen.

```wrong
?- assertz(item(point(X))), X = 1, item(P).
X = 1,
P = point(_).
```

```
?- b_setval(item, point(X)), X = 1, b_getval(item, P).
X = 1,
P = point(1).
```

## Data of one call: a local term or a trie

If a value must survive backtracking but belongs to a single call,
keep it in a term created by that call: a term updated with
nb_setarg/3 or a trie created with trie_new/1.  Unlike a global
variable or a dynamic predicate, this is reentrant and thread-safe
without further work.  See
[best solution so far](</examples/core/nb_setarg3>) and
[a set of seen terms](</examples/core/trie_insert2>).

## State inside an engine

An engine runs a goal on its own stacks.  Its state lives in the
variables of that goal, which loops over requests (engine_post/3) or
yields solutions one at a time (engine_next/2).  The caller's
backtracking does not affect it, and threads that use the engine are
served one at a time.  See
[an object with state](</examples/core/engine_post3>) and
[comparing two generators](</examples/core/engine_next2>).

## Global variables and flags belong to a thread

A global variable set with b_setval/2 or nb_setval/2 exists only in
the thread that set it.  A new thread starts without global
variables, but it inherits the Prolog flags of its creator.  See
[initialising a global variable](</examples/core/nb_setval-initialise>).
Data that all threads must see belongs in a dynamic predicate or, for
a counter, in flag/3.

## Shared facts need atomic updates

A dynamic predicate is shared by all threads.  An update that
consists of several steps, such as retract/1 followed by assertz/1,
can interleave with the same update in another thread.  Use flag/3
for counters and transaction/1 or with_mutex/2 for other updates.
