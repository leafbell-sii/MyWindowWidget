"""Makes a copy of a font whose default digits are its tabular ones.

Rainmeter cannot turn on OpenType features (tnum), so a font with
proportional digits makes the clock shift every second. This points the
cmap entries of 0-9 at the glyphs the font's own `tnum` feature uses and
renames the family, so the copy can sit next to the original.

  python -m pip install fonttools
  python tools/dev/make-tabular-font.py Outfit-SemiBold.ttf "Outfit TF" out.ttf

Used for: Lofi theme (Outfit SemiBold -> "Outfit TF", OFL without a
Reserved Font Name, so the original name may stay in the new one).
"""
import sys

from fontTools.ttLib import TTFont

src, family, dst = sys.argv[1:4]
f = TTFont(src)

gsub = f['GSUB'].table
mapping = {}
for fr in gsub.FeatureList.FeatureRecord:
    if fr.FeatureTag == 'tnum':
        for li in fr.Feature.LookupListIndex:
            for st in gsub.LookupList.Lookup[li].SubTable:
                mapping.update(getattr(st, 'mapping', {}))
if not mapping:
    sys.exit('no tnum feature in ' + src)

for table in f['cmap'].tables:
    for code, glyph in list(table.cmap.items()):
        if glyph in mapping:
            table.cmap[code] = mapping[glyph]

widths = {f['hmtx'][f.getBestCmap()[ord(c)]][0] for c in '0123456789'}
assert len(widths) == 1, widths

weight = f['OS/2'].usWeightClass
style = {400: 'Regular', 500: 'Medium', 600: 'SemiBold', 700: 'Bold'}.get(weight, str(weight))
name = f['name']
for nid in (16, 17, 21, 22):
    name.removeNames(nameID=nid)
name.setName(family, 1, 3, 1, 0x409)
name.setName('Regular', 2, 3, 1, 0x409)
name.setName(f'{family} {style}', 4, 3, 1, 0x409)
name.setName(f'{family.replace(" ", "")}-{style}', 6, 3, 1, 0x409)
name.names = [n for n in name.names if n.platformID == 3 or n.nameID not in (1, 2, 4, 6)]
f.save(dst)
print('wrote', dst, 'digit width', widths.pop(), 'weight', weight)
