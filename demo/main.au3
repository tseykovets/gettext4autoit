; Copyright (c) 2026 Nikita Tseykovets <tseikovets@rambler.ru>
; SPDX-License-Identifier: MIT

#include <Array.au3>
#include <GuiComboBoxEx.au3>
#include <GuiConstants.au3>
#include <APILocaleConstants.au3>
#include <WinAPILocale.au3>

#include "..\gettext.au3"

Global $g_sConfig = @ScriptDir & "\config.ini"
Global $g_sCurrentLocale = IniRead($g_sConfig, "settings", "locale", 1033)
Global $g_aLocales = GettextLocales($g_sCurrentLocale)

Main()

Func Main()
	Local $sGettextLibDir = @ScriptDir & "\..\bin\"
	If @AutoItX64 Then
		$sGettextLibDir &= "x64"
	Else
		$sGettextLibDir &= "x86"
	EndIf
	_gettext_conf($sGettextLibDir)
	_gettext_Init($g_sCurrentLocale)
	GUI()
	_gettext_Deinit()
EndFunc   ;==>Main

; Creates a GUI
Func GUI()
	GUICreate(_("Demo of gettext for AutoIt"), 600, 300)
	Local $iLanguages = UBound($g_aLocales)
	GUICtrlCreateEdit(StringFormat(ngettext( _
		"%i localization language is available.", _
		"%i localization languages are available.", _
		$iLanguages), $iLanguages), _
		10, 10, 580, 20, BitOR($GUI_SS_DEFAULT_EDIT, $ES_READONLY, $WS_TABSTOP))
	GUICtrlCreateLabel(_("&Language"), 10, 40, 400, 20)
	Local $idComboLanguage = GUICtrlCreateCombo("", 10, 65, 400, 225)
	Local $sLanguages = _ArrayToString($g_aLocales, "|", 0, Default, "|", 1)
	Local $iCurrentLanguage = _ArraySearch($g_aLocales, $g_sCurrentLocale, 0)
Local $sCurrentLanguage = ($iCurrentLanguage < 0) ? "" : $g_aLocales[$iCurrentLanguage][1]
	GUICtrlSetData($idComboLanguage, $sLanguages, $sCurrentLanguage)
	Local $hComboLanguage = GUICtrlGetHandle($idComboLanguage)
	Local $idButtonRestart = GUICtrlCreateButton(_("&Restart"), 420, 40, 80, 25)
	Local $idButtonExit = GUICtrlCreateButton(_("&Exit"), 510, 40, 80, 25)
	GUISetState(@SW_SHOW)

	While True
		Switch GUIGetMsg()
			Case $idComboLanguage
				IniWrite($g_sConfig, "settings", "locale", _
					$g_aLocales[_GUICtrlComboBoxEx_GetCurSel($hComboLanguage)][0])
			Case $idButtonRestart
				If @AutoItExe = @ScriptFullPath Then
					Run('"' & @AutoItExe & '"')
				Else
					Run('"' & @AutoItExe & '" "' & @ScriptFullPath & '"')
				EndIf
				ExitLoop
			Case $GUI_EVENT_CLOSE, $idButtonExit
				ExitLoop
		EndSwitch
	WEnd
EndFunc   ;==>GUI

; #FUNCTION# ====================================================================================================================
; Name ..........: GettextLocales
; Description ...: Returns a 2D array of LCIDs and their corresponding locale names.
; Syntax ........: GettextLocales ( [$iOutputLCID [, $iDefaultLCID [, $sLocaleDir]]] )
; Parameters ....: $iOutputLCID - [optional] A valid Windows locale identifier (LCID) in the form of an integer decimal or
;                  + hexadecimal. Locale names will be returned in this language, if they are available on the system.
;                  + Default is 1033  (English (United States)).
;                  $iDefaultLCID - [optional] A valid Windows locale identifier (LCID) in the form of an integer decimal or
;                  + hexadecimal. This locale will be added to the list of locales. It is assumed that this is the language of
;                  + the gettext identifier strings in the source code. Default is 1033  (English (United States)).
;                  $sLocaleDir - [optional] The path to the gettext localizations directory. Default is @ScriptDir & "\locale".
; Return values .: A 2 dimensional array where element[n][0] is the decimal LCID and element[n][1] is the locale name.
;                  If no additional locales are found, an array with only the default locale will be returned.
;                  If the default locale was specified incorrectly, an empty array will be returned.
; Author ........: Nikita Tseykovets
; Modified.......: 
; Remarks .......: Requires an included Array.au3, APILocaleConstants.au3, and WinAPILocale.au3.
; Related .......: GettextLocaleName
; Link ..........: 
; Example .......: No
; ===============================================================================================================================
Func GettextLocales($iOutputLCID = Default, $iDefaultLCID = Default, $sLocaleDir = Default)
	If $iOutputLCID = Default Then $iOutputLCID = 1033 ; English (United States)
	If $iDefaultLCID = Default Then $iDefaultLCID = 1033 ; English (United States)
	If $sLocaleDir = Default Then $sLocaleDir = @ScriptDir & "\locale"
	Local $aLocales[0][2]
	; Convert LCIDs to a standard decimal integers format
	$iOutputLCID = Int($iOutputLCID)
	$iDefaultLCID = Int($iDefaultLCID)
	; Check LCIDs validity
	If Not _WinAPI_IsValidLocale($iOutputLCID, $LCID_SUPPORTED) _
	Or Not _WinAPI_IsValidLocale($iDefaultLCID, $LCID_SUPPORTED) Then
		Return $aLocales
	EndIf
	; Get mapping of Windows locale identifiers to gettext locales from a file
	Local $sLocaleFile = $sLocaleDir & "\locale.ini"
	Local $aSection = IniReadSection($sLocaleFile, "locale")
	If @error Then
		; Add the default locale to the empty list of locales and return it
		_ArrayAdd($aLocales, $iDefaultLCID & "|" & GettextLocaleName($iDefaultLCID, $iOutputLCID))
		Return $aLocales
