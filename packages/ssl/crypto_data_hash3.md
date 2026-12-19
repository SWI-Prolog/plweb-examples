<!-- unapproved -->
# Computing a SHA-256 hash or HMAC

crypto_data_hash/3 computes a cryptographic hash of text and returns
it as an atom of hexadecimal digits, the form other tools print.  The
default algorithm is SHA-256.  Text is hashed as UTF-8.

```prolog
?- crypto_data_hash("hello", Hash, []).
Hash = '2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824'.

?- crypto_data_hash("hello", Hash, [algorithm(sha1)]).
Hash = aaf4c61ddcc5e8a2dabede0f3b482cd9aea9434d.
```

With the option `hmac(Key)` the result is a keyed hash (HMAC).  Web
services use this to sign messages, e.g., webhooks: the receiver
computes the HMAC of the message with the shared secret and compares
it with the signature that came with the message.

```prolog
:- use_module(library(crypto)).

valid_signature(Message, Secret, Signature) :-
    crypto_data_hash(Message, Expected,
                     [algorithm(sha256), hmac(Secret)]),
    Expected == Signature.
```

`$Signature` refers to the value of `Signature` from the previous
query:

```prolog
?- crypto_data_hash("{\"event\":\"push\"}", Signature,
                    [algorithm(sha256), hmac("secret")]).
Signature = '4a73af2e548d77ce1b343cd10dbbba9bb8f7995a28a583fd8600ec28d4ae2e0b'.

?- valid_signature("{\"event\":\"push\"}", "secret",
                   $Signature).
Signature = '4a73af2e548d77ce1b343cd10dbbba9bb8f7995a28a583fd8600ec28d4ae2e0b'.

?- valid_signature("{\"event\":\"pull\"}", "secret",
                   $Signature).
false.
```

crypto_file_hash/3 hashes the content of a file.  hex_bytes/2
converts between the hexadecimal notation and a list of bytes.

Given `hello.txt`:

```text
hello
```

```prolog
?- crypto_file_hash('hello.txt', Hash, []),
   hex_bytes(Hash, _Bytes),
   length(_Bytes, Length).
Hash = '5891b5b522d5df086d0ff0b110fbd9d21bb4fc7163af34d08286a2e846f6be03',
Length = 32.
```
