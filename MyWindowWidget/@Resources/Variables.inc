; =============================================================
;  MyWindowWidget - shared design variables
;  Included by every skin. Change values here, then refresh
;  all MyWindowWidget skins (right-click a skin > Refresh, or run
;  !RefreshGroup MyWindowWidget).
; =============================================================
[Variables]

; ---- Theme --------------------------------------------------
; The settings view of the Clock card writes Theme / BgAlpha /
; BgAlphaHover here.
; Name of a file in @Resources\Themes\ (without .inc).
Theme=Cafe
; Themes offered in the settings (max 8), separated by |.
ThemeList=Brown|Slate|Forest|Mono|Christmas|Cafe|Sunset|Lofi
; Card opacity 0-255 (178 = 70%, 217 = 85%, 255 = 100%).
BgAlpha=255
; Opacity while the mouse is over a card.
BgAlphaHover=255

; ---- Theme defaults -----------------------------------------
; A theme file may override everything in this block (fonts and
; card art). The defaults must come BEFORE @IncludeTheme: when a
; key is defined twice, the later value wins.
;
; Fonts. Any .ttf / .otf in @Resources\Fonts is loaded
; automatically; use the family name, not the file name.
; FontFaceNum is used for large values (clock, CPU %, ...).
FontFace=Segoe UI
FontFaceNum=Segoe UI
FontWeightNum=600
; Weight of small uppercase titles and the AM/PM label.
FontWeightTitle=600
; Weight of **bold** text in the Memo card (Markdown view).
FontWeightBold=700
; Multiplies every FontSize below (for fonts that draw small).
; Fixed text columns (Calendar WhenW, System RamDetailW,
; Network UnitW) grow with it too.
FontScale=1
; Font metrics in px per pt, used to line up text of different
; sizes (Clock). Defaults are Segoe UI; tools/dev/font-metrics.py
; prints them for another font.
;   CapTop  - top of the text box to the top of capitals/digits
;   Ascent  - top of the text box to the baseline
;   Descent - baseline to the bottom of the text box
; FontX = FontFace, FontXNum = FontFaceNum.
FontCapTop=0.505
FontAscent=1.439
FontCapTopNum=0.505
FontAscentNum=1.439
FontDescentNum=0.335
; Height of a text box in px per pt, used for fixed rows (Clock,
; Music). Segoe UI's 1.78 is kept for every theme on purpose: Hangul
; and kana fall back to Windows fonts, which are taller than the
; bundled theme fonts.
FontLineH=1.78
; Card art (see @Resources\CardArt.inc). Empty = plain card.
;   CardTexture - seamless tile over the whole card
;   CardTrim    - tile repeated along the top edge, CardTrimH px tall
CardTexture=
CardTrim=
CardTrimH=0

@IncludeTheme=#@#Themes\#Theme#.inc
; Built from the theme's ColorBgRGB (must come after the include).
ColorBg=#ColorBgRGB#,#BgAlpha#
ColorBgHover=#ColorBgRGB#,#BgAlphaHover#
ColorOnAccent=#ColorBgRGB#,255

