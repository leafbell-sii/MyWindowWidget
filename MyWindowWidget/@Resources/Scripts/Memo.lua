-- =============================================================
--  MyWindowWidget - Memo controller (Memo\Memo.ini)
--  ENCODING: this file is saved as UTF-16 LE (with BOM) on purpose,
--  like Tasks.lua. Rainmeter then runs it in Unicode mode, so memo
--  text and file names are UTF-8 inside Lua.
--
--  Files. Lua's io.open cannot open a path with non-ASCII
--  characters (checked 2026-11-25: a Korean file name fails, the
--  string reaching fopen is UTF-8). So Lua only reads and writes
--  ASCII-named files in @Resources\Cache, and cmd.exe (RunCommand
--  MeasureRun, one command at a time, the rest queued) copies them
--  from / to the memo folder:
--    memo.in     copy of the memo being loaded
--    memo.out    text being saved, written right before the copy
--    memo.list   "dir /b" of the memo folder (cmd /U: UTF-16 LE)
--    memo.pick   folder chosen in the dialog (Memo.ps1, UTF-8)
--    memo.state  current memo and the view mode chosen per memo
--                (UTF-8, tab separated)
--  Memo names never contain " or % (checked here), so they can be
--  put on the cmd.exe command line in double quotes.
--
--  Text: UTF-8 (a BOM is kept if the file had one). UTF-16 files
--  are read and written back as UTF-16. Anything else (ANSI) is
--  shown read-only so it is not damaged.
--
--  Changes made in another app: MeasureWatch (FileView) is told to
--  re-read the memo file every MemoCheckSeconds; when its date or
--  size changes, the memo is loaded again.
--
--  Bangs (from the skin): Scroll(d), RowClick(i), MarkClick(i),
--  AddClick(), ShowList(), ShowSettings(), Close(), ToggleMode(),
--  NewMemo(), OpenRename(), OpenExternal(), Submit(text),
--  Pick(which), BackupOff(), OpenFolder(which), ToggleOpaque(),
--  Hover(on), OnDone(), OnPicked()
--
--  Solid card: MemoOpaque=1 draws this card at 100% opacity whatever
--  the suite BgAlpha is. The card fill is the variable BgFill (as in
--  every skin), so the hover actions come here instead of #HoverIn#.
-- =============================================================

local MAX_ROWS = 31         -- MeterRow/MarkN in Memo.ini (30 lines + the add row)
local BUSY_LIMIT = 45       -- seconds; MeasureRun Timeout is 30
local SCROLL_STEP = 3
local NOTICE_SECONDS = 6

local cfg, c = {}, {}
local view = 'memo'         -- memo | list | settings
local memoDir, backupDir, editor = '', '', ''
local files = {}            -- names in memoDir, newest first
local listed = false        -- files read at least once
local current               -- name of the memo shown
local lines = {}            -- raw lines of the current memo
local info = { bom = false, utf16 = false, eol = '\r\n', trailing = true, readonly = false }
local loaded = false        -- current memo read from disk
local version = 0           -- bumped when lines are replaced from disk
local modes = {}            -- name -> 'md' | 'txt'
local top, listTop = 1, 1   -- first visible line / file
local rowMap = {}           -- row -> line / file index, or 'add' / 'new' / 'note'
local rowY = {}             -- row -> y of its centre
local input                 -- what the text box is open for
local queue, running, runSince = {}, nil, 0
local picking               -- 'memo' | 'backup' while the dialog is open
local watchBase             -- 'date|size' of the memo as last seen
local watchMissing = 0
local lastWatch = 0
local lastBackup = {}       -- name -> os.time() of the last backup run
local notice, noticeUntil, noticeShown = '', 0, nil
local opaque = false        -- MemoOpaque
local hovered = false
local started = false

-- ---- small helpers ------------------------------------------

local function var(name, default) return SKIN:GetVariable(name, default or '') end
local function num(name)
  return SKIN:ParseFormula(SKIN:ReplaceVariables('#' .. name .. '#')) or 0
end
local function trim(s) return ((s or ''):match('^%s*(.-)%s*$')) end
local function set(meter, option, value)
  SKIN:Bang('!SetOption', meter, option, tostring(value))
end
-- User text for Text / ToolTipText / DefaultValue / InlinePattern:
-- Rainmeter expands #Name# in it, once in the bang and once more in
-- the meter, so the #*Name*# escape is used up by the first pass
-- (checked 2026-11-25 by text width: "#Scale#" and "#*Scale*#" were
-- both drawn as "(1.25*1)"). A zero width space after every # keeps
-- it from looking like a variable; unlit() removes it again from
-- text typed into the box.
local ZWSP = '\226\128\139'
local function lit(s)
  return (tostring(s):gsub('#', '#' .. ZWSP))
end
local function unlit(s)
  return (s:gsub('#' .. ZWSP, '#'))
end
local function show(meter, on)
  SKIN:Bang(on and '!ShowMeter' or '!HideMeter', meter)
end

local function cache(name) return var('@') .. 'Cache\\' .. name end

local function readFile(path)
  local f = io.open(path, 'rb')
  if not f then return nil end
  local s = f:read('*a')
  f:close()
  return s
end

local function writeFile(path, s)
  local f = io.open(path, 'wb')
  if not f then return false end
  f:write(s)
  f:close()
  return true
end

local function say(text)
  notice, noticeUntil = text, os.time() + NOTICE_SECONDS
end

local function extOf(name) return ((name or ''):match('%.([^%.]+)$') or ''):lower() end

