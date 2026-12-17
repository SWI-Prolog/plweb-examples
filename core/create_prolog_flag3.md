<!-- unapproved -->
# A setting of your application as a Prolog flag

Prolog flags are not only for the system: create_prolog_flag/3 adds
your own.  A flag has a type, so it cannot be set to a value your
code does not handle.  Here a flag selects the output format of a
report:

```
:- create_prolog_flag(report_format, text,
                      [ type(oneof([text, json])),
                        keep(true)
                      ]).

report(Total) :-
    current_prolog_flag(report_format, Format),
    report(Format, Total).

report(text, Total) :-
    format("Total: ~w~n", [Total]).
report(json, Total) :-
    format("{\"total\": ~w}~n", [Total]).
```

```
?- report(10).
Total: 10
true.
?- set_prolog_flag(report_format, json), report(10).
{"total": 10}
true.
?- set_prolog_flag(report_format, xml).
ERROR: Domain error: `oneof([text,json])' expected, found `xml'
```

The option `keep(true)` keeps a value that was set before the file is
loaded, for example on the command line:

```text
swipl -Dreport_format=json report.pl
```

## Flags and threads

A new thread starts with the flags of the thread that created it.
When a thread sets a flag, only that thread sees the change.  The
report below runs in a new thread, which inherits `json`.  It sets
the flag back to `text`, but the main thread keeps `json`:

```
?- set_prolog_flag(report_format, json),
   thread_create(( report(10),
                   set_prolog_flag(report_format, text)
                 ), _Id),
   thread_join(_Id),
   current_prolog_flag(report_format, Format).
{"total": 10}
Format = json.
```

This makes flags a good choice for configuration that a thread may
change for itself.  The value of a flag must be ground.  For
settings that need documentation or are saved to a file, use
library(settings).
