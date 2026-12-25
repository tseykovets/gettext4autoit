; gettext library v1.0
; Copyright (c) 2026 Nikita Tseykovets <tseikovets@rambler.ru>
; SPDX-License-Identifier: MIT

#include-once

#include <APILocaleConstants.au3>
#include <StringConstants.au3>
#include <WinAPILocale.au3>

; #INDEX# =======================================================================================================================
; Title .........: gettext
; AutoIt Version : 3.3.18.0
; Language ......: English
; Description ...: AutoIt bindings for GNU gettext.
; Author(s) .....: Nikita Tseykovets
; Modifiers .....: 
; Link ..........: https://github.com/tseykovets/gettext4autoit
; Dll ...........: libintl-8.dll, libiconv-2.dll, kernel32.dll
; ===============================================================================================================================

; #CURRENT# =====================================================================================================================
; _
; _gettext_Conf
; _gettext_Deinit
; _gettext_Gettext
; _gettext_Init
; _gettext_NGettext
; gettext
; ngettext
; ===============================================================================================================================

; #INTERNAL_USE_ONLY# ===========================================================================================================
; __gettext_AnsiToUtf8
; __gettext_Utf8ToAnsi
; ===============================================================================================================================

; #VARIABLES# ===================================================================================================================
Global $__g_iGettextLCID = 1033 ; English - United States
Global $__g_iGettextCodePage = 65001 ; UTF-8
Global $__g_bGettextEnabled = False
Global $__g_sGettextLibDir = @ScriptDir
Global $__g_hGettextLibintl = 0
Global $__g_sGettextLocaleDir = @ScriptDir & "\locale"
Global $__g_sGettextDomain = "messages"
; ===============================================================================================================================

; #FUNCTION# ====================================================================================================================
; Name ..........: _
; Description ...: Alias for _gettext_Gettext function - refer to its docs.
; Syntax ........: _ ( "msgid" )
; Author ........: Nikita Tseykovets
; Modified.......: 
; ===============================================================================================================================
Func _($sMsgID)
	Local $sResult = _gettext_Gettext($sMsgID)
	Local $iError = @error
	Local $iExtended = @extended
	Return SetError($iError, $iExtended, $sResult)
EndFunc   ;==>_

; #FUNCTION# ====================================================================================================================
; Name ..........: _gettext_Conf
; Description ...: Sets the configuration parameters for the gettext system connection.
; Syntax ........: _gettext_Conf ( ["libraries" [, "locale" [, "domain"]]] )
; Parameters ....: libraries - [optional] The path to the gettext libraries directory. Default is @ScriptDir.
;                  locale - [optional] The path to the gettext localizations directory. Default is @ScriptDir & "\locale".
;                  domain - [optional] The gettext domain name (used in the filename of the translations). Default is "messages".
; Return values .: None
; Author ........: Nikita Tseykovets
; Modified.......: 
; Remarks .......: If the gettext configuration parameters differ from the default values, you should call _gettext_conf()
;                  + with the appropriate parameters before calling _gettext_Init().
; Related .......: _gettext_Deinit, _gettext_Gettext, _gettext_Init, _gettext_NGettext
; Link ..........: 
; Example .......: Yes
; ===============================================================================================================================
Func _gettext_Conf($sLibDir = Default, $sLocaleDir = Default, $sDomain = Default)
	If $sLibDir <> Default Then $__g_sGettextLibDir = $sLibDir
	If $sLocaleDir <> Default Then $__g_sGettextLocaleDir = $sLocaleDir
	If $sDomain <> Default Then $__g_sGettextDomain = $sDomain
EndFunc   ;==>_gettext_Conf

