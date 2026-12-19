<!-- unapproved -->
# Command line options for a script

argv_options/3 splits the command line arguments into positional
arguments and options.  If the module defines opt_type/3, each option
has a type: values are converted and checked, short and long names
are supported, and boolean options accept `--no-name`.  opt_help/2
and opt_meta/2 provide the text of the usage message.

```prolog
:- use_module(library(main)).

opt_type(port,    port,    between(1, 65535)).
opt_type(p,       port,    between(1, 65535)).
opt_type(verbose, verbose, boolean).
opt_type(v,       verbose, boolean).
opt_type(format,  format,  oneof([text, json])).

opt_help(port,    "Port to listen on").
opt_help(verbose, "Print progress messages").
opt_help(format,  "Output format").
opt_help(help(usage), " [option ...] file ...").

opt_meta(port, 'PORT').

main(Argv) :-
    argv_options(Argv, Files, Options),
    option(port(Port), Options, 8080),
    format("Serving ~w on port ~w~n", [Files, Port]).
```

```prolog
?- argv_options(['--port=80', '-v', 'a.txt', 'b.txt'],
                Files, Options).
Files = ['a.txt', 'b.txt'],
Options = [port(80), verbose(true)].

?- argv_options(['-p', '99', '--no-verbose', '--format=json'],
                Files, Options).
Files = [],
Options = [port(99), verbose(false), format(json)].

?- main(['data.csv']).
Serving [data.csv] on port 8080
true.
```

An invalid value prints an error and halts the program, here
because 0 is not a valid port.  argv_options/4 with an empty list
of parse options raises the error instead:

```prolog
?- argv_options(['--port=0'], Files, Options, []).
ERROR: Option --port=0 requires a number 1..65535 (found 0)
```

argv_usage/1 prints the usage message.  It is also printed for
`-h`, `-?` and `--help`, after which the program halts.  The first
line names the program, here a script `serve.pl`:

```prolog
?- argv_usage(debug).             % unchecked
Usage:  swipl serve.pl [option ...] file ...

Options:
-h, -?, --help             Show this help message and exit
-p PORT, --port=PORT       Port to listen on
-v, --verbose              Print progress messages
--format={text,json}       Output format
true.
```

To make a script, add the directive below to the file.  It calls
main/0 from library(main), which calls main/1 with the command
line arguments and halts when main/1 is done:

```text
:- initialization(main, main).
```
