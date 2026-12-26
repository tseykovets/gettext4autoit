# Demo of gettext for AutoIt

A project demonstrating the use of [gettext for AutoIt](https://github.com/tseykovets/gettext4autoit).

(All paths are given relative to the repository's root directory.)

## Tools

* [AutoIt](https://www.autoitscript.com/site/) (version 3.3.18.0 was used during development and debugging)
* [gettext and iconv for Windows](https://mlocati.github.io/articles/gettext-iconv-windows.html) (gettext 1.0 and iconv 1.19 was used during development and debugging)
* [Poedit](https://poedit.com/) for easier work with translation files (optional)

## Dependencies

* gettext.au3 library of user defined functions (UDF), which should be located in the root directory.
* 32-bit and 64-bit builds of the libintl-8.dll and libiconv-2.dll libraries from the gettext and iconv for Windows, which should be located in the \bin directory. They should be taken from the shared gettext builds.

## Workflow

Extract strings for translation from the source code and create/update a .pot file using the xgettext utility. For example, in UTF-8  encoding::

```shell
xgettext -o "demo/locale/messages.pot" -L C --from-code=UTF-8 -k"_" -k"gettext" -k"ngettext:2,3" --package-name="Demo of gettext for AutoIt" "demo/main.au3"
```

The directory structure for the .pot file must already exist.

The behavior of msginit on Windows regarding character encodings can be unpredictable, so you should manually verify--and, if necessary, correct--the encoding of the `.po` files.

If the translation file does not yet exist in the project, create a new .po file based on a .pot file using the msginit utility. For example, for Russian (Russia) in UTF-8  encoding:

```shell
msginit -i "demo/locale/messages.pot" -o "demo/locale/ru/LC_MESSAGES/messages.po" -l ru_RU.UTF-8
```

The directory structure for the .po file must already exist.

In the \demo\locale\locale.ini file, specify the mapping between locale identifiers and gettext locale subdirectories. For example, for Russian (Russia):

```
1049=ru
```

Or the same thing in hexadecimal representation:

```
0x419=ru
```

If a translation file already exists in the project, update a .po file based on a .pot file using the msgmerge utility. For example, for Russian:

```shell
msgmerge -U "demo/locale/ru/LC_MESSAGES/messages.po" --backup=off "demo/locale/messages.pot"
```

Translate the strings within a .po file. You can do this directly or by using specialized tools, such as Poedit.

Compile a new or updated  .po text file into a .mo binary file using the msgfmt utility. For example, for Russian:

```shell
msgfmt "demo/locale/ru/LC_MESSAGES/messages.po" -o "demo/locale/ru/LC_MESSAGES/messages.mo"
```

Compile the AutoIt source code into an x86 or x64 executable, or run it using the x86 or x64 interpreter.

To facilitate and automate the described tasks (especially when dealing with multiple languages), you can use Poedit, as well as create additional build scripts.

## distribution

The project must be distributed along with the libintl-8.dll and libiconv-2.dll libraries of the required bitness and a `locale` directory containing the translations. Within the `locale` directory, it is sufficient to include the `locale.ini` file and the binary .mo translation files.
