# gettext for AutoIt

This [AutoIt](https://www.autoitscript.com/site/) UDF library provides bindings for GNU libintl - the runtime library from the [GNU gettext](https://www.gnu.org/software/gettext/) package, which is used for internationalization and localisation (i18n / l10n).

## Usage

First, include the necessary runtime DLLs from the gettext package with your application. The binding library requires two DLLs:

* libintl-8.dll
* libiconv-2.dll

For more details, please refer to the README.md file in the /bin directory.

Note that these gettext libraries are distributed under the terms of the LGPL licenses.

You must ensure that you use the DLLs corresponding to the bitness of your application. Alternatively, you can include different sets of libraries by branching your AutoIt script code based on the value of the `@AutoItX64` macro.

Second, include the gettext.au3 binding library in your project:

```
#include <gettext.au3>
```

or

```
#include "gettext.au3"
```

Third, use gettext for AutoIt as follows:

1. Call the `_gettext_Conf()` function for basic configuration.
2. Call the `_gettext_Init()` function to initialize the gettext system.
3. Wrap all strings that require localization in calls to `_gettext_Gettext()` (for symple strings) or `_gettext_NGettext()` (for strings with plural forms). To enable the automatic extraction of strings for translation using the xgettext utility, it is recommended to use the aliases `_()`, `gettext()`, and `ngettext()` instead of calling these functions directly.
4. Call the `_gettext_Deinit()` function at the end of your application's execution to deinitialize the gettext system.

Calling `_gettext_Init()` without any parameters will automatically initialize localization based on the current system locale. In many cases, this is sufficient.

If you need to allow users to set the application's language independently of the system language, you will need to implement a mechanism for selecting the localization language and then call `_gettext_Init()` again with the appropriate parameters to reinitialize the gettext system.

The /examples directory contains files demonstrating how to use each of the functions in the bindings library, while the /demo directory contains a sample project for a full-fledged application. This demo project showcases a more complex implementation of gettext for AutoIt, including a description of the localization workflow and support for user-defined language settings.

## Compatibility and testing

Information about versions and tested compatibility is available at the beginning of the source code files in comments.

If you plan to use gettext UDF with a version of AutoIt whose compatibility with the library is unknown, you can use the automatic functional tests in the /tests folder to check compatibility.
