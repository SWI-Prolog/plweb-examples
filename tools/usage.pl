/*  Part of SWI-Prolog examples

    Copyright (C): 2026, SWI-Prolog Solutions b.v.
    SPDX-License-Identifier: 0BSD
*/

:- module(usage,
          [ usage/3                     % +PI, -Uses, +Options
          ]).
:- use_module(library(main)).
:- use_module(library(prolog_source)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(option)).
:- use_module(library(pairs)).
:- use_module(library(yall)).
:- use_module(library(aggregate)).

/** <module> Find real uses of a predicate in the corpus

Usage:

    swipl tools/usage.pl [--max=N] [--lines=N] [--defs] Name/Arity
    swipl tools/usage.pl [--max=N] [--lines=N] [--defs] Name//Arity

Name may be an operator that is not defined in the tools, e.g.,
`'#<==>/2'` (quoted for the shell).

Candidate files are found with grep in the corpus (see corpus.sh).
Each candidate is read with prolog_read_source_term/4, which handles
the operators and module of the file.  A *use* is a compound term
Name(A1, ..., An) anywhere in a clause, except the clause head.
Meta-calls (maplist(Name, ...)) are not found.

The output reports the number of files and uses, then a sample of the
clauses holding a use: at most two per file, spread over as many
projects as possible.
*/

:- initialization(main, main).

main(Argv) :-
    argv_options(Argv, [Spec], Options),
    spec_pi(Spec, PI),
    usage(PI, Uses, Options),
    report(PI, Uses, Options).

opt_type(max,    max,    nonneg).
opt_type(lines,  lines,  nonneg).
opt_type(defs,   defs,   boolean).
opt_type(corpus, corpus, file).

opt_help(max,    "Number of sample clauses to show (default 20)").
opt_help(lines,  "Show at most this many lines of a clause (default 12)").
opt_help(defs,   "Also count clauses that define Name/Arity").
opt_help(corpus, "File listing the corpus (default from corpus.sh)").
opt_help(help(usage), " [option ...] Name/Arity or Name//Arity").

%!  spec_pi(+Spec, -PI) is det.
%
%   Parse the command line argument.  If it is not a valid term, e.g.,
%   because Name is an operator defined by a library (`#=/2`), split
%   it at the last `/`.

spec_pi(Spec, PI) :-
    catch(term_string(PI, Spec), error(syntax_error(_),_), fail),
    pi_name_arity(PI, _, _),
    !.
spec_pi(Spec, Name/Arity) :-
    sub_atom(Spec, Before, _, After, /),
    sub_atom(Spec, _, After, 0, ArityText),
    atom_number(ArityText, Arity),
    integer(Arity),
    Before > 0,
    !,
    sub_atom(Spec, 0, Before, _, Name).
spec_pi(Spec, _) :-
    format(user_error, "Not a predicate indicator: ~w~n", [Spec]),
    halt(1).

