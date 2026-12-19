<!-- unapproved -->
# Keeping a log of Prolog terms in a file

A file of Prolog terms is a simple way to store records.  Appending a
record writes it quoted and followed by a full stop, so it can be read
back.  read_file_to_terms/3 reads all records.  The file does not
exist until the first record is written.

```prolog
:- use_module(library(readutil)).

append_record(File, Record) :-
    setup_call_cleanup(
        open(File, append, Out, [encoding(utf8)]),
        write_term(Out, Record,
                   [quoted(true), fullstop(true), nl(true)]),
        close(Out)).

file_records(File, Records) :-
    (   exists_file(File)
    ->  read_file_to_terms(File, Records, [encoding(utf8)])
    ;   Records = []
    ).
```

```prolog
?- file_records('orders.log', Records).
Records = [].

?- append_record('orders.log', order('Ann Smith', "tea", 2)),
   append_record('orders.log', order('Bob', "coffee", 1)),
   file_records('orders.log', Records).
Records = [order('Ann Smith', "tea", 2), order('Bob', "coffee", 1)].
```

Without `quoted(true)` the quotes are lost and the record no longer
reads as the same term.  Here the file is unreadable, as `Ann Smith`
is not valid syntax:

```wrong
append_unquoted(File, Record) :-
    setup_call_cleanup(
        open(File, append, Out),
        format(Out, "~w.~n", [Record]),
        close(Out)).
```

```wrong
?- append_unquoted('bad.log', order('Ann Smith', "tea", 2)),
   catch(file_records('bad.log', _),
         error(syntax_error(Error), _),
         true).
Error = operator_expected.
```