local function q(s) return '"' .. s .. '"' end
local function memoPath(name) return memoDir .. '\\' .. name end

-- ---- UTF-8 / UTF-16 ----------------------------------------

local function utf8char(u)
  if u < 0x80 then return string.char(u) end
  if u < 0x800 then
    return string.char(0xC0 + math.floor(u / 0x40), 0x80 + u % 0x40)
  end
  if u < 0x10000 then
    return string.char(0xE0 + math.floor(u / 0x1000), 0x80 + math.floor(u / 0x40) % 0x40, 0x80 + u % 0x40)
  end
  return string.char(0xF0 + math.floor(u / 0x40000), 0x80 + math.floor(u / 0x1000) % 0x40,
    0x80 + math.floor(u / 0x40) % 0x40, 0x80 + u % 0x40)
end

local function fromUtf16(s)
  local out, i, n = {}, 1, #s
  while i + 1 <= n do
    local u = s:byte(i) + s:byte(i + 1) * 256
    i = i + 2
    if u >= 0xD800 and u <= 0xDBFF and i + 1 <= n then
      local u2 = s:byte(i) + s:byte(i + 1) * 256
      if u2 >= 0xDC00 and u2 <= 0xDFFF then
        u = 0x10000 + (u - 0xD800) * 0x400 + (u2 - 0xDC00)
        i = i + 2
      end
    end
    out[#out + 1] = utf8char(u)
  end
  return table.concat(out)
end

local function unit16(u)
  return string.char(u % 256, math.floor(u / 256))
end

local function toUtf16(s)
  local out = {}
  for ch in s:gmatch('[%z\1-\127\194-\244][\128-\191]*') do
    local b, n, u = ch:byte(1), #ch, 0
    if n == 1 then u = b
    elseif n == 2 then u = (b % 0x20) * 0x40 + ch:byte(2) % 0x40
    elseif n == 3 then u = (b % 0x10) * 0x1000 + (ch:byte(2) % 0x40) * 0x40 + ch:byte(3) % 0x40
    else u = (b % 0x08) * 0x40000 + (ch:byte(2) % 0x40) * 0x1000 + (ch:byte(3) % 0x40) * 0x40 + ch:byte(4) % 0x40 end
    if u >= 0x10000 then
      u = u - 0x10000
      out[#out + 1] = unit16(0xD800 + math.floor(u / 0x400)) .. unit16(0xDC00 + u % 0x400)
    else
      out[#out + 1] = unit16(u)
    end
  end
  return table.concat(out)
end

local function validUtf8(s)
  local i, n = 1, #s
  while i <= n do
    local b = s:byte(i)
    local len = (b < 0x80 and 1) or (b >= 0xC2 and b <= 0xDF and 2) or
      (b >= 0xE0 and b <= 0xEF and 3) or (b >= 0xF0 and b <= 0xF4 and 4) or 0
    if len == 0 then return false end
    for k = 1, len - 1 do
      local b2 = s:byte(i + k)
      if not b2 or b2 < 0x80 or b2 > 0xBF then return false end
    end
    i = i + len
  end
  return true
end

-- ---- settings -------------------------------------------------

-- Variables.inc must stay ASCII (Rainmeter reads it as ANSI), so a
-- folder path is stored with %XX (UTF-8 bytes) for anything else.
-- %NAME% environment variables are expanded.
local function decodePath(s)
  s = trim(s)
  s = s:gsub('%%([%a_][%w_]*)%%', function(n) return os.getenv(n) or ('%' .. n .. '%') end)
  s = s:gsub('%%(%x%x)', function(h) return string.char(tonumber(h, 16)) end)
  s = s:gsub('[/\\]+$', '')
  -- "D:" alone would mean the current folder on D:.
  if s:match('^%a:$') then s = s .. '\\.' end
  return s
end

local function encodePath(s)
  return (s:gsub('[%%\128-\255]', function(ch) return string.format('%%%02X', ch:byte()) end))
end

local function writeVar(key, value)
  SKIN:Bang('!SetVariable', key, value)
  SKIN:Bang('!WriteKeyValue', 'Variables', key, value, var('@') .. 'Variables.inc')
end

local function readSettings()
  memoDir = decodePath(var('MemoFolder'))
  if memoDir == '' then memoDir = var('@') .. 'Memos' end
  backupDir = decodePath(var('MemoBackupFolder'))
  editor = trim(var('MemoEditor')):gsub('"', '')
end

local function loadState()
  modes = {}
  local s = readFile(cache('memo.state'))
  if not s then return end
  for line in s:gmatch('[^\n]+') do
    local k, a, b = line:gsub('\r$', ''):match('^([^\t]*)\t?([^\t]*)\t?([^\t]*)$')
    if k == 'current' and a ~= '' then current = a
    elseif k == 'mode' and (b == 'md' or b == 'txt') then modes[a] = b end
  end
end

local function saveState()
  local out = { 'current\t' .. (current or '') }
  for name, m in pairs(modes) do out[#out + 1] = 'mode\t' .. name .. '\t' .. m end
  writeFile(cache('memo.state'), table.concat(out, '\n') .. '\n')
end

local function modeOf(name)
  if not name then return 'md' end
  return modes[name] or (extOf(name) == 'txt' and 'txt' or 'md')
end

-- ---- names ----------------------------------------------------

local function validName(n)
  if n == '' or #n > 200 then return false end
  if n:find('[%c"%%<>|%*%?/\\:]') then return false end
  if n:match('[%. ]$') or n:match('^%.') then return false end
  return true
end

-- Adds .md unless the name already ends in .md or .txt.
local function withExt(n)
  n = trim(n)
  local e = extOf(n)
  if e ~= 'md' and e ~= 'txt' then n = n .. '.md' end
  return n
end

local function findFile(name)
  local low = name:lower()
  for i, f in ipairs(files) do
    if f:lower() == low then return i end
  end
  return nil
end

-- ---- memo text ------------------------------------------------

local function parseText(s)
  info = { bom = false, utf16 = false, eol = '\r\n', trailing = true, readonly = false }
  if s:sub(1, 2) == '\255\254' then
    info.utf16 = true
    s = fromUtf16(s:sub(3))
  elseif s:sub(1, 3) == '\239\187\191' then
    info.bom = true
    s = s:sub(4)
  end
  if not info.utf16 and not validUtf8(s) then info.readonly = true end
  if s ~= '' and not s:find('\r\n', 1, true) and s:find('\n', 1, true) then info.eol = '\n' end
  local out = {}
  if s ~= '' then
    info.trailing = s:sub(-1) == '\n'
    for line in (s .. (info.trailing and '' or '\n')):gmatch('([^\n]*)\n') do
      out[#out + 1] = (line:gsub('\r$', ''))
    end
  end
  return out
end

local function buildText()
  local s = table.concat(lines, info.eol)
  if #lines > 0 and info.trailing then s = s .. info.eol end
  if info.utf16 then return '\255\254' .. toUtf16(s) end
  if info.bom then return '\239\187\191' .. s end
  return s
end

local function sameLines(a, b)
  if #a ~= #b then return false end
  for i = 1, #a do
    if a[i] ~= b[i] then return false end
  end
  return true
end

-- ---- Markdown (one line at a time) -----------------------------

local function parseMd(raw, fence)
  if raw:match('^%s*```') then return { kind = 'fence', text = raw, indent = 0 } end
  if fence then return { kind = 'code', text = raw, indent = 0 } end
  local lead, rest = raw:match('^([ \t]*)(.*)$')
  local width = 0
  for ch in lead:gmatch('.') do width = width + (ch == '\t' and 4 or 1) end
  local indent = math.min(6, math.floor(width / 2))
  if rest == '' then return { kind = 'empty', text = '', indent = 0 } end
  local h, ht = rest:match('^(#+)%s+(.*)$')
  if h and #h <= 6 then return { kind = 'heading', level = #h, text = ht, indent = 0 } end
  if rest:match('^%-%-%-+%s*$') or rest:match('^%*%*%*+%s*$') or rest:match('^___+%s*$') then
    return { kind = 'rule', text = '', indent = 0 }
  end
  local mark, ct = rest:match('^[-*+]%s+%[([ xX])%]%s?(.*)$')
  if mark then return { kind = 'check', checked = mark ~= ' ', text = ct, indent = indent } end
  local bt = rest:match('^[-*+]%s+(.*)$')
  if bt then return { kind = 'bullet', text = bt, indent = indent } end
  local qt = rest:match('^>%s?(.*)$')
  if qt then return { kind = 'quote', text = qt, indent = indent } end
  return { kind = 'text', text = rest, indent = indent }
end

-- One spec per line; code fences need the lines above.
local function specs()
  local out = {}
  local md = modeOf(current) == 'md'
  local fence = false
  for i, raw in ipairs(lines) do
    if md then
      local sp = parseMd(raw, fence)
      if sp.kind == 'fence' then fence = not fence end
      out[i] = sp
    else
      out[i] = { kind = 'plain', text = raw, indent = 0 }
    end
  end
  -- One more row right after the last line (the first row of an empty
  -- memo), so adding happens where the text ends.
  if current and loaded then
    if info.readonly then
      out[#out + 1] = { kind = 'note', text = 'Read-only: not UTF-8. Edit it in another app.', indent = 0 }
    else
      out[#out + 1] = { kind = 'add', text = '+ Add a line', indent = 0 }
    end
  end
  return out
end

local function rowHeight(sp)
  return (sp.kind == 'heading' and sp.level == 1) and cfg.rowHL or cfg.rowH
end

-- Last first line that still fills the body.
local function maxTop(sp)
  local h, i = 0, #sp
  while i >= 1 do
    h = h + rowHeight(sp[i])
    if h > cfg.bodyH then return math.min(#sp, i + 1) end
    i = i - 1
  end
  return 1
end

-- Escapes a literal for InlinePattern (PCRE).
local function reEscape(s)
  return (s:gsub('[%^%$%(%)%%%.%[%]%*%+%-%?%{%}|\\/#]', '\\%0'))
end

-- **bold** -> bold text without the stars, plus the bold parts.
local function stripBold(t)
  local parts = {}
  t = t:gsub('%*%*(.-)%*%*', function(s)
    if s ~= '' and #parts < 4 then parts[#parts + 1] = s end
    return s
  end)
  return t, parts
end

-- ---- card opacity -------------------------------------------------

local function cardAlpha(hover)
  if opaque then return 255 end
  return math.floor(num(hover and 'BgAlphaHover' or 'BgAlpha'))
end

-- Card fill now (hover or not) and the card art with it.
local function applyAlpha()
  local a = cardAlpha(hovered)
  SKIN:Bang('!SetVariable', 'BgFill', var('ColorBgRGB') .. ',' .. a)
  if started then
    local art = cardAlpha(false)
    set('MeterCardTexture', 'ImageAlpha', art)
    set('MeterCardTrim', 'ImageAlpha', art)
    SKIN:Bang('!UpdateMeter', 'MeterBg')
    SKIN:Bang('!UpdateMeter', 'MeterCardTexture')
    SKIN:Bang('!UpdateMeter', 'MeterCardTrim')
  end
end

-- ---- drawing --------------------------------------------------

local function clearInline(meter)
  for k = 1, 5 do
    local n = k == 1 and '' or tostring(k)
    set(meter, 'InlineSetting' .. n, '')
    set(meter, 'InlinePattern' .. n, '')
  end
end

local function hideRow(r)
  show('MeterRow' .. r, false)
  show('MeterMark' .. r, false)
end

local NO_SHAPE = 'Rectangle 0,0,0,0 | Fill Color 0,0,0,0 | StrokeWidth 0'

local function drawMark(r, sp, x, y)
  local m = 'MeterMark' .. r
  local ic = cfg.ic
  if sp.kind == 'check' then
    local b = ic * 0.86
    set(m, 'X', x)
    set(m, 'Y', y - b / 2)
    set(m, 'Shape', string.format(
      'Rectangle 0.75,0.75,%.2f,%.2f,%.2f | Fill Color %s | StrokeWidth %.2f | Stroke Color %s',
      b - 1.5, b - 1.5, b * 0.22, sp.checked and c.accent or '0,0,0,1', cfg.strokeW,
      sp.checked and c.accent or c.secondary))
    if sp.checked then
      set(m, 'Tick', string.format('%.2f,%.2f | LineTo %.2f,%.2f | LineTo %.2f,%.2f',
        b * 0.26, b * 0.52, b * 0.43, b * 0.69, b * 0.74, b * 0.34))
      set(m, 'Shape2', 'Path Tick | Fill Color 0,0,0,0 | StrokeWidth ' .. cfg.strokeW ..
        ' | Stroke Color ' .. c.onAccent .. ' | StrokeStartCap Round | StrokeEndCap Round | StrokeLineJoin Round')
    else
      set(m, 'Shape2', NO_SHAPE)
    end
    show(m, true)
  elseif sp.kind == 'bullet' then
    local d = ic * 0.3
    set(m, 'X', x + ic * 0.3)
    set(m, 'Y', y - d / 2)
    set(m, 'Shape', string.format('Ellipse %.2f,%.2f,%.2f | Fill Color %s | StrokeWidth 0',
      d / 2, d / 2, d / 2, c.secondary))
    set(m, 'Shape2', NO_SHAPE)
    show(m, true)
  elseif sp.kind == 'rule' then
    set(m, 'X', x)
    set(m, 'Y', math.floor(y))
    set(m, 'Shape', string.format('Rectangle 0,0,%.2f,1 | Fill Color %s | StrokeWidth 0',
      cfg.cardW - x - cfg.pad - cfg.scrollW, c.border))
    set(m, 'Shape2', NO_SHAPE)
    show(m, true)
  elseif sp.kind == 'current' then
    local d = ic * 0.36
    set(m, 'X', x + (ic - d) / 2)
    set(m, 'Y', y - d / 2)
    set(m, 'Shape', string.format('Ellipse %.2f,%.2f,%.2f | Fill Color %s | StrokeWidth 0',
      d / 2, d / 2, d / 2, c.accent))
    set(m, 'Shape2', NO_SHAPE)
    show(m, true)
  else
    show(m, false)
  end
end

-- Row r shows spec sp centred on y, h tall.
local function drawRow(r, sp, y, h)
  local t = 'MeterRow' .. r
  local x = cfg.pad + sp.indent * cfg.indentW
  local hasMark = sp.kind == 'check' or sp.kind == 'bullet' or sp.kind == 'current'
  drawMark(r, sp, x, y)
  if hasMark then x = x + cfg.markW end

  local text, bold = sp.text, {}
  if sp.kind ~= 'plain' and sp.kind ~= 'code' and sp.kind ~= 'fence' and sp.kind ~= 'file' and sp.kind ~= 'current' then
    text, bold = stripBold(text)
  end
  local size, weight, color, style = cfg.fontM, cfg.weightNormal, c.text, 'Normal'
  if sp.kind == 'heading' then
    weight = cfg.weightTitle
    if sp.level == 1 then size = cfg.fontL
    elseif sp.level == 2 then color = c.accent
    else color = c.secondary end
  elseif sp.kind == 'check' and sp.checked then color = c.muted
  elseif sp.kind == 'quote' then color, style = c.secondary, 'Italic'
  elseif sp.kind == 'code' or sp.kind == 'fence' then color = c.secondary
  elseif sp.kind == 'current' then color = c.accent
  elseif sp.kind == 'add' then color = c.muted
  elseif sp.kind == 'note' then color = c.secondary
  end

  set(t, 'X', x)
  set(t, 'Y', y)
  set(t, 'W', math.max(1, cfg.cardW - cfg.pad - cfg.scrollW - x))
  set(t, 'H', h)
  set(t, 'Text', lit(text:gsub('\t', '    ')))
  set(t, 'ToolTipText', #sp.text > 30 and lit(sp.text) or '')
  set(t, 'FontSize', size)
  set(t, 'FontWeight', weight)
  set(t, 'FontColor', color)
  set(t, 'StringStyle', style)
  clearInline(t)
  if sp.kind == 'check' and sp.checked then
    set(t, 'InlineSetting', 'Strikethrough')
    set(t, 'InlinePattern', '.*')
  end
  for k, part in ipairs(bold) do
    set(t, 'InlineSetting' .. (k + 1), 'Weight | ' .. cfg.weightBold)
    set(t, 'InlinePattern' .. (k + 1), reEscape(lit(part)))
  end
  show(t, true)
end

local function drawScroll(first, count, visible)
  if count <= visible then
    show('MeterScroll', false)
    return
  end
  local h = math.max(cfg.rowH, cfg.bodyH * visible / count)
  local y = cfg.bodyY + (cfg.bodyH - h) * (first - 1) / math.max(1, count - visible)
  set('MeterScroll', 'Y', math.floor(y))
  set('MeterScroll', 'Shape', string.format(
    'Rectangle 0,0,%.2f,%.2f,%.2f | Fill Color %s | StrokeWidth 0', cfg.scrollW, h, cfg.scrollW / 2, c.border))
  show('MeterScroll', true)
end

local function statusText()
  if os.time() < noticeUntil then return notice end
  if running and running.saving then return 'Saving…' end
  for _, it in ipairs(queue) do
    if it.saving then return 'Saving…' end
  end
  return ''
end

local function drawStatus()
  local s = statusText()
  if s == noticeShown then return false end
  noticeShown = s
  set('MeterStatus', 'Text', lit(s))
  show('MeterStatus', s ~= '')
  return true
end

local function drawMemo()
  local sp = specs()
  local mt = maxTop(sp)
  top = math.max(1, math.min(top, mt))
  local r, y, i = 0, cfg.bodyY, top
  rowMap = {}
  while i <= #sp and r < MAX_ROWS do
    local h = rowHeight(sp[i])
    if y + h > cfg.bodyY + cfg.bodyH + 0.5 then break end
    r = r + 1
    rowMap[r], rowY[r] = (i <= #lines) and i or sp[i].kind, y + h / 2
    drawRow(r, sp[i], y + h / 2, h)
    y = y + h
    i = i + 1
  end
  for k = r + 1, MAX_ROWS do hideRow(k) end
  drawScroll(top, #sp, r)

  local empty = ''
  if not current then
    empty = listed and 'No memos yet. Click + to start one.' or 'Loading…'
  elseif not loaded then
    empty = 'Loading…'
  end
  set('MeterEmpty', 'Text', empty)
end

local function drawList()
  local visible = math.floor(cfg.bodyH / cfg.rowH)
  -- The files, then "+ New memo" right after the last one.
  local count = listed and #files + 1 or 0
  listTop = math.max(1, math.min(listTop, count - visible + 1))
  rowMap = {}
  local r = 0
  for i = listTop, math.min(count, listTop + visible - 1) do
    if r >= MAX_ROWS then break end
    r = r + 1
    local sp
    if i <= #files then
      rowMap[r] = i
      sp = { kind = files[i] == current and 'current' or 'file', text = files[i], indent = 0 }
    else
      rowMap[r] = 'new'
      sp = { kind = 'add', text = '+ New memo', indent = 0 }
    end
    rowY[r] = cfg.bodyY + (r - 0.5) * cfg.rowH
    drawRow(r, sp, rowY[r], cfg.rowH)
    if sp.kind ~= 'current' then
      -- Keep the names in one column with the marked current memo.
      set('MeterRow' .. r, 'X', cfg.pad + cfg.markW)
      set('MeterRow' .. r, 'W', cfg.cardW - 2 * cfg.pad - cfg.markW - cfg.scrollW)
    end
  end
  for k = r + 1, MAX_ROWS do hideRow(k) end
  drawScroll(listTop, count, r)
  set('MeterEmpty', 'Text', #files == 0 and (listed and 'No memos in this folder.' or 'Loading…') or '')
end

local function drawSwitch(meter, on)
  local r = cfg.trackH / 2
  local knobR = r - 3 * cfg.scale
  local cx = on and (cfg.trackW - r) or r
  set(meter, 'Shape', string.format(
    'Rectangle 0.5,0.5,%.2f,%.2f,%.2f | Fill Color %s | StrokeWidth 1 | Stroke Color %s',
    cfg.trackW - 1, cfg.trackH - 1, r - 0.5, on and c.accent or c.bgAlt, on and c.accent or c.border))
  set(meter, 'Shape2', string.format('Ellipse %.2f,%.2f,%.2f | Fill Color %s | StrokeWidth 0',
    cx, r, knobR, on and c.onAccent or c.secondary))
end

local function drawSettings()
  drawSwitch('MeterSetSolid', opaque)
  for k = 1, MAX_ROWS do hideRow(k) end
  show('MeterScroll', false)
  set('MeterEmpty', 'Text', '')
  set('MeterSetFolderPath', 'Text', lit(memoDir))
  set('MeterSetFolderPath', 'ToolTipText', lit(memoDir))
  set('MeterSetBackupPath', 'Text', backupDir ~= '' and lit(backupDir) or 'Off')
  set('MeterSetBackupPath', 'ToolTipText', lit(backupDir))
  set('MeterSetBackupPath', 'FontColor', backupDir ~= '' and c.text or c.secondary)
  set('MeterBtnBackupOffText', 'FontColor', backupDir ~= '' and c.text or c.muted)
  set('MeterSetBackupNote', 'Text', string.format(
    'Copied on save, every %d min at most. Keeps %d per memo.', cfg.backupMinutes, cfg.backupKeep))
  set('MeterSetEditorPath', 'Text', editor ~= '' and lit(editor) or 'Default app for the file type')
  set('MeterSetEditorPath', 'ToolTipText', lit(editor))
end

local function draw()
  local memo = view == 'memo'
  SKIN:Bang(memo and '!ShowMeterGroup' or '!HideMeterGroup', 'MemoHead')
  SKIN:Bang(memo and '!HideMeterGroup' or '!ShowMeterGroup', 'PanelHead')
  SKIN:Bang(view == 'settings' and '!ShowMeterGroup' or '!HideMeterGroup', 'SetView')

  if memo then
    set('MeterName', 'Text', lit(current or 'Memo'))
    set('MeterName', 'ToolTipText', current and lit('Rename ' .. current) or '')
    set('MeterMode', 'Text', modeOf(current) == 'md' and 'MD' or 'TXT')
    drawMemo()
  elseif view == 'list' then
    set('MeterPanelTitle', 'Text', 'Memos' .. (listed and (' (' .. #files .. ')') or ''))
    drawList()
  else
    set('MeterPanelTitle', 'Text', 'Memo settings')
    drawSettings()
  end
  noticeShown = nil
  drawStatus()
  SKIN:Bang('!UpdateMeter', '*')
  SKIN:Bang('!Redraw')
end

-- ---- commands (one at a time) -----------------------------------

local function start(item)
  running, runSince = item, os.time()
  if item.content then writeFile(cache('memo.out'), item.content) end
  if item.before then item.before() end
  set('MeasureRun', 'Parameter', item.cmd)
  SKIN:Bang('!UpdateMeasure', 'MeasureRun')
  SKIN:Bang('!CommandMeasure', 'MeasureRun', 'Run')
end

local function enqueue(item)
  if running then
    queue[#queue + 1] = item
  else
    start(item)
  end
end

local function psCommand(action)
  return 'powershell.exe -NoProfile -NonInteractive -STA -ExecutionPolicy Bypass -File '
    .. q(var('@') .. 'Scripts\\Memo.ps1') .. ' -Action ' .. action
end

local function watch(name)
  set('MeasureWatch', 'Path', memoDir)
  set('MeasureWatch', 'WildcardSearch', name or 'memo.none')
  SKIN:Bang('!CommandMeasure', 'MeasureWatch', 'Update')
  watchBase, watchMissing, lastWatch = nil, 0, os.time()
end

local load

-- dir /b of the memo folder, newest first (creates the folder).
local function list(after)
  enqueue {
    cmd = '(if not exist ' .. q(memoDir .. '\\') .. ' mkdir ' .. q(memoDir) .. ') & dir /b /a-d /o-d '
      .. q(memoDir) .. ' > ' .. q(cache('memo.list')) .. ' 2>nul',
    before = function() os.remove(cache('memo.list')) end,
    done = function()
      local s = readFile(cache('memo.list')) or ''
      if s:sub(1, 2) == '\255\254' then s = s:sub(3) end
      s = fromUtf16(s)
      files = {}
      for name in s:gmatch('[^\r\n]+') do
        local e = extOf(name)
        if (e == 'md' or e == 'txt') and validName(name) then files[#files + 1] = name end
      end
      listed = true
      if after then after() end
    end,
  }
end

-- Loads the memo; quiet = do not report when nothing changed.
load = function(name, quiet)
  enqueue {
    cmd = 'copy /Y ' .. q(memoPath(name)) .. ' ' .. q(cache('memo.in')) .. ' >nul',
    before = function() os.remove(cache('memo.in')) end,
    done = function()
      if name ~= current then return end
      local s = readFile(cache('memo.in'))
      os.remove(cache('memo.in'))
      if not s then
        loaded, lines = false, {}
        say('Could not read the file')
        return
      end
      local new = parseText(s)
      local changed = not sameLines(new, lines)
      if changed then version = version + 1 end
      if loaded and changed and quiet then say('Updated from the file') end
      lines, loaded = new, true
      watch(name)
    end,
  }
end

local function openMemo(name)
  current, loaded, lines, top = name, false, {}, 1
  version = version + 1
  saveState()
  watch(name)
  if name then load(name, false) end
end

-- Picks the current memo after a listing.
local function settleCurrent()
  if current and findFile(current) then
    current = files[findFile(current)]
  else
    current = files[1]
  end
  openMemo(current)
end

local function backup(name)
  if backupDir == '' then return end
  local now = os.time()
  if now - (lastBackup[name] or 0) < cfg.backupMinutes * 60 then return end
  lastBackup[name] = now
  enqueue {
    cmd = psCommand('backup') .. ' -Source ' .. q(memoPath(name)) .. ' -Dest ' .. q(backupDir)
      .. ' -Keep ' .. cfg.backupKeep .. ' -MinMinutes ' .. cfg.backupMinutes,
  }
end

local function save()
  if not current or not loaded then return end
  local name = current
  watchBase = nil
  enqueue {
    cmd = 'copy /Y ' .. q(cache('memo.out')) .. ' ' .. q(memoPath(name)) .. ' >nul',
    content = buildText(),
    saving = true,
    done = function()
      watchBase = nil
      SKIN:Bang('!CommandMeasure', 'MeasureWatch', 'Update')
      backup(name)
    end,
  }
end

-- Lines may be edited when the memo is loaded and safe to write.
local function editable()
  if not current or not loaded then return false end
  if info.readonly then
    say('Read-only: not UTF-8')
    return false
  end
  return true
end

-- ---- the text box -----------------------------------------------

local function openInput(kind, y, default, extra)
  input = { kind = kind, version = version, line = extra, text = default }
  set('MeasureMemoInput', 'Y', math.floor(y - cfg.inputLineH / 2))
  set('MeasureMemoInput', 'DefaultValue', lit(default))
  SKIN:Bang('!UpdateMeasure', 'MeasureMemoInput')
  SKIN:Bang('!CommandMeasure', 'MeasureMemoInput', 'ExecuteBatch 1')
end

local function splitInput(s)
  local out = {}
  s = s:gsub('\r\n', '\n'):gsub('\r', '\n')
  for line in (s .. '\n'):gmatch('([^\n]*)\n') do out[#out + 1] = line end
  return out
end

local function createMemo(name)
  enqueue {
    cmd = 'if not exist ' .. q(memoPath(name)) .. ' copy /Y ' .. q(cache('memo.out')) .. ' ' .. q(memoPath(name)) .. ' >nul',
    content = '',
    done = function() end,
  }
  list(function()
    if findFile(name) then
      openMemo(files[findFile(name)])
      say('Created ' .. name)
    else
      say('Could not create the memo')
    end
  end)
end

local function renameMemo(old, new)
  enqueue {
    cmd = 'ren ' .. q(memoPath(old)) .. ' ' .. q(new),
  }
  list(function()
    if findFile(new) then
      if modes[old] then
        modes[new], modes[old] = modes[old], nil
      end
      lastBackup[new], lastBackup[old] = lastBackup[old], nil
      current = files[findFile(new)]
      saveState()
      watch(current)
      say('Renamed')
    else
      say('Could not rename')
      settleCurrent()
    end
  end)
end

-- ---- Rainmeter entry points ----------------------------------

function Initialize()
  cfg.scale = num('Scale')
  cfg.pad = num('Pad')
  cfg.gap = num('Gap')
  cfg.ic = num('Ic')
  cfg.strokeW = num('IconStrokeW')
  cfg.cardW = num('CardW')
  cfg.rowH = num('RowH')
  cfg.rowHL = num('RowHL')
  cfg.indentW = num('IndentW')
  cfg.markW = num('MarkW')
  cfg.scrollW = num('ScrollW')
  cfg.bodyY = num('BodyY')
  cfg.bodyH = num('BodyH')
  cfg.headCY = num('HeadCY')
  cfg.inputLineH = num('InputLineH')
  cfg.trackW = num('TrackW')
  cfg.trackH = num('TrackH')
  cfg.fontM = num('FontSizeM')
  cfg.fontL = num('FontSizeL')
  cfg.weightTitle = var('FontWeightTitle', '600')
  cfg.weightBold = var('FontWeightBold', '700')
  cfg.weightNormal = '400'
  cfg.checkEvery = math.max(1, tonumber(var('MemoCheckSeconds', '3')) or 3)
  cfg.backupMinutes = math.max(0, math.floor(tonumber(var('MemoBackupMinutes', '10')) or 10))
  cfg.backupKeep = math.max(1, math.floor(tonumber(var('MemoBackupKeep', '20')) or 20))
  c.text = var('ColorTextPrimary')
  c.secondary = var('ColorTextSecondary')
  c.muted = var('ColorTextMuted')
  c.accent = var('ColorAccent')
  c.border = var('ColorBorder')
  c.onAccent = var('ColorOnAccent')
  c.bgAlt = var('ColorBgAlt')

  opaque = var('MemoOpaque', '0') == '1'
  applyAlpha()
  readSettings()
  loadState()
end

function Update()
  local now = os.time()
  if not started then
    -- Meters exist now (not yet in Initialize).
    started = true
    applyAlpha()
    draw()
    list(settleCurrent)
    return 0
  end
  if running and now - runSince > BUSY_LIMIT then
    -- FinishAction never came (program could not start).
    running = nil
    if #queue > 0 then start(table.remove(queue, 1)) end
  end

  -- Changes made in another app.
  if view == 'memo' and current and loaded and not running and #queue == 0 then
    local count = SKIN:GetMeasure('MeasureWatchCount'):GetValue()
    local sig = SKIN:GetMeasure('MeasureWatchDate'):GetStringValue() .. '|'
      .. SKIN:GetMeasure('MeasureWatchSize'):GetStringValue()
    if count >= 1 then
      watchMissing = 0
      if watchBase == nil then
        watchBase = sig
      elseif sig ~= watchBase then
        watchBase = sig
        load(current, true)
      end
    elseif now - lastWatch >= cfg.checkEvery then
      -- Two looks in a row: the first may still be the old folder.
      watchMissing = watchMissing + 1
      if watchMissing >= 2 then
        watchMissing = 0
        say('File not found')
        list(settleCurrent)
      end
    end
    if now - lastWatch >= cfg.checkEvery then
      lastWatch = now
      SKIN:Bang('!CommandMeasure', 'MeasureWatch', 'Update')
    end
  end

  if drawStatus() then
    SKIN:Bang('!UpdateMeter', 'MeterStatus')
    SKIN:Bang('!Redraw')
  end
  return 0
end

function OnDone()
  local item = running
  running = nil
  if item and item.done then item.done() end
  if not running and #queue > 0 then start(table.remove(queue, 1)) end
  draw()
end

function Scroll(d)
  d = tonumber(d) or 0
  if view == 'memo' then
    top = top + d * SCROLL_STEP
  elseif view == 'list' then
    listTop = listTop + d * SCROLL_STEP
  else
    return
  end
  draw()
end

function RowClick(r)
  r = tonumber(r)
  local i = rowMap[r]
  if not i or i == 'note' then return end
  if i == 'add' then
    if view == 'memo' and editable() then openInput('add', rowY[r], '') end
    return
  end
  if i == 'new' then
    openInput('new', rowY[r], '')
    return
  end
  if view == 'list' then
    view = 'memo'
    if files[i] ~= current then openMemo(files[i]) end
    draw()
    return
  end
  if view ~= 'memo' or not editable() then return end
  openInput('edit', rowY[r], lines[i], i)
end

function MarkClick(r)
  local i = rowMap[tonumber(r)]
  if view ~= 'memo' or type(i) ~= 'number' then return RowClick(r) end
  local raw = lines[i]
  local toggled, n = raw:gsub('^([ \t]*[-*+]%s+%[)([ xX])(%])', function(a, b, e)
    return a .. (b == ' ' and 'x' or ' ') .. e
  end, 1)
  if n == 0 or modeOf(current) ~= 'md' then return RowClick(r) end
  if not editable() then return end
  lines[i] = toggled
  save()
  draw()
end

-- Scrolls to the end and opens the box on the "+ Add a line" row.
function AddClick()
  if view ~= 'memo' or not editable() then return end
  top = math.huge
  draw()
  for r, i in pairs(rowMap) do
    if i == 'add' then return openInput('add', rowY[r], '') end
  end
end

function ShowList()
  view = 'list'
  listTop = 1
  draw()
  list(function()
    if current and not findFile(current) then settleCurrent() end
  end)
end

function ShowSettings()
  view = 'settings'
  draw()
end

function Close()
  view = 'memo'
  draw()
end

function ToggleMode()
  if not current then return end
  local m = modeOf(current) == 'md' and 'txt' or 'md'
  local default = extOf(current) == 'txt' and 'txt' or 'md'
  modes[current] = (m ~= default) and m or nil
  saveState()
  draw()
end

function NewMemo()
  openInput('new', cfg.headCY, '')
end

function OpenRename()
  if not current then return NewMemo() end
  openInput('rename', cfg.headCY, current)
end

function OpenExternal()
  if not current then return end
  local cmd = 'start "" '
  if editor ~= '' then cmd = cmd .. q(editor) .. ' ' end
  enqueue { cmd = cmd .. q(memoPath(current)) }
end

function OpenFolder(which)
  local dir = which == 'backup' and backupDir or memoDir
  if dir == '' then return end
  enqueue { cmd = 'start "" ' .. q(dir) }
end

function Submit(text)
  local it = input
  input = nil
  if not it then return end
  text = unlit(text or '')

  if it.kind == 'add' then
    if trim(text) == '' or not editable() then return end
    for _, l in ipairs(splitInput(text)) do lines[#lines + 1] = l end
    top = math.huge
    save()
  elseif it.kind == 'edit' then
    if not editable() then return end
    if it.version ~= version and lines[it.line] ~= it.text then
      say('The memo changed; edit not saved')
      draw()
      return
    end
    if text == it.text then return end
    table.remove(lines, it.line)
    if text ~= '' then
      for k, l in ipairs(splitInput(text)) do table.insert(lines, it.line + k - 1, l) end
    end
    save()
  elseif it.kind == 'new' or it.kind == 'rename' then
    local name = trim(text:gsub('[\r\n]', ''))
    if name == '' then return end
    name = withExt(name)
    if not validName(name) then
      say('Name cannot contain \\ / : * ? " < > | %')
    elseif it.kind == 'new' then
      view = 'memo'
      if findFile(name) then
        openMemo(files[findFile(name)])
      else
        createMemo(name)
      end
    elseif current and name ~= current then
      local i = findFile(name)
      if i and files[i]:lower() ~= current:lower() then
        say('A memo with that name exists')
      else
        renameMemo(current, name)
      end
    end
  end
  draw()
end

-- ---- folders ------------------------------------------------------

function Pick(which)
  if picking then return end
  picking = which
  os.remove(cache('memo.pick'))
  local initial = memoDir
  if which == 'backup' and backupDir ~= '' then initial = backupDir end
  set('MeasurePick', 'Parameter', psCommand('pick') .. ' -Out ' .. q(cache('memo.pick'))
    .. ' -Initial ' .. q(initial) .. ' -Title ' .. q(which == 'backup' and 'Backup folder' or 'Memo folder'))
  SKIN:Bang('!UpdateMeasure', 'MeasurePick')
  SKIN:Bang('!CommandMeasure', 'MeasurePick', 'Run')
end

function OnPicked()
  local which = picking
  picking = nil
  local s = readFile(cache('memo.pick'))
  os.remove(cache('memo.pick'))
  if not which or not s then return end
  s = trim(s:gsub('^\239\187\191', ''))
  if s == '' then return end
  if s:find('[%%"]') then
    say('Folder path cannot contain % or "')
    draw()
    return
  end
  s = s:gsub('\\+$', '')
  if which == 'backup' then
    writeVar('MemoBackupFolder', encodePath(s))
    backupDir = decodePath(encodePath(s))
    lastBackup = {}
    say('Backups go to the new folder')
  else
    writeVar('MemoFolder', encodePath(s))
    memoDir = decodePath(encodePath(s))
    files, listed = {}, false
    current = nil
    openMemo(nil)
    list(settleCurrent)
  end
  draw()
end

function ToggleOpaque()
  opaque = not opaque
  writeVar('MemoOpaque', opaque and '1' or '0')
  applyAlpha()
  draw()
end

function Hover(on)
  hovered = tonumber(on) == 1
  applyAlpha()
  SKIN:Bang('!Redraw')
end

function BackupOff()
  if backupDir == '' then return end
  writeVar('MemoBackupFolder', '')
  backupDir = ''
  say('Backup off')
  draw()
end
