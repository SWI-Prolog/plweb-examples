# SWI-Prolog examples

This directory provides examples for the SWI-Prolog built-in predicates
as well as the library. Examples are [PlDoc](https://www.swi-prolog.org/pldoc/doc_for?object=section(%27packages/pldoc.html%27))
([markdown](https://www.markdownguide.org/basic-syntax/)) files with the
following properties:

  - The file extension is `.md`.

  - The file name can be the predicate name, optionally followed by
    the arity, e.g., `append3.md` or `halt.md`.  Without an arity
    it associates to a predicate with the same name, regardless of
    the arity.  An example identified this way is the _primary_
    example, is displayed as first and always visible.

  - They optionally have a title.  The title is identified using
    a level-1 markdown title, as below.  It must be first.

    ```
    # Using append/3 for splitting lists
    ```

  - Examples can have subsections using level-2 or level-3
    section headers.

  - Code blocks are supposed to contain either valid program snippets
    or queries, surrounded by markdown code markup for
    [fenced code blocks](https://www.markdownguide.org/extended-syntax/#fenced-code-blocks),
    i.e. three backticks or three tildes. Queries are identified
    through the presence of `?-` e.g., ``?- member(X, [1,2,3]).``.
    If the next term looks like an answer is is ignored for indexing.
    Code blocks are cross-referenced and used to bind the example to
    predicates.

  - Markdown text is analysed for _predicate indicators_, linking the
    example to the referenced predicates.

Examples are ordered according to the list below. Further versions may
use more advanced ordering.

  1. file name
  2. reference in the title
  3. appearing as query
  4. called in some code block
  5. reference in the running text.

[TODO.md](TODO.md) lists libraries for which examples are wanted.

## Style guide

  - Keep examples short
  - Do not try to document the predicate as the documentation is already
    present.
  - Show answers exactly as the toplevel prints them with the default
    settings, including `true.`, `false.` and the `;` between
    alternatives.  The checker (below) verifies this.
  - Avoid answers that depend on the environment: absolute paths, time,
    thread ids, platform.  If that is impossible, end the query with
    `% unchecked`.
  - Anonymous dicts use the tag `#`: `#{a:1}` rather than `_{a:1}`, and
    `dict_pairs(Dict, #, Pairs)` to create one.  Put a space between a
    symbol character and `#{`: `a: #{b:1}`, not `a:#{b:1}`, which
    reads `:#` as a single atom and is a syntax error.
  - Mark code that shows a mistake to avoid, a pitfall or surprising
    behaviour with ```` ```wrong ````.  The website shows such blocks
    with a red border.  They are checked like other blocks, so a
    query in a `wrong` block must still show the real answer.  Keep the
    right way in a separate, normal block.
  - Keep lines of programs and queries at most 64 characters: the
    website shows examples in a narrow column.  The checker reports
    longer lines.  Answers are not checked, as the toplevel decides
    their layout.
  - Do not use findall/3 over member/2 to transform or filter a list.
    It copies the elements, which is slow and loses variable bindings
    and constraints.  Use maplist/2.., include/3, exclude/3 or
    foldl/4.  If the data is a collection, write it as facts; then
    findall/3 is fine.
  - To collect, count or check solutions, follow the table in
    usage/collecting-solutions.md.  In short: aggregate_all/3 to
    count or sum (not findall/3 followed by length/2); distinct/2,
    or findall/3 and sort/2, for distinct solutions; limit/2,
    order_by/2 and call_nth/2 from library(solution_sequences) for
    the first, ordered or numbered solutions; setof/3 and bagof/3
    only if you want grouping or failure when there are no
    solutions; `\+ \+ Goal` or once/1 to test for a solution (not
    findall/3 and a test for `[]`); forall/2 rather than
    `\+ (Goal, \+ Test)`.
  - Name a relation after its arguments, in their order:
    `aged_names(Age, Names)`, not `names_aged(Age, Names)`.
  - To test membership of a fixed set, define facts (`level(warning).`,
    `level(error).`) rather than `memberchk(X, [warning, error])`.  This
    is faster and names the set.
  - When using lambdas, import library(apply) and library(yall)
    explicitly.  The lambda is then compiled; otherwise it is copied
    and interpreted on every call, which is several times slower and
    treats variables shared with the clause differently.  Declare
    variables of the clause that are used in the lambda body as free:
    `{Min}/[X]>>(X >= Min)`.  The code then behaves the same in both
    cases.
  - Clear tables with abolish_table_subgoals/1.  abolish_all_tables/0
    is only acceptable in small, isolated programs.
  - For lists of numbers use the arithmetic predicates, e.g.,
    max_list/2 and sum_list/2, rather than predicates based on the
    standard order of terms such as max_member/2.  SWI-Prolog orders
    mixed integers and floats differently than ISO.
  - In the text, write operator predicates in backquotes, e.g.
    `` `@=</2` ``, to get a link.  Link to other pages of the
    SWI-Prolog website with a site-relative URL in angle brackets, e.g.,
    `[incremental tabling](</pldoc/man?section=tabling-incremental>)`.
    Links to other sites are absolute URLs.

## Checking examples

`tools/check_examples.pl` runs each example file as one session of a
fresh toplevel (`swipl -f none`) on a pseudo terminal, so the answers
are exactly what a user sees.  It requires xpce; without a display, set
`SDL_VIDEODRIVER=dummy`.

    swipl tools/check_examples.pl [--verbose] file.md ...

`make check-examples` checks all examples and sets
`SDL_VIDEODRIVER` if there is no display.  Use `FILES="..."` to
check selected files and `VERBOSE=1` to also report passing queries.

The rules:

  - A code block with no language or with `prolog` that holds a line
    starting with `?-` is a query block.  Any other such block is a
    program block.  All program blocks of a file are loaded, in order,
    before the first query.  Loading must not print messages.  If an
    example needs two different programs, use two files.
  - A query starts at `?-` and ends at the first line ending in `.`.
    The lines that follow, up to the next query, are the expected
    answer, including output printed by the query.  White space is
    normalised and the context lines of errors (`ERROR: In:`,
    `ERROR:   [10] ...`) are ignored.  Variables printed as `_`
    followed by digits, such as `_123`, match any such variable.
  - A ```` ```wrong ```` block is treated as a normal block: its
    program is loaded and its queries are checked.
  - A ```` ```text ```` block is shown, but not run.  If the last line
    before it ends in a colon and names a file in backquotes, e.g.
    ``Given `app.conf`:``, the block is written to that file before
    the session starts, so queries can read it.
  - A query whose last line ends in `% unchecked` is run, but its
    answer is not compared.

## Review

Examples that are not written by hand, e.g., generated with the tools
below or by a language model, start with the line

    <!-- unapproved -->

The website shows these examples marked as *not yet reviewed*, with a
link to edit them on GitHub, and lists them at
https://www.swi-prolog.org/examples/review.  To approve an example,
check it and remove this line.  The site hides the line; GitHub does
not show it either, as it is an HTML comment.

If an example needs more work, keep the marker and add a review note,
an HTML comment starting with `review:`.  A note may span several
lines and a file may have several notes:

    <!-- unapproved -->
    <!-- review: use a real world data source rather than
         a toy list -->

Notes are not shown with the example and are not part of the text API.
They are listed with the example at /examples/review.  Whoever reworks
the example removes the notes it addresses, but keeps the marker: only
the reviewer approves.

## Tools for writing examples

The other tools help to write examples from real code.  They use a
list of Prolog files, the *corpus*, which `tools/corpus.sh` builds from
the directories on your machine that hold Prolog code.

  - `tools/corpus.sh [dir ...]` builds the corpus list.
  - `swipl tools/targets.pl [--missing] Target ...` lists the predicates
    exported by a library (`library(lists)`), file or directory, ranked
    by how many corpus files use them, with the number of examples that
    exist.
  - `swipl tools/usage.pl Name/Arity` shows real uses of a predicate in
    the corpus.
  - `swipl tools/overlap.pl file.md ...` reports code lines of an example
    that occur literally in the corpus.  Examples must show a pattern
    in newly written code, not copy existing code.

## License

The examples and tools are available under the [BSD Zero Clause
License](LICENSE) (0BSD): you may copy them into your own code without
any obligation, not even attribution.  By contributing an example you
agree that it is distributed under this license.

## Future

This is a first prototype.  Some ideas:

  - Get examples from a [Discourse](https://swi-prolog.discourse.group/)
    _Category_ rather than git?
  - Embed SWISH, similar to [LPN with SWISH](https://lpn.swi-prolog.org)
  - Show/highlight the fragment of an example that refers to the predicate.
  - Use HTML coloring of the code fragments with linking.
