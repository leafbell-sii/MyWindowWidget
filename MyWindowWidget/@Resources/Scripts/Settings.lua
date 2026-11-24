-- =============================================================
--  MyWindowWidget - Clock card views and suite settings
--  (Clock\Clock.ini)
--
--  The Clock card has two views:
--    clock     time + weather (group ClockView)
--    settings  the suite settings (group SetView, inside the
--              container MeterSetView)
--  Switching sets CardH (CardHClock / CardHSet) and shows one
--  group. In the clock view the AM/PM and seconds meters follow
--  Use24h / ShowSeconds. While the settings view is open the card
--  is Topmost (ZOrder.lua), so it stays above the cards below it.
--
--  A settings change is written to @Resources\Variables.inc and
--  refreshes every MyWindowWidget skin. Before that, the file
--  @Resources\Cache\clock.view is set to "settings" so this card
--  comes back in the settings view; Initialize() reads and clears
--  it, so a Rainmeter restart always starts in the clock view.
--
--  Theme swatches read ColorBgRGB / ColorAccent straight from
--  each @Resources\Themes\<Name>.inc listed in ThemeList, so a
--  new theme only needs its file and a ThemeList entry.
--
--  Widget switches load / unload the other skins (!ToggleConfig).
--  Rainmeter itself remembers which skins are on: the switches show
--  Active from Rainmeter.ini, re-read every update while the
--  settings view is open, so a change made from the tray or the
--  Manage window shows up too. Nothing goes to Variables.inc and
--  no refresh is needed.
--
--  Bangs: OpenSettings(), CloseSettings(), SetTheme(i),
--         SetAlpha(a), Toggle('Use24h'|'ShowSeconds'),
--         SetWeekStart('Mon'|'Sun'), SetTempUnit('C'|'F'),
--         ToggleWidget(name)
-- =============================================================

local MAX_THEMES = 8   -- two rows of four swatches in Clock.ini
local ALPHAS = { 178, 217, 255 }   -- 70% / 85% / 100%
-- Config <root>\<name> with the file <name>.ini; each has a switch
-- MeterWg<name> in Clock.ini. The Clock is not listed: it holds
-- these settings, so turning it off would leave no way back.
local WIDGETS = { 'System', 'Network', 'Music', 'Calendar', 'Tasks', 'Memo' }

local themes = {}
local c = {}       -- colours
local g = {}       -- geometry
local view = 'clock'
local widgetOn = {}
local ZOrder

local function var(name, default) return SKIN:GetVariable(name, default or '') end
local function num(name)
  return SKIN:ParseFormula(SKIN:ReplaceVariables('#' .. name .. '#')) or 0
end
local function set(meter, option, value)
  SKIN:Bang('!SetOption', meter, option, tostring(value))
end

local function viewFile() return var('@') .. 'Cache\\clock.view' end

local function readThemeColors(name)
  local f = io.open(var('@') .. 'Themes\\' .. name .. '.inc', 'r')
  if not f then return nil end
  local s = f:read('*a')
  f:close()
  local bg = s:match('\nColorBgRGB%s*=%s*([%d,%s]+)')
  local accent = s:match('\nColorAccent%s*=%s*([%d,%s]+)')
  if not bg or not accent then return nil end
  bg = bg:gsub('%s', '')
  accent = accent:gsub('%s', '')
  return { bg = bg .. ',255', accent = accent }
end

-- Rounded pill; selected = accent tint + primary text.
local function pill(shapeMeter, textMeter, selected)
  local fill = selected and c.accentDim or c.bgAlt
  local stroke = selected and c.accent or c.border
  set(shapeMeter, 'Shape', string.format(
    'Rectangle 0.5,0.5,%.2f,%.2f,%.2f | Fill Color %s | StrokeWidth 1 | Stroke Color %s',
    g.pillW - 1, g.pillH - 1, (g.pillH - 1) / 2, fill, stroke))
  set(textMeter, 'FontColor', selected and c.text or c.secondary)
end

local function toggle(meter, on)
  local r = g.trackH / 2
  local knobR = r - 3 * g.scale
  local cx = on and (g.trackW - r) or r
  set(meter, 'Shape', string.format(
    'Rectangle 0.5,0.5,%.2f,%.2f,%.2f | Fill Color %s | StrokeWidth 1 | Stroke Color %s',
    g.trackW - 1, g.trackH - 1, r - 0.5, on and c.accent or c.bgAlt, on and c.accent or c.border))
  set(meter, 'Shape2', string.format('Ellipse %.2f,%.2f,%.2f | Fill Color %s | StrokeWidth 0',
    cx, r, knobR, on and c.onAccent or c.secondary))
