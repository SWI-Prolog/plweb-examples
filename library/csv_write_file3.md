<!-- unapproved -->
# Writing a CSV file

csv_write_file/3 writes a list of row terms.  Fields that contain
the separator, a quote or a newline are quoted, and quotes inside a
field are doubled, so the file can be read back by spreadsheets and
by csv_read_file/3.  Lines end in a carriage return and a newline,
as the CSV standard (RFC 4180) demands.

```prolog
:- use_module(library(csv)).

save_notes(File) :-
    csv_write_file(File,
                   [ row(name, note),
                     row('Ann', "says \"hi\", twice"),
                     row('Bob', 3.5)
                   ]).
```

```prolog
?- save_notes('notes.csv'),
   read_file_to_string('notes.csv', Text, []).
Text = "name,note\r\nAnn,\"says \"\"hi\"\", twice\"\r\nBob,3.5\r\n".

?- csv_read_file('notes.csv', Rows).
Rows = [row(name, note), row('Ann', 'says "hi", twice'),
        row('Bob', 3.5)].
```

Use csv_write_stream/3 to write to an open stream, e.g., to standard
output or to an HTTP reply.
