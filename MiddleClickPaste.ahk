#Requires AutoHotkey 2.0+
#SingleInstance Force


; Let Firefox handle middle-click natively (open-in-new-tab behavior, etc.)
#HotIf WinActive("ahk_class MozillaWindowClass")
~MButton::return
#HotIf


CopySelectionToPrimary() {
    ; Save current clipboard (all formats)
    mem := ClipboardAll()
    ; Clean clipboard to detect changes
    A_Clipboard := ""

    Send "^c"
    ClipWait 0.5 ; timeout when no text is copied

    global SelectionBuffer := A_Clipboard  ; X11-like primary selection buffer (independent from Clipboard)

    ; Always restore original clipboard
    A_Clipboard := mem
}

ClickCopy(Option := 0) {
    static Clicked := 0
    static Release := 0

    if (Option = 1) {
        Release := 0
        Clicked++
    }
    if (Option = -1) {
        Release := 1
        ; In v2, bind the parameter for the timer callback
        SetTimer ClickCopy.Bind(0), -300
    }
    if (!Option && Release) {
        Clicked := 0
        Release := 0
    }

    ; Multi-click selection (double or triple click)
    if (Clicked = 2 || Clicked = 3) {
        CopySelectionToPrimary()
    } else {
        ; Mouse drag selection block
        static minDist := 10
        MouseGetPos &x1, &y1
        KeyWait 'LButton'
        MouseGetPos &x2, &y2
        if (Abs(x2 - x1) >= minDist || Abs(y2 - y1) >= minDist) {
            CopySelectionToPrimary()
        }
    }
}


~*LButton::ClickCopy(1)       ; Pass '1' to ClickCopy() on click
~*LButton Up::ClickCopy(-1)   ; Pass '-1' to ClickCopy() on click release

; Middle click paste: paste PrimarySel without touching the real clipboard
~MButton:: {
    if (SelectionBuffer != "") {
        Send SelectionBuffer
    } else {
        ; Fallback: normal paste if no primary selection captured
	Send "{MButton}" ; fallback to normal middle-click
    }
}
