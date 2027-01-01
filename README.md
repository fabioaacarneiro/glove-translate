# Glove Translate

The offline translator of Glove OS: Glove Code shows the documentation of the language servers
(on the mouse, in the completion list, in the help of the parameters) in Portuguese or Spanish
with it, on this computer and without the internet, with
[Bergamot](https://github.com/browsermt/bergamot-translator), the engine of the translations
of Firefox. Firefox is not needed.

`glove-translate <folder>` loads the model of the folder (`model.bin`, `lex.bin`,
`vocab.spm`) once, prints `ready`, and then answers each line of the standard input with its
translation on one line (a line break inside a paragraph is written `\n`, a backslash `\\`).

The models are the ones of Firefox (English to Portuguese, English to Spanish; 36 MB each),
downloaded by Glove Code from the server of Mozilla when the option is turned on, and checked
by their SHA-256.

## Build and package

```sh
sh build.sh                  # build/app/glove-translate (needs cmake, g++, git)
sh packaging/deb.sh          # pacotes/glove-translate_<version>_amd64.deb
```

A `v*` tag builds, installs, translates one sentence and publishes the `.deb` on the release.

Mozilla Public License 2.0, as Bergamot (Marian: MIT).