end

local function widgetConfig(name) return var('ROOTCONFIG') .. '\\' .. name end

-- Reads Active of each widget from Rainmeter.ini (UTF-16 LE; the
-- names are ASCII, so dropping the zero bytes is enough). 0 = off,
-- any other number = the loaded .ini. A widget without a readable
-- value keeps its state, in case Rainmeter is writing the file.
-- Returns true when something changed.
local function readWidgets()
  local f = io.open(var('SETTINGSPATH') .. 'Rainmeter.ini', 'rb')
  if not f then return false end
  local s = f:read('*a')
  f:close()
  s = s:gsub('%z', '')
  local changed = false
  for _, name in ipairs(WIDGETS) do
    local config = widgetConfig(name):gsub('%p', '%%%0')
    local section = s:match('%[' .. config .. '%]([^%[]*)')
    local active = section and section:match('[\r\n]Active=(%d+)')
    local on = widgetOn[name] or false
    if active then on = active ~= '0' end
    if on ~= widgetOn[name] then
      widgetOn[name] = on
      changed = true
    end
  end
  return changed
end

local function drawWidgets()
  for _, name in ipairs(WIDGETS) do
    toggle('MeterWg' .. name, widgetOn[name])
    SKIN:Bang('!UpdateMeter', 'MeterWg' .. name)
  end
end

-- Settings controls. Shows the swatches of existing themes only.
local function drawSettings()
  local current = var('Theme', 'Brown')
  for i = 1, MAX_THEMES do
    local t = themes[i]
    local sw, name = 'MeterSw' .. i, 'MeterSwName' .. i
    if t then
      local r = g.swD / 2
      set(sw, 'Shape', string.format('Ellipse %.2f,%.2f,%.2f | Fill Color %s | StrokeWidth 1 | Stroke Color %s',
        r + 3, r + 3, r, t.colors.bg, c.border))
      set(sw, 'Shape2', string.format('Ellipse %.2f,%.2f,%.2f | Fill Color %s | StrokeWidth 0',
        r + 3, r + 3, r * 0.42, t.colors.accent))
      if t.name == current then
        set(sw, 'Shape3', string.format('Ellipse %.2f,%.2f,%.2f | Fill Color 0,0,0,0 | StrokeWidth %.2f | Stroke Color %s',
          r + 3, r + 3, r + 2, 1.6 * g.scale, c.accent))
        set(name, 'FontColor', c.text)
      else
        set(sw, 'Shape3', '')
        set(name, 'FontColor', c.secondary)
      end
      set(name, 'Text', t.name)
      SKIN:Bang('!ShowMeter', sw)
      SKIN:Bang('!ShowMeter', name)
    else
      SKIN:Bang('!HideMeter', sw)
      SKIN:Bang('!HideMeter', name)
    end
  end

  local alpha = tonumber(var('BgAlpha', '217')) or 217
  for i, a in ipairs(ALPHAS) do
    pill('MeterOp' .. i, 'MeterOpText' .. i, alpha == a)
  end

  toggle('MeterT24', var('Use24h', '1') == '1')
  toggle('MeterTSec', var('ShowSeconds', '1') == '1')

  local mon = var('WeekStart', 'Mon'):lower() ~= 'sun'
  pill('MeterWs1', 'MeterWsText1', mon)
  pill('MeterWs2', 'MeterWsText2', not mon)

  local fahrenheit = var('TempUnit', 'C'):upper() == 'F'
  pill('MeterTu1', 'MeterTuText1', not fahrenheit)
  pill('MeterTu2', 'MeterTuText2', fahrenheit)

  readWidgets()
  drawWidgets()
end

