<!-- unapproved -->
# Updating an array: copy, setarg/3 or nb_setarg/3

A compound term can serve as an array: arg/3 reads an element in
constant time.  There are three ways to change an element.

**Copy.**  Create a new term with one argument replaced.  This is
pure: the old array remains valid.  But it costs time and memory in
proportion to the size of the array:

```
:- use_module(library(apply)).
:- use_module(library(lists)).

array_set(I, Array0, Value, Array) :-
    compound_name_arguments(Array0, Name, Args0),
    nth1(I, Args0, _, Rest),
    nth1(I, Args, Value, Rest),
    compound_name_arguments(Array, Name, Args).
```

```
?- A0 = a(x, y, z),
   array_set(2, A0, new, A).
A0 = a(x, y, z),
A = a(x, new, z).
```

**setarg/3.**  Change the term in place in constant time.  Backtracking
undoes the change, so the updates must be made in a recursive loop.
The sieve of Eratosthenes below marks multiples of primes with `x`;
the arguments that remain unbound are primes:

```
primes(N, Primes) :-
    functor(Sieve, sieve, N),
    sieve(2, Sieve, N),
    numlist(2, N, Candidates),
    include(unmarked(Sieve), Candidates, Primes).

sieve(I, _, N) :-
    I*I > N,
    !.
sieve(I, Sieve, N) :-
    (   unmarked(Sieve, I)
    ->  J is I*I,
        mark(J, I, Sieve, N)
    ;   true
    ),
    I1 is I+1,
    sieve(I1, Sieve, N).

mark(J, _, _, N) :-
    J > N,
    !.
mark(J, Step, Sieve, N) :-
    setarg(J, Sieve, x),
    J1 is J+Step,
    mark(J1, Step, Sieve, N).

unmarked(Sieve, I) :-
    arg(I, Sieve, Mark),
    var(Mark).
```

```
?- primes(20, Primes).
Primes = [2, 3, 5, 7, 11, 13, 17, 19].
```

**nb_setarg/3.**  Change the term in place in a way that survives
backtracking.  The updates can then be made in a failure-driven loop
such as forall/2, which enumerates the multiples with between/3:

```
primes_nb(N, Primes) :-
    functor(Sieve, sieve, N),
    forall(multiple(Sieve, N, J),
           nb_setarg(J, Sieve, x)),
    numlist(2, N, Candidates),
    include(unmarked(Sieve), Candidates, Primes).

multiple(Sieve, N, J) :-
    Last is truncate(sqrt(N)),
    between(2, Last, I),
    unmarked(Sieve, I),
    Max is N//I,
    between(I, Max, K),
    J is I*K.
```

```
?- primes_nb(20, Primes).
Primes = [2, 3, 5, 7, 11, 13, 17, 19].
```

With setarg/3 in this loop, forall/2 undoes every mark:

```wrong
primes_setarg(N, Primes) :-
    functor(Sieve, sieve, N),
    forall(multiple(Sieve, N, J),
           setarg(J, Sieve, x)),
    numlist(2, N, Candidates),
    include(unmarked(Sieve), Candidates, Primes).
```

```wrong
?- primes_setarg(10, Primes).
Primes = [2, 3, 4, 5, 6, 7, 8, 9, 10].
```

nb_setarg/3 copies the new value, as nb_setval/2 does; that is cheap
for an atom such as `x`.  Copying the whole term for every mark would
make the sieve very slow for a large N.  Because the array is a term
created by the call, all versions are reentrant and thread-safe.