; #FUNCTION# ====================================================================================================================
; Name ..........: _gettext_Deinit
; Description ...: Deinitializes the gettext system.
; Syntax ........: _gettext_Deinit()
; Parameters ....: None
; Return values .: None
; Author ........: Nikita Tseykovets
; Modified.......: 
; Remarks .......: During deinitialization, the gettext system DLL (libintl-8.dll)--which was opened during initialization--is closed.
; Related .......: _gettext_Conf, _gettext_Gettext, _gettext_Init, _gettext_NGettext
; Link ..........: 
; Example .......: Yes
; ===============================================================================================================================
Func _gettext_Deinit()
	If $__g_hGettextLibintl <> 0 Then
		DllClose($__g_hGettextLibintl)
		$__g_hGettextLibintl = 0
	EndIf
	; gettext deinitialized successfully
	$__g_bGettextEnabled = False
EndFunc   ;==>_gettext_Deinit

; #FUNCTION# ====================================================================================================================
; Name ..........: _gettext_Gettext
; Description ...: Returns a localized translation of the message via gettext system.
; Syntax ........: _gettext_Gettext ( "msgid" )
; Parameters ....: msgid - The message identifier.
; Return values .: Success: a localized translation of the message.
;                  Failure: the message identifier and sets the @error flag to non-zero.
;                  @error:
;                  1 = if the gettext system is not initialized using the _gettext_Init(
;                  2 = if an error occurs when calling the gettext system DLL (libintl-8.dll)
; Author ........: Nikita Tseykovets
; Modified.......: 
; Remarks .......: You may use _() or gettext() as alternatives to _gettext_Gettext(). In the source code of localized programs,
;                  + use these aliases - the gettext parser (xgettext utility) relies on them to automatically detect strings
;                  + for translation, and without them auto-discovery won't work.
; Related .......: _gettext_Conf, _gettext_Deinit, _gettext_Init, _gettext_NGettext
; Link ..........: 
; Example .......: Yes
; ===============================================================================================================================
Func _gettext_Gettext($sMsgID)
	If Not $__g_bGettextEnabled Then
		SetError(1)
		Return $sMsgID
	EndIf
	; If the code page is UTF-8, then convert the identifier from UTF-8 to ANSI
	Local $sNormalizedMsgID
	If $__g_iGettextCodePage = 65001 Then
		$sNormalizedMsgID = __gettext_Utf8ToAnsi($sMsgID)
	Else
		$sNormalizedMsgID = $sMsgID
	EndIf
	Local $aResult = DllCall($__g_hGettextLibintl, "str:cdecl", "libintl_gettext", _
		"str", $sNormalizedMsgID)
	If @error Or Not IsArray($aResult) Then
		SetError(2)
		Return $sMsgID
	EndIf
	Local $sTranslation = $aResult[0]
	; If the code page is UTF-8, then convert the translation from ANSI to UTF-8
	If $__g_iGettextCodePage = 65001 Then
		$sTranslation = __gettext_AnsiToUtf8($sTranslation)
	EndIf
	; If the translation is empty or matches the identifier, return the identifier
	If $sTranslation = "" Or $sTranslation = $sMsgID Then
		Return $sMsgID
	EndIf
	Return $sTranslation
EndFunc   ;==>_gettext_Gettext

; #FUNCTION# ====================================================================================================================
; Name ..........: _gettext_Init
; Description ...: Initializes the gettext system.
; Syntax ........: _gettext_Init ( [$iLCID [, $eCodePage]] )
; Parameters ....: $iLCID - [optional] A valid Windows locale identifier (LCID) in the form of an integer in decimal notation
;                  + that uniquely identifies a specific language, region, and cultural setting.
;                  + Default is the operation system language based on @MUILang (or @OSLang, if @MUILang is unavailable).
;                  $eCodePage - [optional] A gettext translation code page, one of the following values:
;                  65001 = UTF-8 (default)
;                  $LOCALE_IDEFAULTCODEPAGE (0x000B) = OEM code page associated with the locale whose LCID is specified
;                  + in the first parameter (used by non-unicode console applications)
;                  $LOCALE_IDEFAULTANSICODEPAGE (0x1004) = ANSI code page associated with the locale whose LCID is specified
;                  + in the first parameter (used by non-unicode GUI applications)
;                  Constants are defined in APILocaleConstants.au3.
; Return values .: Success: True and initializes the gettext system.
;                  Failure: False and sets the @error flag to non-zero.
;                  @error:
;                  1 = if the Windows locale identifier (LCID) is invalid
;                  2 = if setting the program thread's locale failed
;                  3 = if the required gettext system DLLs are not found
;                  4 = if opening the gettext system DLL ((libintl-8.dll)) failed
;                  5 = if setting the path to the gettext localization directory failed
;                  6 = if setting the gettext domain failed
;                  7 = if the Windows code page is invalid
;                  8 = if setting the gettext code page  failed
; Author ........: Nikita Tseykovets
; Modified.......: 
; Remarks .......: If the gettext configuration parameters differ from the default values, you should call _gettext_conf()
;                  + with the appropriate parameters before calling _gettext_Init().
;                  If it becomes necessary to reinitialize the gettext system--for example, if a user changes the localization
;                  + language in the application settings--simply call the _gettext_Init() function again with the new parameters.
;                  At the end of the program, it is advisable to explicitly deinitialize the gettext system
;                  + by calling the _gettext_Deinit() function.
;                  The gettext system requires two DLL files to function: libintl-8.dll and libiconv-2.dll. These are available
;                  + as pre-compiled binary builds--for example, here: https://mlocati.github.io/articles/gettext-iconv-windows.html
; Related .......: _gettext_Conf, _gettext_Deinit, _gettext_Gettext, _gettext_NGettext
; Link ..........: 
; Example .......: Yes
; ===============================================================================================================================
Func _gettext_Init($iLCID = Default, $eCodePage = Default)
	; Define locale parameters and check
	If $iLCID = Default Then
		; Get the locale identifier by default system parameters
		; by Multi Language
		$iLCID = Dec(@MUILang)
		If $iLCID = 0 Then
			; by OS Language
			$iLCID = Dec(@OSLang)
		EndIf
	Else
		If Not IsInt($iLCID) Then
			$iLCID = Int($iLCID)
		EndIf
	EndIf
	If Not _WinAPI_IsValidLocale($iLCID, $LCID_SUPPORTED) Then
		SetError(1)
		Return False
	EndIf

	; Set the current locale of the calling thread and check
	If _WinAPI_SetThreadLocale($iLCID) Then
		; Set the user interface language for the current thread
		_WinAPI_SetThreadUILanguage($iLCID)
	Else
		SetError(2)
		Return False
	EndIf

	; If gettext has already been initialized, deinitialize it first
	If $__g_bGettextEnabled Then
		_gettext_Deinit()
	EndIf

	; Dynamic linking of gettext libraries
	; Check the existence of DLLs
	Local $sLibintl = $__g_sGettextLibDir & "\" & "libintl-8.dll"
	Local $sLibiconv = $__g_sGettextLibDir & "\" & "libiconv-2.dll"
	If Not FileExists($sLibintl) Or Not FileExists($sLibiconv) Then
		_gettext_Deinit()
		SetError(3)
		Return False
	EndIf
	; Load libintl library and check
	; Load the library from the working directory so that its dependencies are loaded
	Local $sSavedWorkingDir = @WorkingDir
	FileChangeDir($__g_sGettextLibDir)
	$__g_hGettextLibintl = DllOpen($sLibintl)
	FileChangeDir($sSavedWorkingDir)
	If $__g_hGettextLibintl = 0 Then
		_gettext_Deinit()
		SetError(4)
		Return False
	EndIf
	; Set the path to translation files and check
	Local $aBindRet = DllCall($__g_hGettextLibintl, "str:cdecl", "libintl_bindtextdomain", _
		"str", $__g_sGettextDomain, _
		"str", $__g_sGettextLocaleDir)
	If @error Or Not IsArray($aBindRet) Then
		_gettext_Deinit()
		SetError(5)
		Return False
	EndIf
	; Set the current domain and check
	Local $aTextRet = DllCall($__g_hGettextLibintl, "str:cdecl", "libintl_textdomain", _
		"str", $__g_sGettextDomain)
	If @error Or Not IsArray($aTextRet) Then
		_gettext_Deinit()
		SetError(6)
		Return False
	EndIf
	; Set the code page and check
	Local $iCodePage
	If $eCodePage = $LOCALE_IDEFAULTCODEPAGE _
	Or $eCodePage = $LOCALE_IDEFAULTANSICODEPAGE Then
		$iCodePage = _WinAPI_GetLocaleInfo($iLCID, $eCodePage)
		; Check the validity of the code page
		Local $aResult = DllCall("kernel32.dll", "bool", "IsValidCodePage", _
			"uint", $iCodePage)
		If @error Or Not IsArray($aResult) Or $aResult[0] = 0 Then
			_gettext_Deinit()
			SetError(7)
			Return False
		EndIf
	Else
		; In other cases UTF-8 code page for unicode-enabled applications
		$iCodePage = 65001
	EndIf
	Local $aCodesetRet = DllCall($__g_hGettextLibintl, "str:cdecl", "libintl_bind_textdomain_codeset", _
		"str", $__g_sGettextDomain, _
		"str", $iCodePage = 65001 ? "UTF-8" : "CP" & $iCodePage)
	If @error Or Not IsArray($aCodesetRet) Then
		_gettext_Deinit()
		SetError(8)
		Return False
	EndIf

	; gettext initialized successfully
	$__g_iGettextLCID = $iLCID
	$__g_iGettextCodePage = $iCodePage
	$__g_bGettextEnabled = True
	Return True
EndFunc   ;==>_gettext_Init

; #FUNCTION# ====================================================================================================================
; Name ..........: _gettext_NGettext
; Description ...: Returns a localized translation of the message with plural forms via gettext system.
; Syntax ........: _gettext_NGettext ( "msgid1", "msgid2", $iNumber )
; Parameters ....: msgid1 - The message identifier for singular form.
; Parameters ....: msgid2 - The message identifier for plural form.
;                  $iNumber - The number used to determine which plural form to use.
; Return values .: Success: a localized translation of the message with correct plural form.
;                  Failure: the appropriate message identifier (msgid1 if $iNumber = 1, msgid2 otherwise)
;                  + and sets the @error flag to non-zero.
;                  @error:
;                  1 = if the gettext system is not initialized using the _gettext_Init(
;                  2 = if an error occurs when calling the gettext system DLL (libintl-8.dll)
; Author ........: Nikita Tseykovets
; Modified.......: 
; Remarks .......: You may use ngettext() as alternative to _gettext_NGettext(). In the source code of localized programs,
;                  + use this alias - the gettext parser (xgettext utility) relies on it to automatically detect strings
;                  + for translation, and without it auto-discovery won't work.
; Related .......: _gettext_Conf, _gettext_Deinit, _gettext_Init, _gettext_NGettext
; Link ..........: 
; Example .......: Yes
; ===============================================================================================================================
Func _gettext_NGettext($sMsgID1, $sMsgID2, $iNumber)
	If Not $__g_bGettextEnabled Then
		SetError(1)
		Return ($iNumber = 1) ? $sMsgID1 : $sMsgID2
	EndIf
	; If the code page is UTF-8, then convert the identifiers from UTF-8 to ANSI
	Local $sNormalizedMsgID1, $sNormalizedMsgID2
	If $__g_iGettextCodePage = 65001 Then
		$sNormalizedMsgID1 = __gettext_Utf8ToAnsi($sMsgID1)
		$sNormalizedMsgID2 = __gettext_Utf8ToAnsi($sMsgID2)
	Else
		$sNormalizedMsgID1 = $sMsgID1
		$sNormalizedMsgID2 = $sMsgID2
	EndIf
	Local $aResult = DllCall($__g_hGettextLibintl, "str:cdecl", "libintl_ngettext", _
		"str", $sNormalizedMsgID1, "str", $sNormalizedMsgID2, "uint", $iNumber)
	If @error Or Not IsArray($aResult) Then
		SetError(2)
		Return ($iNumber = 1) ? $sMsgID1 : $sMsgID2
	EndIf
	Local $sTranslation = $aResult[0]
	; If the code page is UTF-8, then convert the translation from ANSI to UTF-8
	If $__g_iGettextCodePage = 65001 Then
		$sTranslation = __gettext_AnsiToUtf8($sTranslation)
	EndIf
	; If the translation is empty or matches the identifier, return the identifier
	If $sTranslation = "" Or ($iNumber = 1 And $sTranslation = $sMsgID1) Or ($iNumber <> 1 And $sTranslation = $sMsgID2) Then
		Return ($iNumber = 1) ? $sMsgID1 : $sMsgID2
	EndIf
	Return $sTranslation
EndFunc   ;==>_gettext_NGettext

; #FUNCTION# ====================================================================================================================
; Name ..........: gettext
; Description ...: Alias for _gettext_Gettext function - refer to its docs.
; Syntax ........: gettext ( "msgid" )
; Author ........: Nikita Tseykovets
; Modified.......: 
; ===============================================================================================================================
Func gettext($sMsgID)
	Local $sResult = _gettext_Gettext($sMsgID)
	Local $iError = @error
	Local $iExtended = @extended
	Return SetError($iError, $iExtended, $sResult)
EndFunc   ;==>gettext

; #FUNCTION# ====================================================================================================================
; Name ..........: ngettext
; Description ...: Alias for _gettext_NGettext function - refer to its docs.
; Syntax ........: ngettext ( "msgid1", "msgid2", $iNumber )
; Author ........: Nikita Tseykovets
; Modified.......: 
; ===============================================================================================================================
Func ngettext($sMsgID1, $sMsgID2, $iNumber)
	Local $sResult = _gettext_NGettext($sMsgID1, $sMsgID2, $iNumber)
	Local $iError = @error
	Local $iExtended = @extended
	Return SetError($iError, $iExtended, $sResult)
EndFunc   ;==>ngettext

; #INTERNAL_USE_ONLY# ===========================================================================================================
; Name...........: __gettext_AnsiToUtf8
; Description ...: Converts an Ansi-encoded string to an UTF-8-encoded string.
; Syntax ........: __gettext_AnsiToUnicode ( "string" )
; Parameters ....: string - A string in Ansi encoding.
; Return values .: Returns a string in UTF-8 encoding.
; Author ........: Nikita Tseykovets
; Modified.......: 
; Remarks .......: Requires an included StringConstants.au3.
; Related .......: __gettext_UnicodeToAnsi
; Link ..........: 
; Example .......: No
; ===============================================================================================================================
Func __gettext_AnsiToUtf8($sString)
	If StringIsASCII($sString) Then
		Return $sString
	EndIf
	Return BinaryToString(StringToBinary($sString, $SB_ANSI), $SB_UTF8)
EndFunc   ;==>__gettext_AnsiToUtf8

; #INTERNAL_USE_ONLY# ===========================================================================================================
; Name...........: __gettext_Utf8ToAnsi
; Description ...: Converts an UTF-8-encoded string to an Ansi-encoded string.
; Syntax ........: __gettext_UnicodeToAnsi ( "string" )
; Parameters ....: string - A string in UTF-8 encoding.
; Return values .: Returns a string in Ansi encoding.
; Author ........: Nikita Tseykovets
; Modified.......: 
; Remarks .......: Requires an included StringConstants.au3.
; Related .......: __gettext_AnsiToUnicode
; Link ..........: 
; Example .......: No
; ===============================================================================================================================
Func __gettext_Utf8ToAnsi($sString)
	If StringIsASCII($sString) Then
		Return $sString
	EndIf
	Return BinaryToString(StringToBinary($sString, $SB_UTF8), $SB_ANSI)
EndFunc   ;==>__gettext_Utf8ToAnsi
