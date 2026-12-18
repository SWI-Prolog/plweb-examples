/*  Part of SWI-Prolog examples

    Copyright (C): 2026, SWI-Prolog Solutions b.v.
    SPDX-License-Identifier: 0BSD
*/

:- module(check_examples,
          [ check_example/1,            % +File
            check_example/2             % +File, -Result
          ]).
:- use_module(library(pce)).
:- use_module(library(main)).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(option)).
:- use_module(library(dcg/basics), [eos//0]).
:- use_module(library(pcre), [re_replace/4]).
:- use_module(example_md).


/** <module> Check example files by running them in a real toplevel

Usage:

    swipl tools/check_examples.pl [--timeout=Sec] [--verbose] File.md ...

Each file is run as ONE session of a fresh `swipl -f none` that talks
to a pseudo terminal (xpce class `process`), in an empty temporary
directory.  So the answers are exactly what a user sees at the
terminal, using the default settings.

  - A fenced block without info string or with `prolog` is a *query
    block* if it has a line starting with `?-`, otherwise a *program
    block*.  The program blocks, in order, form `example.pl`, which is
    loaded before the first query.  Loading must be silent.
  - A ```text block whose preceding non-blank line names a file in
    backquotes and ends with a colon, e.g. "Given `app.conf`:", is
    written to that file.  Other blocks with an info string are
    ignored.
  - A query starts at a line `?-` and ends at the first line that
    ends in `.`.  The lines up to the next query or the end of the
    block are the expected answer, including output the query
    prints.  `;` is sent while the toplevel asks for more answers.
  - Answers are compared after normalising white space.  The context
    lines of an error (`ERROR: In:`, `ERROR:   [N] ...`) are ignored.
  - Variables printed as `_` followed by digits, such as `_123`, are
    equal: the number differs between runs.
  - A query whose last line ends in `% unchecked` is run, but its
    answer is not compared (time, thread ids, external files, ...).

The toplevel marks its prompt and the output of a query with OSC 133
escape sequences (A: prompt, B: input, C: output, D: done).  The
answer is the text between C and D.  The toplevel sends ESC[?2004l
(bracketed paste off) when it waits for the user's action on an answer
with alternatives.

Without a display, run with `SDL_VIDEODRIVER=dummy`.  The exit status
is 0 if all files pass.
*/

:- initialization(main, main).

main(Argv) :-
    argv_options(Argv, Files, Options),
    (   Files == []
    ->  argv_usage(debug)
    ;   true
    ),
    foldl(check_file(Options), Files, 0, Failed),
    length(Files, N),
    (   N > 1
    ->  Passed is N-Failed,
        format("~D passed, ~D failed~n", [Passed, Failed])
    ;   true
    ),
    (   Failed == 0 -> halt(0) ; halt(1) ).

opt_type(timeout, timeout, number).
opt_type(verbose, verbose, boolean).
opt_type(v,       verbose, boolean).

opt_help(timeout, "Maximum time per query in seconds (default 20)").
opt_help(verbose, "Also report queries that pass").
opt_help(help(usage), " [option ...] file.md ...").

check_file(Options, File, F0, F) :-
    catch(check_example(File, Result, Options), E,
          ( message_to_string(E, Msg),
            Result = fail([error(Msg)])
          )),
    report(File, Result, Options),
    (   Result = pass(_) -> F = F0 ; F is F0+1 ).

message_to_string(E, Msg) :-
    '$messages':translate_message(E, Lines, []),
    !,
    with_output_to(string(Msg),
                   print_message_lines(current_output, '', Lines)).
message_to_string(E, Msg) :-
    term_string(E, Msg).

report(File, Result, Options) :-
    Result =.. [Status, Lines],
    (   Status == pass -> Label = 'PASS' ; Label = 'FAIL' ),
    format("~w ~w~n", [Label, File]),
    forall(( member(L, Lines), show(L, Options) ),
           report_line(L)).

show(ok(_), Options) :- !, option(verbose(true), Options).
show(_, _).

report_line(ok(Q))           => format("  OK   ?- ~s~n", [Q]).
report_line(skip(Q))         => format("  SKIP ?- ~s~n", [Q]).
report_line(diff(Q, Exp, Got)) =>
    format("  DIFF ?- ~s~n    expected: ~s~n    got:      ~s~n",
           [Q, Exp, Got]).
report_line(timeout(Q))      => format("  TIMEOUT ?- ~s~n", [Q]).
report_line(load(Text))      => format("  LOAD MESSAGES:~n~s~n", [Text]).
report_line(no_queries)      => format("  no queries~n").
report_line(error(Msg))      => format("  ERROR: ~w~n", [Msg]).
report_line(width(Line))     =>
    string_length(Line, Len),
    max_code_width(Max),
    format("  WIDTH ~d > ~d: ~s~n", [Len, Max, Line]).


%!  check_example(+File) is semidet.
%!  check_example(+File, -Result) is det.
%
%   Check an example file.  Result is pass(Lines) or fail(Lines),
%   where Lines describes the outcome per query.

check_example(File) :-
    check_example(File, Result),
    report(File, Result, [verbose(true)]),
    Result = pass(_).

check_example(File, Result) :-
    check_example(File, Result, []).

check_example(File, Result, Options) :-
    read_file_to_string(File, Text, [encoding(utf8)]),
    parse_example(Text, Program, Queries, DataFiles),
    long_lines(Text, Wide),
    (   Queries == []
    ->  Lines0 = [no_queries]
    ;   setup_call_cleanup(
            make_session_dir(Dir),
            run_example(Dir, Program, Queries, DataFiles, Lines0, Options),
            delete_directory_and_contents(Dir))
    ),
    append(Wide, Lines0, Lines),
    (   member(L, Lines), failure(L)
    ->  Result = fail(Lines)
    ;   Result = pass(Lines)
    ).

%!  long_lines(+Text, -Wide) is det.
%
%   Wide is a list width(Line) for each line of a program or query in
%   the Markdown Text that is longer than max_code_width/1.  The website
%   shows examples in a narrow column.  Answers and `text` blocks are
%   not checked: the toplevel decides the layout of answers.

max_code_width(64).

long_lines(Text, Wide) :-
    max_code_width(Max),
    split_string(Text, "\n", "", Lines),
    phrase(code_lines(Code), Lines),
    findall(width(Line),
            ( member(Line, Code),
              string_length(Line, Len),
              Len > Max
            ),
            Wide).

%   code_lines(-Code)// processes the Markdown lines and collects the
%   lines of program and query blocks, without the answers.

code_lines(Code) -->
    [Line],
    { fence_open(Line, Info) },
    !,
    block(Block),
    { (   Info == "text"
      ->  Code0 = []
      ;   member(L, Block), string_concat("?-", _, L)
      ->  query_block_code(Block, Code0)
      ;   Code0 = Block
      ),
      append(Code0, Code1, Code)
    },
    code_lines(Code1).
code_lines(Code) -->
    [_],
    !,
    code_lines(Code).
code_lines([]) -->
    [].

block([]) -->
    [Line],
    { fence_close(Line) },
    !.
block([H|T]) -->
    [H],
    !,
    block(T).
block([]) -->
    [].

fence_open(Line, Info) :-
    (   string_concat("```", Info0, Line)
    ;   string_concat("~~~", Info0, Line)
    ),
    !,
    split_string(Info0, "", " \t`~", [Info]).

fence_close(Line) :-
    split_string(Line, "", " \t", [L]),
    (   L == "```"
    ;   L == "~~~"
    ),
    !.

%   In a block with queries, the code lines are the lines from ?- up to
%   the line that ends the query.

query_block_code([], []).
query_block_code([H|T0], Code) :-
    string_concat("?-", _, H),
    !,
    query_rest([H|T0], Code, Code1, T1),
    query_block_code(T1, Code1).
query_block_code([_|T], Code) :-
    query_block_code(T, Code).

query_rest([H|T], [H|Code], Code, T) :-
    query_end(H),
    !.
query_rest([H|T0], [H|Code0], Code, T) :-
    !,
    query_rest(T0, Code0, Code, T).
query_rest([], Code, Code, []).

query_end(Line) :-
    split_string(Line, "", " \t", [L0]),
    (   sub_string(L0, B, _, _, "%")
    ->  sub_string(L0, 0, B, _, L1),
        split_string(L1, "", " \t", [L])
    ;   L = L0
    ),
    string_concat(_, ".", L).

failure(diff(_,_,_)).
failure(timeout(_)).
failure(load(_)).
failure(error(_)).
failure(width(_)).

make_session_dir(Dir) :-
    tmp_file(example, Dir),
    make_directory(Dir).


                 /*******************************
                 *          RUN SESSION         *
                 *******************************/

:- dynamic
    chunk/2.                            % Process, String

run_example(Dir, Program, Queries, DataFiles, Lines, Options) :-
    forall(member(File-Content, DataFiles),
           write_session_file(Dir, File, Content)),
    (   Program == []
    ->  Args = []
    ;   atomic_list_concat(Program, '\n', ProgramText),
        write_session_file(Dir, 'example.pl', ProgramText),
        Args = ['example.pl']
    ),
    setup_call_cleanup(
        start_toplevel(Dir, Args, P),
        run_queries(P, Queries, Lines, Options),
        stop_toplevel(P)).

write_session_file(Dir, File, Content) :-
    directory_file_path(Dir, File, Path),
    file_directory_name(Path, FileDir),
    make_directory_path(FileDir),
    setup_call_cleanup(
        open(Path, write, Out, [encoding(utf8)]),
        write(Out, Content),
        close(Out)).

start_toplevel(Dir, Args, P) :-
    current_prolog_flag(executable, Exe),
    Term =.. [ process, Exe, '--no-pce', '-f', none,
               '-g', 'set_prolog_flag(color_term,false)' % also omits the banner
             | Args
             ],
    new(P, Term),
    send(P, use_tty, @on),
    send(P, record_separator, @nil),    % deliver output as it arrives
    send(P, directory, Dir),
    send(P, input_message,
         message(@prolog, collect, P, @arg1)),
    send(P, open).

stop_toplevel(P) :-
    ignore(send(P, format, 'halt.\n')),
    dispatch_for(0.1),
    ignore(send(P, kill)),
    retractall(chunk(P, _)),
    free(P).

collect(P, String) :-
    get(String, value, Text),
    assertz(chunk(P, Text)).

output(P, Text) :-
    findall(S, chunk(P, S), Strings),
    atomics_to_string(Strings, Text).

run_queries(P, Queries, Lines, Options) :-
    option(timeout(Timeout), Options, 20),
    (   wait_output(P, 0, Timeout, ready, Text)
    ->  sub_string(Text, PromptAt, _, _, "\e]133;A"),
        !,
        sub_string(Text, 0, PromptAt, _, LoadOutput0),
        clean(LoadOutput0, LoadOutput),
        (   normalize_space(string(""), LoadOutput)
        ->  Lines = QLines
        ;   Lines = [load(LoadOutput)|QLines]
        ),
        string_length(Text, Start),
        run_queries(Queries, P, Start, Timeout, QLines)
    ;   output(P, Text),
        clean(Text, Clean),
        Lines = [error(startup(Clean))]
    ).

run_queries([], _, _, _, []).
run_queries([query(Q, Expected, Check)|Queries], P, Start, Timeout,
            [Line|Lines]) :-
    send(P, format, '%s\n', Q),
    (   wait_output(P, Start, Timeout, done, Text)
    ->  string_length(Text, End),
        sub_string(Text, Start, _, 0, New),
        answer(New, Got),
        compare_answer(Check, Q, Expected, Got, Line),
        run_queries(Queries, P, End, Timeout, Lines)
    ;   Line = timeout(Q),
        Lines = []
    ).

compare_answer(false, Q, _, _, skip(Q)) :- !.
compare_answer(true, Q, Expected, Got, Line) :-
    normalise(Expected, E),
    split_string(Got, "\n", "", GotLines),
    normalise(GotLines, G),
    (   E == G
    ->  Line = ok(Q)
    ;   Line = diff(Q, E, G)
    ).

%!  wait_output(+P, +Start, +Timeout, +What, -Text) is semidet.
%
%   Dispatch events until the output after Start shows What:
%
%     - ready: the toplevel shows its first prompt
%     - done: the query is complete and the toplevel shows a new
%       prompt.  Sends `;` while it asks for more answers.

wait_output(P, Start, Timeout, What, Text) :-
    get_time(T0),
    Deadline is T0+Timeout,
    nb_setval(more_sent_at, -1),
    repeat,
      ignore(send(@display, dispatch)),
      output(P, Text),
      sub_string(Text, Start, _, 0, New),
      (   complete(What, New)
      ->  !
      ;   get_status(P, Status), Status \== running
      ->  !, fail
      ;   get_time(Now), Now > Deadline
      ->  !, fail
      ;   What == done,
          string_concat(_, "\e[?2004l", New),
          string_length(Text, Len),
          nb_getval(more_sent_at, Sent),
          Sent \== Len
      ->  nb_setval(more_sent_at, Len),
          send(P, format, ';'),
          fail
      ;   fail
      ).

get_status(P, Status) :-
    get(P, status, Status).

complete(ready, Text) :-
    sub_string(Text, _, _, _, "\e]133;B").
complete(done, Text) :-
    sub_string(Text, D, _, _, "\e]133;D"),
    sub_string(Text, B, _, _, "\e]133;B"),
    B > D,
    !.

dispatch_for(Time) :-
    get_time(T0),
    repeat,
      ignore(send(@display, dispatch)),
      get_time(Now),
      Now-T0 > Time,
    !.

%!  answer(+Output, -Answer) is det.
%
%   Extract the text between the OSC 133 C and D markers.

answer(Output, Answer) :-
    sub_string(Output, C, CL, _, "\e]133;C"),
    !,
    CE is C+CL,
    sub_string(Output, CE, _, 0, AfterC),
    (   sub_string(AfterC, D, _, _, "\e]133;D")
    ->  sub_string(AfterC, 0, D, _, Raw)
    ;   Raw = AfterC
    ),
    clean(Raw, Answer).
answer(Output, Answer) :-
    clean(Output, Answer).

%!  clean(+Raw, -Text) is det.
%
%   Remove terminal escape sequences, carriage returns and backspaces.

clean(Raw, Text) :-
    string_codes(Raw, Codes),
    phrase(clean(CleanCodes), Codes),
    string_codes(Text, CleanCodes).

clean([]) --> eos, !.
clean(Cs) --> [0'\e, 0'[], !, csi, clean(Cs).
clean(Cs) --> [0'\e, 0']], !, osc, clean(Cs).
clean(Cs) --> [0'\e, _], !, clean(Cs).
clean(Cs) --> [0'\r], !, clean(Cs).
clean(Cs) --> [0'\b], !, clean(Cs).
clean([C|Cs]) --> [C], clean(Cs).

csi --> [C], { between(0'@, 0'~, C) }, !.
csi --> [_], !, csi.
csi --> [].

osc --> [7], !.
osc --> [0'\e, 0'\\], !.
osc --> [_], !, osc.
osc --> [].


%!  normalise(+Lines, -Text) is det.
%
%   Join Lines, dropping the context lines of errors, and normalise
%   white space.

normalise(Lines, Text) :-
    exclude(error_context, Lines, Keep),
    atomic_list_concat(Keep, ' ', Text0),
    normalize_space(string(Text1), Text0),
    re_replace("(?<![\\w])_[0-9]+"/g, "_", Text1, Text).

error_context(Line) :-
    string_concat("ERROR:", Rest0, Line),
    normalize_space(string(Rest), Rest0),
    (   Rest == ""
    ;   string_concat("In:", _, Rest)
    ;   string_concat("Note: some frames", _, Rest)
    ;   string_concat("[", R1, Rest),
        sub_string(R1, B, _, _, "]"),
        sub_string(R1, 0, B, _, Num),
        number_string(_, Num)
    ),
    !.
