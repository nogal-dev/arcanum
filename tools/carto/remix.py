"""Re-theme a generated Cartographer map by swapping floors, objects and river styles.

Usage: python3 tools/carto/remix.py <in.json> <out.json> <theme>
Themes:
  cinder  a desert road becomes burnt land: desert to ash, dunes to volcanic rock, sand to cracked
          earth, rivers to lava, desert plants to dead trees and shrubs.
"""
import json, sys
src, out, theme = sys.argv[1:4]
d = json.load(open(src))
if theme == 'cinder':
    floors = {'k': 'S', 'Á': 'T', 'f': 'l'}
    d['terrain'] = ''.join(floors.get(c, c) for c in d['terrain'])
    swap = {'cactus': 'bareTree', 'cactusBarrel': 'deadShrub', 'agave': 'deadShrub', 'palm': 'bareTree', 'sunBleached': 'bones'}
    objs = []
    for o in d['objects']:
        if o.get('t') == 'sandRipples': continue
        if o.get('t') in swap: o['t'] = swap[o['t']]
        if o.get('k') == 'r' and o.get('st') == 'river': o['st'] = 'lava'
        if o.get('t') == 'bridgeWood': o['t'] = 'bridgeStone' if False else o['t']
        objs.append(o)
    d['objects'] = objs
    d['name'] = 'Cinder Road'
else:
    sys.exit('unknown theme ' + theme)
json.dump(d, open(out, 'w'), ensure_ascii=False)
print('remixed', out)
