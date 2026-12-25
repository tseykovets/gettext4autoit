#include <gettext.au3>

#include <MsgBoxConstants.au3>

AutoItSetOption("MustDeclareVars", 1) ; All variables must be pre-declared

Example()

Func Example()
	; The path to the gettext libraries directory
	Local $sLibDir = @ScriptDir & "\..\bin"
	If @AutoItX64 Then
		; Libraries for x64
		$sLibDir &= "\x64"
	Else
		; Libraries for x86
		$sLibDir &= "\x86"
	EndIf
	; Configure basic gettext system parameters
	_gettext_Conf($sLibDir)

	; Initialize the gettext system for localization to the current system language
	_gettext_Init()
	; Show localized message; the equivalent alias of the _gettext_Gettext() function is used
	MsgBox($MB_ICONINFORMATION, _("Message"), _("Hello, World!"))
	; Initialize the gettext system for localization into Russian (Russia)
	_gettext_Init(1049) ; A hexadecimal value is also allowed - 0x419
	; Show localized message; the equivalent alias of the _gettext_Gettext() function is used
	MsgBox($MB_ICONINFORMATION, _("Message"), _("Hello, World!"))

	; Deinitialize gettext system at the end of work
	_gettext_Deinit()
EndFunc   ;==>Example
