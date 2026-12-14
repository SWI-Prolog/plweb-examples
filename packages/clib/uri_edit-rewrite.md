<!-- unapproved -->
# Rewriting parts of a URL

Use uri_edit/3 to change some components of a URL and keep the
others.  New `search` parameters replace parameters with the same name.
Write the list as `=(List)` to replace the whole query.  Use a
variable to remove a component.

```
?- uri_edit(search([page=2]),
            'https://example.com/list?sort=date&page=1', URL).
URL = 'https://example.com/list?sort=date&page=2'.
?- uri_edit(search(=([page=2])),
            'https://example.com/list?sort=date&page=1', URL).
URL = 'https://example.com/list?page=2'.
?- uri_edit([scheme(https), port(_)],
            'http://example.com:8080/a?b=1#top', URL).
URL = 'https://example.com/a?b=1#top'.
?- uri_edit([search(=([])), fragment(_)],
            'https://example.com/doc?x=1#sec2', URL).
URL = 'https://example.com/doc'.
```

Changing the host and giving an absolute path maps a URL to another
service.  This example turns a GitHub repository URL into the URL of a
zip archive of one of its tags:

```
?- uri_edit([host('codeload.github.com'),
             path('/SWI-Prolog/swipl-devel/zip/V9.2.0')],
            'https://github.com/SWI-Prolog/swipl-devel.git',
            URL).
URL = 'https://codeload.github.com/SWI-Prolog/swipl-devel/zip/V9.2.0'.
```