EndIf
	; Delete the element counter from element 0
	_ArrayDelete($aSection, 0)
	; Process a list of locales from a file
	$aLocales = $aSection
	Local $iItem = 0
	Local $bThereIsDefaultLCID = False
	Local $iLCID, $sSubdir
	For $i = 0 To UBound($aLocales) - 1
		$iLCID = Int($aLocales[$iItem][0])
		$sSubdir = $aLocales[$iItem][1]
		; Delete  invalid LCIDs and non-existent locale subdirectories
		If Not _WinAPI_IsValidLocale($iLCID, $LCID_SUPPORTED) _
		Or Not FileExists($sLocaleDir & "\" & $sSubdir) Then
			_ArrayDelete($aLocales, $iItem)
			$iItem -= 1
		Else
			; ; If the locale being processed matches the default locale, mark this
			If $iLCID = $iDefaultLCID Then $bThereIsDefaultLCID = True
			; replace the lcid with a value in a standard decimal integer format
			$aLocales[$iItem][0] = $iLCID
			; Replace the subdirectory with the locale name
			$aLocales[$iItem][1] = GettextLocaleName($iLCID, $iOutputLCID)
		EndIf
		$iItem += 1
	Next
	; If the default locale was not in the list, add its
	If Not $bThereIsDefaultLCID Then
		_ArrayAdd($aLocales, $iDefaultLCID & "|" & GettextLocaleName($iDefaultLCID, $iOutputLCID))
	EndIf
	; Sort the array of locales alphabetically based on column 1
	_ArraySort($aLocales, 0, 0, 0, 1)
	Return $aLocales
EndFunc   ;==>GettextLocales

; #FUNCTION# ====================================================================================================================
; Name ..........: GettextLocaleName
; Description ...: Returns the name of the locale.
; Syntax ........: GettextLocaleName ( $iLCID [, $iOutputLCID] )
; Parameters ....: $iLCID - A valid Windows locale identifier (LCID) in the form of an integer decimal or hexadecimal.
;                  + The function will return the name of this locale.
;                  $iOutputLCID - [optional] A valid Windows locale identifier (LCID) in the form of an integer decimal or
;                  + hexadecimal. Locale name will be returned in this language, if it is available on the system. Default is
;                  + the current locale of the calling thread. Typically, this is the active user interface language of the system.
; Return values .: A locale name.
; Author ........: Nikita Tseykovets
; Modified.......: 
; Remarks .......: Requires an included APILocaleConstants.au3 and WinAPILocale.au3.
; Related .......: GettextLocales
; Link ..........: 
; Example .......: No
; ===============================================================================================================================
Func GettextLocaleName($iLCID, $iOutputLCID = Default)
	; Set the custom current locale of the calling thread
	If $iOutputLCID <> Default Then
		Local $iSavedThreadLocale = _WinAPI_GetThreadLocale()
		Local $iSavedThreadUILanguage = _WinAPI_GetThreadUILanguage()
		$iOutputLCID = Int($iOutputLCID)
		_WinAPI_SetThreadLocale($iOutputLCID)
		_WinAPI_SetThreadUILanguage($iOutputLCID)
	EndIf
		$iLCID = Int($iLCID)
#cs
	Values ??for the _WinAPI_GetLocaleInfo() function's second parameter that may be useful:
	$LOCALE_SLANGUAGE - full name of the locale in the language of the calling thread
	$LOCALE_SENGLANGUAGE - English name of the language
	$LOCALE_SNATIVELANGNAME - native name of the language
	$LOCALE_SCOUNTRY - country name in the language of the calling thread
	$LOCALE_SENGCOUNTRY - English name of the country
	$LOCALE_SNATIVECTRYNAME - native name of the country
#ce
		Local $sLocaleName = _WinAPI_GetLocaleInfo($iLCID, $LOCALE_SLANGUAGE)
	; Restore the original current locale of the calling thread
	If $iOutputLCID <> Default Then
		_WinAPI_SetThreadLocale($iSavedThreadLocale)
		_WinAPI_SetThreadUILanguage($iSavedThreadUILanguage)
	EndIf
	Return $sLocaleName
EndFunc   ;==>GettextLocaleName