; ---- Scale --------------------------------------------------
; Overall size multiplier for every size below.
; Keep 1: Windows stretches Rainmeter to the display scaling
; (125% / 150%), which looks soft. For sharp skins, set
; Rainmeter.exe > Properties > Compatibility > high DPI
; override = Application, then set this to the display
; scaling (1.25 / 1.5). See README.
; Other values just make the suite larger or smaller.
SuiteScale=1.25
; Calendar card size relative to the rest of the suite.
CalendarScale=1.5
; Per-skin multiplier. Leave 1 here: a skin that is drawn
; larger overrides it in its own [Variables] (the Calendar sets
; SkinScale=#CalendarScale#). Must come before Scale.
SkinScale=1
; Effective multiplier used by every size below and by the
; skins' own (N*#Scale#) sizes.
Scale=(#SuiteScale#*#SkinScale#)

; ---- Typography ---------------------------------------------
; Font faces and weights are in "Theme defaults" above.
FontSizeXL=(42*#Scale#*#FontScale#)
FontSizeL=(16*#Scale#*#FontScale#)
FontSizeM=(11*#Scale#*#FontScale#)
FontSizeS=(9*#Scale#*#FontScale#)

; ---- Layout -------------------------------------------------
Radius=(12*#Scale#)
Pad=(14*#Scale#)
Gap=(8*#Scale#)
WidgetWidth=(260*#Scale#)
; Clock card (time + weather; its settings view uses it too)
ClockWidth=(380*#Scale#)
; Clock card height (clock view), also used by the collapsed Music
; card so both are the same height. It is the Clock layout written
; out (see Clock.ini [Variables]): the larger of the time's and the
; weather's baselines, plus the descent and Pad. Change it together
; with that layout.
ClockHeight=(Max(#Pad#+(#FontAscentNum#-#FontCapTopNum#+0.205)*#FontSizeXL#,#Pad#+#FontLineH#*#FontSizeS#/2+10*#Scale#+1.75*#Gap#+(#FontAscentNum#-#FontCapTopNum#)*#FontSizeL#+(#FontAscent#-#FontCapTop#)*#FontSizeS#)+0.205*#FontSizeXL#+#Pad#)
; Short cards (System, Network): four of them plus three Gaps
; are about as tall as the Calendar (CalendarScale 1.5).
CompactWidth=(300*#Scale#)
CompactHeight=(138*#Scale#)
; Thin bars (RAM bar, separators)
BarH=(4*#Scale#)
; Shape-drawn icons
ArrowS=(11*#Scale#)
ArrowStrokeW=(1.6*#Scale#)
; Music card. Clock + Music are as wide as Tasks + Calendar.
; Collapsed it is as tall as the Clock card (ClockHeight) and its
; cover fills that height; expanded it uses ArtSizeL and the
; larger play button.
MusicWidth=(340*#Scale#)
ArtSizeL=(128*#Scale#)
ArtRadius=(8*#Scale#)
IconSize=(14*#Scale#)
IconStrokeW=(1.5*#Scale#)
PlayButtonSize=(30*#Scale#)
PlayButtonSizeL=(42*#Scale#)
; Calendar card
CalendarWidth=(280*#Scale#)
; Calendar card height in pixels, also used by the Tasks card so
; both are the same height. It is the Calendar layout written out
; (see Calendar.ini [Variables]): 323 px of padding, grid and list
; rows plus three text lines (FontSizeL + 2 x FontSizeS) at the
; Calendar's own scale. Change it together with that layout.
CalendarHeight=(#SuiteScale#*#CalendarScale#*(323+1.78*(16+9+9)*#FontScale#))
; Tasks card (as tall as the Calendar, as wide as System/Network)
TasksWidth=(300*#Scale#)
; Memo card (as wide as the Clock)
MemoWidth=(380*#Scale#)

; ---- Behaviour ----------------------------------------------
; Values at or above this percent turn ColorWarn (System skin).
WarnThreshold=80
; Drives at or above this percent used turn ColorWarn (System).
DiskWarnThreshold=90
; System: drives to show (up to 4), separated by |, e.g. C:|D:
SystemDrives=C:
; Clock: 1 = 24-hour, 0 = 12-hour with AM/PM
Use24h=0
; Clock: 1 = show seconds next to the time
ShowSeconds=1
; Weather (Clock card): temperature unit, C or F
TempUnit=C
; Weather: how often to re-read it, in seconds (min 600).
; Clicking the weather reads it at once.
WeatherRefreshSeconds=1800
; Weather: fixed place, e.g. WeatherLatitude=37.5665 and
; WeatherLongitude=126.978. Empty = ask Windows, which needs
; Windows Settings > Privacy & security > Location > "Let desktop
; apps access your location".
WeatherLatitude=
WeatherLongitude=
; Weather: name shown for the place. Empty = looked up from the
; location (BigDataCloud), in WeatherLanguage.
WeatherPlace=
; Weather: language of the looked-up place name (ISO 639-1, e.g.
; ko, en). Empty = the language of the Windows regional format.
WeatherLanguage=
; Network: 0 = bytes (KB/s, MB/s), 1 = bits (Kb/s, Mb/s)
UseBits=0
; Calendar: first day of the week, Mon or Sun
WeekStart=Mon
; Calendar: events with this TZID (and floating times) are taken
; as local time. Feed URLs go in Secrets.inc, not here.
LocalTZID=Asia/Seoul
; Calendar: how often to re-download the iCal feeds, in seconds
; (Google's feed itself can lag minutes to hours).
ICalRefreshSeconds=900
; Tasks: how often to re-read Google Tasks, in seconds (min 60).
; Adding / completing / clicking the TASKS title syncs at once.
TasksRefreshSeconds=300
; Tasks: font of the "Add task" text box. The box can only use
; fonts installed in Windows, not the bundled @Resources\Fonts.
InputFontFace=Segoe UI
; Memo: folder of the memo files (.md / .txt). Empty = @Resources\Memos.
; The card's settings view writes it and MemoBackupFolder; characters
; other than ASCII are stored as %XX (UTF-8), %NAME% is expanded.
MemoFolder=
; Memo: copies of each memo go here on save. Empty = no backups.
MemoBackupFolder=
; Memo: at most one backup per memo every this many minutes, and
; how many backups of each memo to keep.
MemoBackupMinutes=10
MemoBackupKeep=20
; Memo: lines shown (4-30); the card height follows.
MemoRows=12
; Memo: how often to look for changes made in another app, seconds.
MemoCheckSeconds=3
; Memo: 1 = this card at 100% opacity (the other cards keep BgAlpha).
; The switch in the card's settings view writes it.
MemoOpaque=0
; Memo: app for the open button, e.g.
;   C:\Program Files\Notepad++\notepad++.exe
; (no quotes). Empty = the default app for .md / .txt.
MemoEditor=

; ---- Internal (used by the shared styles) -------------------
BgFill=#ColorBg#
HoverIn=[!SetVariable BgFill "#ColorBgHover#"][!UpdateMeter MeterBg][!Redraw]
HoverOut=[!SetVariable BgFill "#ColorBg#"][!UpdateMeter MeterBg][!Redraw]
