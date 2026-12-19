<!-- unapproved -->
# Base64 encoding of text

Base64 represents bytes using 64 safe characters, e.g., to embed
binary data in JSON or in a URL.  Text must first be turned into
bytes.  base64/2 uses one byte per character, so it cannot encode
characters above 255, and encodes characters 128..255 differently
from most other tools, which use UTF-8:

```wrong
?- base64("héllo", Encoded).
Encoded = 'aOlsbG8='.

?- base64("€ 10", Encoded).
ERROR: Cannot represent due to `encoding' (cannot represent text using encoding iso_latin_1)
```

base64_encoded/3 encodes text as UTF-8 by default:

```prolog
?- base64_encoded("héllo", Encoded, []).
Encoded = "aMOpbGxv".

?- base64_encoded("€ 10", Encoded, []),
   base64_encoded(Text, Encoded, []).
Encoded = "4oKsIDEw",
Text = "€ 10".
```

The standard alphabet uses `+` and `/`, which have a special meaning
in URLs.  The option `charset(url)` uses `-` and `_` instead, and
`padding(false)` drops the trailing `=` characters:

```prolog
?- base64_encoded("a??>", Standard, []),
   base64_encoded("a??>", URL,
                  [charset(url), padding(false)]).
Standard = "YT8/Pg==",
URL = "YT8_Pg".
```
