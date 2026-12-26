; The file encoding is UTF-8 with BOM; the newline format is CR+LF
; Script file with functional tests
; Copyright (c) 2025, 2026 Nikita Tseykovets <tseikovets@rambler.ru>
; SPDX-License-Identifier: MIT
; Script is debugged based on AutoIt v3.3.18.0

#Include <APILocaleConstants.au3>

#include "common.au3"
#include "..\gettext.au3"

Global $g_sLibDir = @ScriptDir & "\..\bin"
If @AutoItX64 Then
	$g_sLibDir &= "\x64"
Else
	$g_sLibDir &= "\x86"
EndIf

Functional()

Func Functional()
	Local $aTests[6] = ["Init", "Deinit", "GettextUTF8", "GettextCP1251", "GettextCP866", "NGettextUTF8"]

	Local $sReport = ""
	Local $bResult
	Local $iFailed = 0

	For $sTest In $aTests
		$sReport &= $sTest & ": "
		$bResult = Call($sTest)
		If $bResult Then
			$sReport &= "Passed"
		Else
			$sReport &= "Failed"
			$iFailed += 1
		EndIf
		$sReport &= @CRLF
	Next

	ReportFormat($sReport, UBound($aTests), $iFailed)
	ReportShow("Functional tests", $sReport, $iFailed)
EndFunc

Func Init()
	_gettext_Conf($g_sLibDir)
	; Initialization with default parameters
	_gettext_Init()
	If @error Then Return False
	; Initialization for locale 1049 (Russian (Russia))
	_gettext_Init(1049)
	If @error Then Return False
	; Initialization for locale 0x419 (Russian (Russia))
	_gettext_Init(0x419)
	If @error Then Return False
	; Initialization for locale 1049 (Russian (Russia)) with encoding 65001 (UTF-8)
	_gettext_Init(1049, 65001)
	If @error Then Return False
	; Initialization for locale 1049 (Russian (Russia)) with encoding $LOCALE_IDEFAULTCODEPAGE (CP866)
	_gettext_Init(1049, $LOCALE_IDEFAULTCODEPAGE)
	If @error Then Return False
	; Initialization for locale 1049 (Russian (Russia)) with encoding $LOCALE_IDEFAULTANSICODEPAGE (CP1251)
	_gettext_Init(1049, $LOCALE_IDEFAULTANSICODEPAGE)
	If @error Then Return False
	_gettext_Deinit()
	Return True
EndFunc

Func Deinit()
	_gettext_Conf($g_sLibDir)
	If $__g_hGettextLibintl <> 0 Or $__g_bGettextEnabled Then Return False
	_gettext_Init()
	If $__g_hGettextLibintl = 0 Or Not $__g_bGettextEnabled Then Return False
	_gettext_Deinit()
	If $__g_hGettextLibintl <> 0 Or $__g_bGettextEnabled Then Return False
	Return True
EndFunc

Func GettextUTF8()
	_gettext_Conf($g_sLibDir, Default, "utf-8")
	_gettext_Init(1049)
	Local $sTranslation
	Local $sReference = "Привет, мир!"
	$sTranslation = _("Hello, World!")
	If $sTranslation <> $sReference Then Return False
	$sTranslation = gettext("Hello, World!")
	If $sTranslation <> $sReference Then Return False
	$sTranslation = _gettext_Gettext("Hello, World!")
	If $sTranslation <> $sReference Then Return False
	Return True
EndFunc

Func GettextCP1251()
	_gettext_Conf($g_sLibDir, Default, "cp1251")
	_gettext_Init(1049, $LOCALE_IDEFAULTANSICODEPAGE)
	Local $sTranslation
	Local $sReference = "Привет, мир!"
	$sTranslation = _("Hello, World!")
	If $sTranslation <> $sReference Then Return False
	$sTranslation = gettext("Hello, World!")
	If $sTranslation <> $sReference Then Return False
	$sTranslation = _gettext_Gettext("Hello, World!")
	If $sTranslation <> $sReference Then Return False
	Return True
	Return False
EndFunc

Func GettextCP866()
	_gettext_Conf($g_sLibDir, Default, "cp866")
	_gettext_Init(1049, $LOCALE_IDEFAULTCODEPAGE)
	Local $sTranslation
	Local $sReference = "ЏаЁўҐв, ¬Ёа!"
	$sTranslation = _("Hello, World!")
	If $sTranslation <> $sReference Then Return False
	$sTranslation = gettext("Hello, World!")
	If $sTranslation <> $sReference Then Return False
	$sTranslation = _gettext_Gettext("Hello, World!")
	If $sTranslation <> $sReference Then Return False
	Return True
	Return False
	Return False
EndFunc

Func NGettextUTF8()
	_gettext_Conf($g_sLibDir)
	_gettext_Init(1049)
	Local $sTranslation1, $sTranslation2, $sTranslation5
	Local $sReference1 = "У вас 1 монета."
	Local $sReference2 = "У вас 2 монеты."
	Local $sReference5 = "У вас 5 монет."
	$sTranslation1 = StringFormat(ngettext("You have %i coin.", "You have %i coins.", 1), 1)
	If $sTranslation1 <> $sReference1 Then Return False
	$sTranslation2 = StringFormat(ngettext("You have %i coin.", "You have %i coins.", 2), 2)
	If $sTranslation2 <> $sReference2 Then Return False
	$sTranslation5 = StringFormat(ngettext("You have %i coin.", "You have %i coins.", 5), 5)
	If $sTranslation5 <> $sReference5 Then Return False
	$sTranslation1 = StringFormat(_gettext_NGettext("You have %i coin.", "You have %i coins.", 1), 1)
	If $sTranslation1 <> $sReference1 Then Return False
	$sTranslation2 = StringFormat(_gettext_NGettext("You have %i coin.", "You have %i coins.", 2), 2)
	If $sTranslation2 <> $sReference2 Then Return False
	$sTranslation5 = StringFormat(_gettext_NGettext("You have %i coin.", "You have %i coins.", 5), 5)
	If $sTranslation5 <> $sReference5 Then Return False
	Return True
EndFunc
