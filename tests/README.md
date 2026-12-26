# Tests for gettext library

Just run the desired test script using the AutoIt interpreter.

* functional.au3 - script of the library's functional tests. Allows you to perform regression testing when making changes and to check compatibility with different versions of AutoIt. It makes sense to test by running it through both the x86 and x64 interpreters.
* syntax.au3 - script of the library's syntax tests. Allows you to automatically check the syntax of all source code files in the project. Requires a development kit with the Au3Check utility.

## Managing gettext artifacts for tests

(All paths are given relative to the repository's root directory.)

Extract strings for translation from the source code and create/update a .pot file using the xgettext utility:

```shell
xgettext -o "tests/locale/messages.pot" -L C --from-code=UTF-8 -k"_" -k"gettext" -k"ngettext:2,3" --package-name="Tests of gettext for AutoIt" "tests/functional.au3"
```

Create new .po files based on a .pot file using the msginit utility:

```shell
msginit -i "tests/locale/messages.pot" -o "tests/locale/ru/LC_MESSAGES/utf-8.po" -l ru_RU.UTF-8
msginit -i "tests/locale/messages.pot" -o "tests/locale/ru/LC_MESSAGES/cp1251.po" -l ru_RU.CP1251
msginit -i "tests/locale/messages.pot" -o "tests/locale/ru/LC_MESSAGES/cp866.po" -l ru_RU.CP866
```

The behavior of msginit on Windows regarding character encodings can be unpredictable, so you should manually verify--and, if necessary, correct--the encoding of the `.po` files.

Translate the strings within utf-8.po, cp1251.po and cp866.po files.

Update .po files based on a .pot file using the msgmerge utility if necessary:

```shell
msgmerge -U "tests/locale/ru/LC_MESSAGES/utf-8.po" --backup=off "tests/locale/messages.pot"
msgmerge -U "tests/locale/ru/LC_MESSAGES/cp1251.po" --backup=off "tests/locale/messages.pot"
msgmerge -U "tests/locale/ru/LC_MESSAGES/cp866.po" --backup=off "tests/locale/messages.pot"
```

Translate the added and updated strings within utf-8.po, cp1251.po and cp866.po files if necessary.

Compile new or updated  .po text files into .mo binary files using the msgfmt utility:

```shell
msgfmt "tests/locale/ru/LC_MESSAGES/utf-8.po" -o "tests/locale/ru/LC_MESSAGES/utf-8.mo"
msgfmt "tests/locale/ru/LC_MESSAGES/cp1251.po" -o "tests/locale/ru/LC_MESSAGES/cp1251.mo"
msgfmt "tests/locale/ru/LC_MESSAGES/cp866.po" -o "tests/locale/ru/LC_MESSAGES/cp866.mo"
```
