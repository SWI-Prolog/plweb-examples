<!-- unapproved -->
# Initialising a global variable

Global variables belong to a thread.  A directive such as the one
below sets the variable only in the thread that loads the file.
Other threads do not see it, for example HTTP server workers.  Nor
does a saved state, because the directive is not run when the state
starts.

```
:- nb_setval(limit, 10).            % do not do this

limit(L) :-
    nb_getval(limit, L).
```

```
?- limit(L).
L = 10.
?- thread_create(limit(_), _Id), thread_join(_Id, Status).
Status = exception(error(existence_error(variable, limit), context(system:nb_getval/2, _))).
```

Instead, create the variable the first time it is used in each thread.
Do this through the exception/3 hook.  Here we use the variable
`max_depth`:

```
:- multifile user:exception/3.

user:exception(undefined_global_variable, max_depth, retry) :-
    nb_setval(max_depth, 10).

max_depth(D) :-
    nb_getval(max_depth, D).
```

```
?- thread_create(max_depth(_), _Id), thread_join(_Id, Status).
Status = true.
```

If the value must be shared by all threads, a global variable is the
wrong tool.  Use flag/3, a dynamic predicate or library(settings).