pi_name_arity(Name/Arity, Name, Arity).
pi_name_arity(Name//Arity, Name, dcg(Arity)).

%!  usage(+PI, -Uses, +Options) is det.
%
%   Uses is a list of use(File, Line, ClauseText), one for each
%   clause that uses PI.

usage(PI, Uses, Options) :-
    pi_name_arity(PI, Name, Arity),
    corpus_file(Corpus, Options),
    candidates(Corpus, Name, Arity, Files),
    option(defs(Defs), Options, false),
    setup_call_cleanup(
        asserta(quiet, Ref),
        findall(Use,
                ( member(File, Files),
                  catch(file_use(File, Name, Arity, Defs, Use),
                        error(_,_), fail)
                ),
                Uses),
        erase(Ref)).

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

%!  candidates(+Corpus, +Name, +Arity, -Files) is det.
%
%   Files that contain Name followed by `(`, using grep.  If Arity is
%   0, Name must not be followed by `(` or a character of an
%   identifier.  If Name consists of symbol characters, it is
%   typically used as an operator: the file must contain Name, not
%   surrounded by other symbol characters.

candidates(Corpus, Name, Arity, Files) :-
    (   symbol_name(Name)
    ->  ere_escape(Name, Esc),
        Symbol = "-#$&*+./:<=>?@^~\\\\",
        format(string(Regex), "(^|[^~w])~w([^~w]|$)",
               [Symbol, Esc, Symbol])
    ;   Arity == 0
    ->  format(string(Regex), "(^|[^A-Za-z0-9_])~w([^A-Za-z0-9_(]|$)",
               [Name])
    ;   format(string(Regex), "(^|[^A-Za-z0-9_])~w\\(", [Name])
    ),
    setup_call_cleanup(
        process_create(path(sh),
                       [ '-c', 'tr "\\n" "\\0" < "$1" | xargs -0 grep -l -E -- "$2" || true',
                         sh, Corpus, Regex ],
                       [ stdout(pipe(Out)), stderr(null) ]),
        read_lines(Out, Files),
        close(Out)).

symbol_name(Name) :-
    atom_codes(Name, Codes),
    Codes \== [],
    forall(member(C, Codes), code_type(C, prolog_symbol)).

%   Escape the characters that are special in a POSIX extended
%   regular expression.

ere_escape(Name, Esc) :-
    atom_chars(Name, Chars),
    foldl(ere_escape_char, Chars, Parts, []),
    atomic_list_concat(Parts, Esc).

ere_escape_char(C) -->
    (   { sub_atom('.[](){}*+?|^$\\', _, 1, _, C) }
    ->  ['\\', C]
    ;   [C]
    ).

read_lines(In, Lines) :-
    read_line_to_string(In, Line),
    (   Line == end_of_file
    ->  Lines = []
    ;   Lines = [Line|Rest],
        read_lines(In, Rest)
    ).

:- dynamic quiet/0.
:- multifile user:message_hook/3.

% Reading arbitrary code prints many warnings (singletons, autoloading,
% encoding).  They are irrelevant here.
user:message_hook(_, Kind, _) :-
    usage:quiet,
    Kind \== informational.

%!  file_use(+File, +Name, +Arity, +Defs, -Use) is nondet.

file_use(File, Name, Arity, Defs, use(File, Line, Text)) :-
    read_file_to_string(File, Content, []),
    setup_call_cleanup(
        prolog_open_source(File, In),
        clause_use(In, Name, Arity, Defs, From, To),
        prolog_close_source(In)),
    Len is To-From,
    sub_string(Content, From, Len, _, Text),
    sub_string(Content, 0, From, _, Before),
    split_string(Before, "\n", "", BeforeLines),
    length(BeforeLines, Line).

%   Errors while reading a term (syntax errors, errors from term
%   expansion or directives in the file) skip the term.  If the read
%   did not advance, stop to avoid looping.  Other exceptions, such as
%   time_limit_exceeded and aborts, are not caught.

clause_use(In, Name, Arity, Defs, From, To) :-
    repeat,
      character_count(In, C0),
      catch(prolog_read_source_term(In, Term, _Expanded,
                                     [ subterm_positions(Pos),
                                       syntax_errors(quiet)
                                     ]),
            error(_,_), Failed = true),
      (   Failed == true
      ->  character_count(In, C1),
          (   C1 =:= C0
          ->  !, fail
          ;   fail
          )
      ;   Term == end_of_file
      ->  !, fail
      ;   nonvar(Pos),
          arg(1, Pos, From), arg(2, Pos, To),
          uses(Term, Name, Arity, Defs)
      ).

uses(Term, Name, Arity, Defs) :-
    (   Defs == false,
        defines(Term, Name, Arity)
    ->  fail
    ;   use(Term, Name, Arity)
    ),
    !.

%!  use(+Term, +Name, +Arity) is semidet.
%
%   Term uses Name/Arity.  For a non-terminal, Arity is dcg(N): it is
%   used with N arguments in a DCG body or as first argument of
%   phrase/2,3, and with N+2 arguments elsewhere.  If Arity is 0, Name
%   must appear as a goal: in a clause body or directive, possibly
%   inside control structures or meta-arguments of system predicates.

use(Term, Name, dcg(N)) :-
    !,
    (   dcg_context(Term, Body),
        sub_term(Sub, Body),
        compound(Sub),
        compound_name_arity(Sub, Name, N)
    ->  true
    ;   N2 is N+2,
        use(Term, Name, N2)
    ).
use(Term, Name, 0) :-
    !,
    clause_body(Term, Body),
    body_goal(Body, Goal),
    Goal == Name,
    !.
use(Term, Name, Arity) :-
    sub_term(Sub, Term),
    compound(Sub),
    compound_name_arity(Sub, Name, Arity),
    !.

clause_body((_ :- Body), Body).
clause_body((:- Body), Body).

body_goal(Body, _) :-
    var(Body),
    !,
    fail.
body_goal(_:Body, Goal) :-
    !,
    body_goal(Body, Goal).
body_goal(Body, Body).
body_goal(Body, Goal) :-
    compound(Body),
    predicate_property(system:Body, meta_predicate(Spec)),
    arg(I, Spec, M),
    meta_goal_arg(M),
    arg(I, Body, Arg),
    body_goal(Arg, Goal).

meta_goal_arg(M) :- integer(M), !.
meta_goal_arg(^).

dcg_context((_ --> Body), Body).
dcg_context(Term, Body) :-
    sub_term(Sub, Term),
    compound(Sub),
    (   Sub = phrase(Body, _)
    ;   Sub = phrase(Body, _, _)
    ;   Sub = phrase_from_file(Body, _)
    ;   Sub = phrase_from_file(Body, _, _)
    ).

defines((Head :- _), Name, Arity) :- !, head(Head, Name, Arity).
defines((Head --> _), Name, Arity) :- !,
    (   Arity = dcg(N) -> true ; N is Arity-2 ),
    head(Head, Name, N).
defines(Head, Name, Arity) :-
    (   Arity = dcg(N) -> A is N+2 ; A = Arity ),
    head(Head, Name, A).

% The head may be a variable, e.g., in `Head :- Body` generated by
% term expansion.  Do not unify it with Module:Head.
head(QHead, Name, Arity) :-
    strip_module(QHead, _, Head),
    (   compound(Head)
    ->  compound_name_arity(Head, Name, Arity)
    ;   atom(Head),
        Name = Head,
        Arity = 0
    ).


                 /*******************************
                 *            REPORT            *
                 *******************************/

report(PI, Uses, Options) :-
    option(max(Max), Options, 20),
    option(lines(MaxLines), Options, 12),
    length(Uses, NUses),
    findall(F, member(use(F,_,_), Uses), Fs0),
    sort(Fs0, Fs),
    length(Fs, NFiles),
    format("~q: used in ~D clauses in ~D files~n~n", [PI, NUses, NFiles]),
    sample(Uses, Max, Sample),
    forall(member(use(File, Line, Text), Sample),
           show_use(File, Line, Text, MaxLines)).

%!  sample(+Uses, +Max, -Sample) is det.
%
%   Select at most Max uses: round robin over projects, at most two
%   per file.  A project is approximated by the directory below the
%   corpus root that holds the file.

sample(Uses, Max, Sample) :-
    map_list_to_pairs(project, Uses, Pairs0),
    keysort(Pairs0, Pairs),
    group_pairs_by_key(Pairs, Groups),
    pairs_values(Groups, PerProject0),
    maplist(two_per_file, PerProject0, PerProject),
    round_robin(PerProject, All),
    (   length(Sample, Max), append(Sample, _, All)
    ->  true
    ;   Sample = All
    ).

project(use(File, _, _), Project) :-
    atomic_list_concat(Parts, /, File),
    (   append(_, [Dir, Sub|_], Parts),
        memberchk(Dir, [src, pack, 'GIT', prolog, site])
    ->  Project = Dir/Sub
    ;   file_directory_name(File, Project)
    ).

two_per_file(Uses, Selected) :-
    two_per_file_(Uses, [], Selected).

two_per_file_([], _, []).
two_per_file_([U|Us], Seen, Sel) :-
    U = use(F, _, _),
    aggregate_all(count, member(F, Seen), N),
    (   N < 2
    ->  Sel = [U|Rest]
    ;   Sel = Rest
    ),
    two_per_file_(Us, [F|Seen], Rest).

round_robin([], []) :- !.
round_robin(Lists, All) :-
    exclude(==([]), Lists, NonEmpty),
    (   NonEmpty == []
    ->  All = []
    ;   maplist([[H|T], H, T]>>true, NonEmpty, Heads, Tails),
        append(Heads, Rest, All),
        round_robin(Tails, Rest)
    ).

show_use(File, Line, Text, MaxLines) :-
    format("% ~w:~d~n", [File, Line]),
    split_string(Text, "\n", "", Lines),
    length(Lines, N),
    (   N > MaxLines
    ->  length(Show, MaxLines), append(Show, _, Lines),
        Omitted is N - MaxLines,
        forall(member(L, Show), format("~s~n", [L])),
        format("    % ... ~d more lines~n", [Omitted])
    ;   forall(member(L, Lines), format("~s~n", [L]))
    ),
    nl.
