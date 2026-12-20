# Writing unit tests

Tests are grouped in a unit between begin_tests/1 and end_tests/1.
Each test is a clause of `test/1` or `test/2`.  The second argument
states what the test expects, so the body does not need to check
its own result:

  - `Var =:= Expr`, `Var == Term`, ...: the body succeeds and the
    comparison holds.
  - `fail`: the body fails.
  - `error(Formal)`: the body raises `error(Formal, _)`.
  - `forall(Generator)`: run the test for each solution of
    Generator.

assertion/1 checks a condition inside a body and reports the goal
if it does not hold.  Checking the result using the second argument
of `test/2` results in cleaner failure messages and is thus preferred.
Use `assertion/1` for testing intermediate results.

```prolog
:- use_module(library(plunit)).

price_with_vat(Price, Rate, Total) :-
    must_be(nonneg, Price),
    Total is round(Price * (100 + Rate)) / 100.

:- begin_tests(prices).

test(vat, Total =:= 121) :-
    price_with_vat(100, 21, Total).
test(negative, error(type_error(nonneg, -1))) :-
    price_with_vat(-1, 21, _).
test(wrong_total, fail) :-
    price_with_vat(100, 21, 120).
test(rates, forall(member(Rate-Expected, [0-100, 9-109]))) :-
    price_with_vat(100, Rate, Total),
    assertion(Total =:= Expected).

:- end_tests(prices).
```

Compare numbers with `=:=`.  `==` also compares the type, and
whether the division returns an integer or a float depends on the
values:

```prolog
?- price_with_vat(100, 21, Total).
Total = 121.

?- price_with_vat(100, 5, Total).
Total = 105.

?- price_with_vat(99, 5, Total).
Total = 103.95.
```

run_tests/0 runs all units and prints the tests while they run,
followed by a summary.  Failed tests are reported with the file,
line, expected and actual value.  run_tests/1 runs a single unit or
test, e.g., `run_tests(prices:vat)`.

```prolog
?- run_tests.                     % unchecked
% All 4 (+1 sub-tests) tests passed in 0.012 seconds (0.011 cpu)
true.
```

Tests are often kept in a separate file with the extension `.plt`,
next to the file they test.  load_test_files/1 loads them.