local function applyView()
  local settings = view == 'settings'
  SKIN:Bang('!SetVariable', 'CardH', tostring(settings and g.cardHSet or g.cardHClock))
  -- The settings view is taller and may cover the card below it.
  if settings then ZOrder.Raise('clock') else ZOrder.Restore('clock') end
  if settings then
    SKIN:Bang('!HideMeterGroup', 'ClockView')
    SKIN:Bang('!ShowMeter', 'MeterSetView')
    SKIN:Bang('!ShowMeterGroup', 'SetView')
    -- After ShowMeterGroup: the swatches of missing themes hide again.
    drawSettings()
  else
    SKIN:Bang('!HideMeterGroup', 'SetView')
    SKIN:Bang('!HideMeter', 'MeterSetView')
    SKIN:Bang('!ShowMeterGroup', 'ClockView')
    if var('Use24h', '1') == '1' then SKIN:Bang('!HideMeter', 'MeterAmPm') end
    if var('ShowSeconds', '1') ~= '1' then SKIN:Bang('!HideMeter', 'MeterSeconds') end
  end
  SKIN:Bang('!UpdateMeter', '*')
  SKIN:Bang('!Redraw')
end

local function writeViewFile(s)
  local f = io.open(viewFile(), 'w')
  if f then
    f:write(s)
    f:close()
  end
end

local function write(key, value)
  SKIN:Bang('!WriteKeyValue', 'Variables', key, tostring(value), var('@') .. 'Variables.inc')
end

-- Refresh the suite; this card reopens in the settings view.
local function applyAll()
  writeViewFile('settings')
  SKIN:Bang('!RefreshGroup', 'MyWindowWidget')
end

function Initialize()
  ZOrder = dofile(var('@') .. 'Scripts\\ZOrder.lua')
  c.text = var('ColorTextPrimary')
  c.secondary = var('ColorTextSecondary')
  c.accent = var('ColorAccent')
  c.accentDim = var('ColorAccentDim')
  c.onAccent = var('ColorOnAccent')
  c.bgAlt = var('ColorBgAlt')
  c.border = var('ColorBorder')

  g.scale = num('Scale')
  g.swD = num('SwD')
  g.pillW = num('PillW')
  g.pillH = num('PillH')
  g.trackW = num('TrackW')
  g.trackH = num('TrackH')
  g.cardHClock = num('CardHClock')
  g.cardHSet = num('CardHSet')

  local f = io.open(viewFile(), 'r')
  if f then
    if (f:read('*l') or '') == 'settings' then view = 'settings' end
    f:close()
    writeViewFile('')
  end

  themes = {}
  for name in var('ThemeList', 'Brown'):gmatch('[^|]+') do
    name = name:match('^%s*(.-)%s*$')
    local colors = name ~= '' and readThemeColors(name)
    if colors and #themes < MAX_THEMES then
      themes[#themes + 1] = { name = name, colors = colors }
    end
  end
end

local started = false
function Update()
  if not started then
    -- Meters exist now (not yet in Initialize).
    started = true
    applyView()
  elseif view == 'settings' and readWidgets() then
    drawWidgets()
    SKIN:Bang('!Redraw')
  end
  return 0
end

function OpenSettings()
  view = 'settings'
  applyView()
end

function CloseSettings()
  view = 'clock'
  applyView()
end

function SetTheme(i)
  local t = themes[i]
  if not t or t.name == var('Theme') then return end
  write('Theme', t.name)
  applyAll()
end

function SetAlpha(a)
  a = math.max(0, math.min(255, math.floor(tonumber(a) or 217)))
  write('BgAlpha', a)
  write('BgAlphaHover', math.min(255, a + 18))
  applyAll()
end

function Toggle(key)
  if key ~= 'Use24h' and key ~= 'ShowSeconds' then return end
  write(key, var(key, '1') == '1' and 0 or 1)
  applyAll()
end

function SetWeekStart(v)
  if v ~= 'Mon' and v ~= 'Sun' then return end
  write('WeekStart', v)
  applyAll()
end

function SetTempUnit(v)
  if v ~= 'C' and v ~= 'F' then return end
  write('TempUnit', v)
  applyAll()
end

-- !ToggleConfig acts on the real state, so a switch that is a moment
-- behind (tray change, fast double click) cannot cause a bang on a
-- skin that is not loaded. The next Update() corrects the display.
function ToggleWidget(name)
  for _, w in ipairs(WIDGETS) do
    if w == name then
      SKIN:Bang('!ToggleConfig', widgetConfig(name), name .. '.ini')
      widgetOn[name] = not widgetOn[name]
      drawWidgets()
      SKIN:Bang('!Redraw')
      return
    end
  end
end
