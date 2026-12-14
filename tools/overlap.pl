/*  Part of SWI-Prolog examples

    Copyright (C): 2026, SWI-Prolog Solutions b.v.
    SPDX-License-Identifier: 0BSD
*/

:- module(overlap,
          [ overlap/3                   % +ExampleFile, -Hits, +Options
          ]).
:- use_module(library(main)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(option)).
:- use_module(example_md).

/** <module> Find code in examples that is copied from the corpus

Usage:

    swipl tools/overlap.pl [--min=N] File.md ...

Examples must teach a pattern in newly written code; they must not
copy code from the corpus, which comes under many licences.  This
tool takes every line of the program and query blocks of the given
examples that, without leading and trailing white space, is at least
`--min` (default 35) characters long, and searches for it literally in
the corpus.  Lines that load a library are ignored.

For each line found it prints the line, the number of corpus files
holding it and a few of those files.  A hit is not necessarily a
problem: a predicate head or a call template is generic.  Several
consecutive lines from the same file are.

The exit status is 1 if any line was found.
*/

:- initialization(main, main).

main(Argv) :-
    argv_options(Argv, Files, Options),
    foldl(check(Options), Files, 0, Hits),
    (   Hits == 0 -> halt(0) ; halt(1) ).

opt_type(min,    min,    nonneg).
opt_type(corpus, corpus, file).

opt_help(min,    "Minimum length of a line to search for (default 35)").
opt_help(corpus, "File listing the corpus (default from corpus.sh)").
opt_help(help(usage), " [option ...] File.md ...").

check(Options, File, N0, N) :-
    overlap(File, Hits, Options),
    length(Hits, Count),
    N is N0+Count,
    (   Hits == []
    ->  format("OK   ~w~n", [File])
    ;   format("HITS ~w~n", [File]),
        forall(member(hit(Line, Where), Hits),
               report_hit(Line, Where))
    ).

report_hit(Line, Where) :-
    length(Where, N),
    format("  ~s~n    in ~D corpus files, e.g.~n", [Line, N]),
    forall(( nth1(I, Where, F), I =< 3 ),
           format("      ~w~n", [F])).

%!  overlap(+File, -Hits, +Options) is det.
%
%   Hits is a list hit(Line, CorpusFiles).

overlap(File, Hits, Options) :-
    option(min(Min), Options, 35),
    read_file_to_string(File, Text, [encoding(utf8)]),
    parse_example(Text, Program, Queries, _),
    findall(Q, member(query(Q, _, _), Queries), QTexts),
    append(Program, QTexts, Blocks),
    findall(L,
            ( member(B, Blocks),
              split_string(B, "\n", " \t", Ls),
              member(L, Ls),
              string_length(L, Len), Len >= Min,
              \+ sub_string(L, 0, _, _, ":- use_module(")
            ),
            Lines0),
    sort(Lines0, Lines),
    corpus_file(Corpus, Options),
    convlist(line_hit(Corpus), Lines, Hits).

line_hit(Corpus, Line, hit(Line, Files)) :-
    setup_call_cleanup(
        process_create(path(sh),
                       [ '-c', 'tr "\\n" "\\0" < "$1" | xargs -0 grep -l -F -- "$2" || true',
                         sh, Corpus, Line ],
                       [ stdout(pipe(Out)), stderr(null) ]),
        read_lines(Out, Files),
        close(Out)),
    Files \== [].

read_lines(In, Lines) :-
    read_line_to_string(In, Line),
    (   Line == end_of_file
    ->  Lines = []
    ;   Lines = [Line|Rest],
        read_lines(In, Rest)
    ).

corpus_file(Corpus, Options) :-
    option(corpus(Corpus), Options),
    !.
corpus_file(Corpus, _) :-
    getenv('EXAMPLES_CORPUS', Corpus),
    !.
corpus_file(Corpus, _) :-
    expand_file_name('~/.cache/swipl-examples/corpus.txt', [Corpus]),
    (   exists_file(Corpus)
    ->  true
    ;   format(user_error, "No corpus: run tools/corpus.sh~n", []),
        halt(1)
    ).
