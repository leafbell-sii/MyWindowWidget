; =============================================================
;  MyWindowWidget theme: Lofi (concept theme)
;  Color format: R,G,B,A  (A: 0 = transparent, 255 = opaque)
;  Card opacity is NOT set here: Variables.inc builds ColorBg /
;  ColorBgHover / ColorOnAccent from ColorBgRGB + BgAlpha, so the
;  settings view (Clock card) can change opacity for every theme.
;
;  A concept theme also sets fonts and card art; any key from the
;  "Theme defaults" block of Variables.inc can be overridden here.
;  Fonts:  Outfit TF (OFL; Outfit SemiBold with tabular digits made
;          the default by tools/dev/make-tabular-font.py, so the
;          clock does not shift every second) for values and the
;          clock. Body text stays Segoe UI: it is hinted for small
;          sizes and its Hangul fallback is Malgun Gothic.
;  Art:    @Resources\Images\Lofi (tools/dev/make-concept-art.py)
; =============================================================
[Variables]
; Night room in blue hour: deep indigo card, moonlit lavender
; text, neon magenta accent (the pink spotlights), cyan of the
; monitors as a second colour. Warnings are amber so they never
; look like the magenta accent.
; Card background colour (R,G,B only - opacity is BgAlpha).
ColorBgRGB=17,15,48
ColorBgAlt=44,36,104,190
ColorBorder=170,140,255,72
ColorTextPrimary=240,238,255,255
ColorTextSecondary=172,170,236,255
ColorTextMuted=172,170,236,100
ColorAccent=255,102,214,255
ColorAccentDim=255,102,214,95
ColorAccentSoft=255,102,214,48
ColorWarn=255,196,84,255
; Calendar dots, one per iCal feed (ICalUrl1..4).
ColorCal1=255,102,214,255
ColorCal2=96,214,255,255
ColorCal3=168,140,255,255
ColorCal4=120,232,176,255

; ---- Fonts --------------------------------------------------
FontFaceNum=Outfit TF
FontWeightNum=600
; Metrics from tools/dev/font-metrics.py (FontFace keeps the
; Segoe UI defaults).
FontCapTopNum=0.396
FontAscentNum=1.333
FontDescentNum=0.347

; ---- Card art -----------------------------------------------
CardTexture=#@#Images\Lofi\Texture.png
CardTrim=#@#Images\Lofi\Trim.png
CardTrimH=12
