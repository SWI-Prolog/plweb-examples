<!-- unapproved -->
# Replacing text with a regular expression

re_replace/4 replaces the first match.  The flag `g` replaces all
of them:

```prolog
?- re_replace("\\s+", " ", "too   many \t spaces", Text).
Text = "too many \t spaces".

?- re_replace("\\s+"/g, " ", "too   many \t spaces", Text).
Text = "too many spaces".
```

The replacement can refer to the groups of the match as `\N` or, for
named groups, `\name`.  Here we change dates from `DD/MM/YYYY` to the
ISO format `YYYY-MM-DD`:

```prolog
?- re_replace("(?<d>\\d\\d)/(?<m>\\d\\d)/(?<y>\\d{4})"/g,
              "\\y-\\m-\\d",
              "from 24/12/2026 to 02/01/2027",
              Text).
Text = "from 2026-12-24 to 2027-01-02".
```

re_split/3 splits a string at the matches.  Unlike split_string/4,
the result includes the separators, at the even positions:

```prolog
?- re_split("\\s*[,;]\\s*", "tea, coffee ;milk", Parts).
Parts = ["tea", ", ", "coffee", " ;", "milk"].
```
