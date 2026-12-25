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

	; Prompt for user input; the equivalent alias of the _gettext_Gettext() function is used
	Local $sInput = InputBox(_("How many coins?"), _("Enter an integer:"))
	If @error Then
		; Deinitialize gettext system at the end of work
		_gettext_Deinit()
		Exit
	EndIf
	; Convert the input string to an integer
	Local $iCoins = Int($sInput)
	; Show localized message; equivalent aliases of the _gettext_Gettext() and _gettext_NGettext() functions are used
	MsgBox($MB_ICONINFORMATION, _("Message"), StringFormat(ngettext( _
		"You have %i coin.", _
		"You have %i coins.", _
		$iCoins), $iCoins))

	; Deinitialize gettext system at the end of work
	_gettext_Deinit()
EndFunc   ;==>Example
