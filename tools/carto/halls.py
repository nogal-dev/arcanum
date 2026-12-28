"""The capital's big buildings, each a map of its own (docs/capital-edificios.md): composed here, square by square, drawn by
the Cartographer. You come in by a gate that Godot's world/portals.gd offers you, and go out by walking through it.

Usage: python3 tools/carto/halls.py <cartografo.html> [hall]   → godot/assets/halls/<hall>.webp, godot/zones/<hall>.json

A hall: size; rooms [x, y, w, h, floor] (the first ones under the later ones); gaps in the walls between and around them
[x, y, how long, 'h' across or 'v' down]; what stands there [piece, x, y, options]; channels of metal; soot on the floor; the gate's threshold.
Squares are 48 units. Positions that matter in play match godot/data/hall_data.gd.
"""
import json, os, random, subprocess, sys
T, PX = 48, 64
SOLID = {'potionRack': (2, 1), 'quenchTub': (1, 1), 'plankStack': (2, 1), 'dwOreHeap': (1, 1), 'coal': (1, 1), 'amphorae': (1, 1), 'wheelbarrow': (1, 1), 'haybale': (1, 1), 'mineWinch': (2, 2), 'shieldRack': (1, 1), 'armorStand': (1, 1), 'weaponCrate': (1, 1)}
HALLS = {
    'foundry': dict(
        size=(34, 25),
        rooms=[(3, 3, 21, 18, 'a'), (24, 3, 7, 8, 'b'), (24, 11, 7, 10, 'a')],
        gaps=[(12, 21, 3, 'h'), (24, 8, 2, 'v'), (24, 14, 3, 'v')], step=(12, 21, 3, 1),
        solid=[(13.5, 13, 3.0), (26, 12.5, .95), (28.5, 12.5, .95), (30.25, 14.45, .6), (30.2, 15.9, .45), (13.5, 4, 1.0), (21.5, 15.5, 1.35), (18.1, 15.1, 1.0), (4, 14.4, .9)],      # (what the Cartographer lets you walk over, and the pit)
        channels=[[[6.5, 8], [6.5, 13], [10.3, 13]], [[20.5, 8], [20.5, 13], [16.7, 13]]],
        things=[
            ('forgeFurnace', 4, 3, dict(efo='dormant')), ('forgeFurnace', 18, 3, dict(efo='dormant')),      # (the bronze in them is Godot's)
            ('dwCrucible', 12.5, 3, {}),
            ('coal', 9, 3, {}), ('coal', 10, 3, {}), ('coal', 17, 3, {}), ('dwOreHeap', 16, 3, {}), ('dwOreHeap', 11, 3, {}), ('wheelbarrow', 3.2, 7.7, dict(r=2)),
            ('forgePillar', 8, 9, {}), ('forgePillar', 17, 9, {}), ('forgePillar', 8, 17, {}), ('forgePillar', 18, 17, {}),
            ('forgeBellows', 9, 4.5, dict(r=3)), ('forgeBellows', 16, 4.5, dict(r=1)),
            ('greatAnvil', 3, 13.4, dict(w=2, h=2)), ('smithBench', 3, 17, dict(r=1)), ('quenchTub', 3, 19, {}), ('crate', 5, 20, {}), ('dwOreHeap', 6, 20, {}), ('barrel', 3, 20, {}), ('barrel', 8, 20, {}), ('crate', 10, 20, {}),
            # (Tam's capstan, at 18.1, 15.1, turns: Godot draws it)
            ('crate', 23, 11, {}), ('weightMould', 20, 14, {}), ('smithBench', 17, 20, dict(r=2)), ('crate', 19, 20, {}), ('dwOreCart', 21, 20, {}), ('sacks', 22, 20, {}), ('sacks', 23, 20, {}),
            # the pattern shop: a bell is a drawing, then wood, then clay
            ('carpenterBench', 25, 3, {}), ('carpenterBench', 28, 3, {}), ('shelf', 25, 10, dict(w=3, r=2)), ('amphorae', 28, 10, {}), ('barrel', 30, 10, {}), ('sacks', 29, 10, {}), ('sawhorse', 27, 6, {}),
            ('desk', 29, 7, dict(r=1)), ('crate', 30, 4, {}), ('plankStack', 24, 4, dict(r=1)), ('woodShavings', 27, 7, {}), ('bucket', 24, 10, {}),
            # the bells that wait for their cart
            ('churchBell', 25, 11.5, dict(w=2, h=2)), ('churchBell', 27.5, 11.5, dict(w=2, h=2)), ('churchBell', 29.6, 13.8, dict(w=1.3, h=1.3)), ('churchBell', 29.7, 15.4, {}),
            ('trDwWagon', 26, 16, {}), ('plankStack', 28, 20, {}), ('crate', 25, 20, {}), ('crate', 30, 20, {}), ('crate', 30, 19, {}), ('chainsFloor', 29, 18, {}), ('barrel', 30, 12, {}),
        ]),
    # Ilvo's glassworks: the hot shop, with room for a blowpipe that slides between the floor and the furnace's mouth; the
    # shop on the street; the stairs. Above, the room where he keeps one of everything.
    'glass': dict(
        size=(28, 21),
        rooms=[(3, 3, 14, 15, 'a'), (17, 3, 8, 8, 'b'), (17, 11, 8, 7, 'a')],
        gaps=[(25, 6, 2, 'v'), (17, 6, 2, 'v'), (17, 13, 2, 'v')], step=(25, 6, 1, 2),
        bars=[(22.5, 12.4, .14, 4), (24.5, 12.4, .14, 4), (22.5, 12.3, 2.1, .2), (12.8, 10.7, 1.8, 2.4)],       # (the stairs' rails, and the tray)
        soot=[(11.2, 8.5, .85, 3), (8.7, 9.9, .6, 8), (12.2, 10.6, .45, 5), (5.7, 17.55, .5, 12)],      # (burnt floor, where the work is: x, y, how big, seed)
        things=[
            ('smallFurnace', 8, 3, dict(w=4, h=4, efo='hot', efe='fed')), ('smallFurnace', 3, 14.6, dict(efo='hot', efe='fed')), ('forgeBellows', 6.2, 4, dict(r=1)),
            ('coal', 12.6, 3, {}), ('coal', 13.6, 3, {}), ('barrel', 14.8, 3, {}), ('barrel', 16, 3, {}), ('crate', 16, 4.1, {}), ('crate', 3, 3, {}), ('crate', 4.1, 3, {}), ('barrel', 3, 4.1, {}),
            ('quenchTub', 14, 8.6, {}), ('smithBench', 16, 9.4, dict(r=1)), ('smithBench', 7, 17, dict(r=2)), ('crate', 10, 17, {}), ('potionRack', 13, 17, dict(r=2)), ('barrel', 16, 17, {}), ('crate', 16, 16, {}),
            # the shop: glass on every wall, and more on the counter
            ('innCounter', 19.6, 8, dict(w=3)), ('flasks', 20.6, 8, {}), ('crystalBall', 21.5, 8, {}), ('potionRack', 17.6, 3, {}), ('potionRack', 20, 3, {}), ('potionRack', 22.4, 3, {}), ('potionRack', 24, 9, dict(r=1)),
            ('tround', 18.6, 5.4, {}), ('flasks', 18.6, 5.4, {}), ('tround', 22.4, 5.2, {}), ('jug', 22.4, 5.2, {}), ('desk', 17.6, 10, dict(r=2)),
            # and the way up
            ('stairsWoodRail', 22.6, 12.4, dict(w=2, h=4)), ('crate', 17.2, 16.9, {}), ('crate', 18.3, 16.9, {}), ('barrel', 19.4, 16.9, {}), ('plankStack', 18, 11, {}),
        ]),
    'glassup': dict(
        size=(28, 21),
        rooms=[(3, 3, 14, 15, 'b'), (17, 11, 8, 7, 'b')], gaps=[(17, 13, 2, 'v')],
        solid=[(9.5, 4.1, .55)], bars=[(22.5, 12.4, .14, 4), (24.5, 12.4, .14, 4), (22.5, 16.3, 2.1, .2)],
        things=[
            # (the light of two old windows, as it falls: the arch away from the wall)
            ('stainedGlass', 5, 4.2, dict(h=3, r=2)), ('stainedGlass', 13, 4.2, dict(h=3, r=2)),
            # his gallery, a table for each thing on both sides of the way to the window
            ('tround', 6.2, 8.4, {}), ('crystalBall', 6.2, 8.4, {}), ('tround', 12.8, 8.4, {}), ('flasks', 12.8, 8.4, {}), ('tround', 6.2, 11.0, {}), ('jug', 6.2, 11.0, {}), ('tround', 12.8, 11.0, {}), ('jarCandle', 12.8, 11.0, {}), ('tround', 6.2, 13.6, {}), ('wineSet', 6.2, 13.6, {}), ('tround', 12.8, 13.6, {}), ('pitcher', 12.8, 13.6, {}),
            ('potionRack', 3, 7.4, dict(r=1)), ('potionRack', 3, 10, dict(r=1)), ('potionRack', 3, 12.6, dict(r=1)), ('potionRack', 16, 7.4, dict(r=3)), ('potionRack', 16, 10, dict(r=3)),
            ('potionRack', 4.4, 17, dict(r=2)), ('potionRack', 7.4, 17, dict(r=2)), ('potionRack', 10.4, 17, dict(r=2)), ('potionRack', 13.4, 17, dict(r=2)),
            ('crate', 16, 17, {}), ('stairsWoodRail', 22.6, 12.4, dict(w=2, h=4, r=2, dir='down')), ('potionRack', 18, 11, {}), ('desk', 18.2, 17, dict(r=2)), ('barrel', 17.1, 17, {}),
        ]),
    # Under Vegahonda (v0.135, docs/zona-ceniza-misiones.md, secret A): four houses with the lava gone cold in the street between them. The first
    # is where Aldous lives; from the second on, everything is as they left it that night. vega.py puts the cold lava round them.
    'vega': dict(
        size=(38, 29),
        rooms=[(3, 9, 9, 8, 'b'), (15, 8, 9, 8, 'b'), (16, 19, 8, 7, 'b'), (27, 17, 8, 9, 'b')],
        gaps=[(12, 12, 2, 'v'), (15, 12, 2, 'v'), (18, 16, 2, 'h'), (18, 19, 2, 'h'), (24, 22, 2, 'v'), (27, 22, 2, 'v')],
        soot=[(4.9, 10.6, .8, 5), (6.4, 11.6, .4, 9)],
        things=[
            # Aldous's: the old kitchen, with his whole life in it
            ('stove', 6, 9, {}), ('kitchenCounter', 8, 9, dict(w=3)), ('jug', 9, 9, {}), ('strawBed', 3, 14, dict(h=2)), ('chest', 3, 16, {}), ('rugRound', 6, 12, dict(w=3, h=3)), ('tround', 7, 13, {}), ('bowl', 7, 13, {}), ('anvil', 10, 16, {}), ('tongs', 9, 16, {}), ('coal', 7, 16, {}), ('coal', 6, 16, {}),
            # the table laid for six
            ('tsq', 17, 11, dict(w=4, h=2)), ('chair', 17.9, 10, {}), ('chair', 19.2, 10, {}), ('chair', 17.9, 13, dict(r=2)), ('chair', 19.2, 13, dict(r=2)), ('chair', 16, 11.5, dict(r=3)), ('chair', 21, 11.5, dict(r=1)),
            *[('dish', x, y, dict(meal=m)) for x, y, m in ((17.9, 10.9, 'stew'), (19.2, 10.9, 'stew'), (17.9, 12.1, 'stew'), (19.2, 12.1, 'stew'), (16.95, 11.5, 'stew'), (20.15, 11.5, 'stew'))], ('jug', 18.7, 11.5, {}),
            ('stove', 16, 8, dict(off=True)), ('cupboard', 19, 8, {}), ('cauldron', 18, 8, {}), ('dresser', 15, 9, dict(r=3)), ('barrel', 15, 15, {}), ('sacks', 16, 15, {}), ('coatRack', 22, 15, dict(r=2)), ('shelf', 20, 15, dict(w=2, r=2)),
            # the beds, made
            ('bed', 16, 19, dict(h=2)), ('nightstand', 17, 19, {}), ('bed', 21, 19, dict(h=2)), ('bed', 23, 19, dict(h=2)), ('nightstand', 22, 19, {}), ('spinningWheel', 17, 25, {}), ('wardrobe', 19, 25, dict(r=2)), ('chest', 16, 25, {}), ('stool', 22, 25, {}),
            # and the farmers' house, whose door gave onto the street
            ('fireplace', 28, 17, dict(w=2, off=True, lit=False, efo='dormant')), ('tsq', 29, 20, dict(w=2)), ('chair', 28, 20, dict(r=3)), ('chair', 31, 20, dict(r=1)), ('dresser', 34, 20, dict(r=1)), ('loom', 32.6, 17, dict(w=2, h=2)), ('sacks', 27, 25, {}), ('sacks', 28, 25, {}), ('barrel', 29, 25, {}), ('bed', 27, 18.2, dict(h=2)),
        ]),
    # The proving house: one long hall for the rams, with a stone to stand on, straw behind it both ways, and Stane's office.
    # The rams, their chains and the brass lines are Godot's (world/proving.gd); their places match data/proof_data.gd.
    'proof': dict(
        size=(30, 23),
        rooms=[(3, 3, 19, 17, 'a'), (22, 3, 5, 8, 'b'), (22, 11, 5, 9, 'a')],
        gaps=[(27, 14, 2, 'v'), (22, 13, 4, 'v'), (24, 11, 1, 'h')], step=(27, 14, 1, 2),
        soot=[(7.9, 15.9, .75, 21), (10.1, 5.7, .95, 34), (19.4, 5.6, .45, 9)],
        things=[
            ('mineWinch', 3.2, 7.2, {}), ('mineWinch', 16.2, 3.2, {}),
            ('haybale', 17.69, 9.51, dict(r=0)), ('haybale', 17.71, 10.22, dict(r=0)), ('haybale', 17.68, 10.94, dict(r=0)), ('haybale', 17.76, 11.68, dict(r=0)), ('haybale', 17.75, 12.32, dict(r=0)), ('haybale', 17.72, 13.03, dict(r=0)), ('haybale', 17.69, 13.71, dict(r=0)), ('haybale', 18.54, 9.91, dict(r=0)), ('haybale', 18.60, 10.60, dict(r=0)), ('haybale', 18.60, 11.24, dict(r=0)), ('haybale', 18.55, 11.98, dict(r=0)), ('haybale', 18.59, 12.71, dict(r=0)), ('haybale', 18.61, 13.33, dict(r=0)), ('haybale', 18.58, 14.09, dict(r=0)), ('haybale', 11.55, 15.87, dict(r=1)), ('haybale', 12.25, 15.86, dict(r=1)), ('haybale', 12.99, 15.94, dict(r=1)), ('haybale', 13.65, 15.88, dict(r=1)), ('haybale', 14.39, 15.91, dict(r=1)), ('haybale', 15.09, 15.93, dict(r=1)), ('haybale', 15.75, 15.89, dict(r=1)), ('haybale', 11.88, 16.74, dict(r=1)), ('haybale', 12.54, 16.73, dict(r=1)), ('haybale', 13.30, 16.70, dict(r=1)), ('haybale', 13.92, 16.76, dict(r=1)), ('haybale', 14.65, 16.75, dict(r=1)), ('haybale', 15.37, 16.73, dict(r=1)), ('haybale', 16.12, 16.72, dict(r=1)), ('haybale', 19.5, 10.4, dict(r=1)), ('haybale', 17.0, 17.5, dict(r=0)),
            ('hay', 16.4, 14.7, {}), ('hay', 17.2, 8.5, dict(r=1)), ('hay', 11, 16.4, dict(r=2)), ('hay', 16.3, 16, dict(r=3)), ('hay', 19.8, 12.4, dict(r=1)),
            ('shieldRack', 3, 3, {}), ('shieldRack', 4.1, 3, {}), ('shieldRack', 5.2, 3, dict(r=1)), ('armorStand', 7, 3, {}), ('armorStand', 8.4, 3, {}), ('shieldRack', 19, 3, dict(r=1)), ('shieldRack', 20.2, 3, {}), ('armorStand', 21, 4.4, dict(r=1)),
            ('crate', 3, 19, {}), ('barrel', 4.1, 19, {}), ('crate', 5.3, 19, {}), ('plankStack', 6.8, 19, dict(r=2)), ('plankStack', 9.2, 19, dict(r=2)), ('barrel', 3, 17.9, {}), 
            ('crate', 20.9, 19, {}), ('crate', 19.8, 19, {}), ('barrel', 18.7, 19, {}),
            # the office: what didn't stand, and the stamp
            ('smithBench', 23, 3, {}), ('shieldRack', 25.4, 3, {}), ('shieldRack', 26, 4.2, {}), ('weaponCrate', 26, 9.6, {}), ('desk', 22, 6, dict(r=3)), ('chest', 22, 3, {}), ('armorStand', 26, 6.6, {}), ('crate', 22, 9.8, {}),
            ('crate', 26, 19, {}), ('barrel', 24.9, 19, {}), ('armorStand', 22.2, 19, {}), ('shieldRack', 23.5, 19, dict(r=2)), ('barrel', 26, 11.1, {}),
        ]),
    # The adventurers' guild (v0.168, docs/aventureros.md): the great room with the board, the counter and the tables; a side room with the
    # stairs down to the pit. The stairs up have a chain across. Under it, the pit: an oval of sand among stone, three gates in its north
    # wall, and the place they watch from. What moves (the gates, the chain, what is on the floor before them) is Godot's (world/adventurers.gd);
    # places match data/adventurer_data.gd.
    'advhall': dict(
        size=(30, 21),
        rooms=[(3, 3, 17, 15, 'b'), (20, 3, 7, 7, 'b'), (20, 10, 7, 8, 'a')],
        gaps=[(10, 18, 3, 'h'), (20, 6, 2, 'v'), (20, 13, 2, 'v')], step=(10, 18, 3, 1),
        bars=[(23.5, 11.4, .14, 4), (25.5, 11.4, .14, 4), (23.5, 15.3, 2.1, .2), (3.1, 4.4, .1, 4), (5, 4.4, .14, 4), (3.1, 8.3, 2, .16)],
        things=[
            ('questBoardTop', 9.5, 3, dict(w=4, mat='dark', meal='full')),
            ('innCounter', 15, 6.4, dict(w=4)), ('shelf', 15.6, 3, dict(w=3)), ('barrel', 18.9, 3, {}), ('crate', 19, 4.1, {}), ('jug', 15.4, 6.4, {}), ('candles', 17.7, 6.4, {}),
            ('stairsWoodRail', 3.1, 4.4, dict(w=2, h=4)),
            ('fireplace', 3, 11, dict(w=2, r=3, efo='lit')), ('hideFloor', 5, 10.6, dict(w=2, h=2)),
            ('tround', 7.4, 8.6, {}), ('stool', 6.6, 8.3, {}), ('stool', 8.4, 8.4, {}), ('stool', 7.5, 9.5, {}),
            ('tround', 14.6, 11.2, {}), ('stool', 13.8, 11.6, {}), ('stool', 15.5, 10.8, {}), ('stool', 14.9, 12.1, {}), ('jug', 14.6, 11.2, {}),
            ('tsq', 5.6, 14.6, dict(w=3)), ('bench', 5.6, 13.6, dict(w=3)), ('bench', 5.6, 15.6, dict(w=3)), ('dish', 6.2, 14.6, dict(meal='stew')), ('jug', 7.4, 14.6, {}),
            ('tsq', 13.6, 15, dict(w=3)), ('bench', 13.6, 14, dict(w=3)), ('bench', 13.6, 16, dict(w=3)),
            ('weaponRack', 6, 3, {}), ('trophyRack', 18.5, 9.5, dict(r=1)), ('bearRack', 18, 15.4, {}), ('barrel', 3, 17, {}), ('barrel', 4.1, 17, {}), ('crate', 18.9, 17, {}),
            # the room where the cases are kept, and what came back of some
            ('desk', 22, 3, {}), ('chair', 22.6, 4.1, dict(r=2)), ('chest', 26, 3, {}), ('chest', 24.6, 3, {}), ('shelf', 23, 9, dict(w=3, r=2)), ('bearRack', 24.9, 5.6, dict(r=1)), ('skullPedestal', 20, 9, {}), ('crate', 20, 3, {}),
            # and the way down
            ('stairsWoodRail', 23.6, 11.4, dict(w=2, h=4, r=2, dir='down')), ('shieldRack', 21, 10, {}), ('weaponCrate', 20, 16.9, {}), ('armorStand', 22.3, 17, {}), ('barrel', 26, 17, {}), ('bench', 26, 13.5, dict(r=1)),
        ]),
    'advpit': dict(
        size=(30, 26),
        rooms=[(5, 5, 20, 12, 'n'), (10, 17, 10, 6, 'a'), (7, 2, 3, 3, 'a'), (13, 2, 4, 3, 'a'), (20, 2, 3, 3, 'a')], blind=True, sand=(15, 11.2, 9.3, 5.4),
        gaps=[(14, 17, 2, 'h'), (7, 5, 3, 'h'), (13, 5, 4, 'h'), (20, 5, 3, 'h')],
        bars=[(17.9, 17.4, .14, 4), (19.9, 17.4, .14, 4), (17.9, 17.3, 2.1, .2)],
        things=[
            ('hay', 7.4, 2.4, {}), ('hay', 13.4, 2.6, dict(r=1)), ('hay', 15.4, 2.3, {}), ('bucket', 22, 2, {}), ('hay', 20.3, 2.5, dict(r=2)),
            ('stairsWoodRail', 18, 17.4, dict(w=2, h=4)), ('bench', 10.4, 22, dict(w=3)), ('bucket', 13.7, 22, {}), ('weaponCrate', 10, 17, {}), ('barrel', 11.2, 17, {}), ('shieldRack', 16, 22, dict(r=2)),
        ]),
    # The cellar under the shut mill (docs/capital-silencio.md): where Osanna shares out the water. The pump, the pipes, the
    # basins and the crack are Godot's (world/cellar.gd); their places match data/cellar_data.gd.
    'mill': dict(
        size=(28, 22),
        rooms=[(4, 4, 20, 14, 'a')], gaps=[], blind=True,
        solid=[(6.0, 16.1, .95)],
        things=[
            ('forgePillar', 9, 7.6, {}), ('forgePillar', 18, 7.6, {}), ('forgePillar', 9, 13, {}), ('forgePillar', 18, 13, {}),
            # what fell in with the floor of the mill
            ('ruRubbleBig', 5, 15.1, {}), ('plankStack', 7.5, 16.6, dict(r=0)), ('rubble', 8.2, 15.2, {}), ('ladder', 4, 13.4, dict(r=3)), ('tableBroken', 7.7, 13.6, dict(r=1)),
            # what a mill keeps in its cellar
            ('barrel', 4, 4, {}), ('barrel', 5, 4, {}), ('barrel', 4, 5, {}), ('sacks', 9.6, 4, {}), ('sacks', 10.6, 4, {}), ('crate', 16.4, 4, {}), ('crate', 17.4, 4, {}), ('grainSacksPile', 22, 4, {}), ('barrel', 23, 6.2, {}),
            ('gnGears', 4, 7.0, dict(w=2, h=2)), ('sacks', 9.8, 17, {}), ('barrel', 11, 17, {}), ('crate', 17.2, 17, {}),
            # and where Osanna has been living
            ('monkCot', 22.9, 15, dict(h=2)), ('desk', 19.4, 17, dict(r=2)), ('chair', 20, 15.8, {}), ('chest', 22.9, 13.4, dict(r=1)), ('candles', 21.8, 17, {}), ('jug', 18.5, 17, {}),
        ]),
}


def compose(name, h):
    W, H = h['size']; r = random.Random(name); n = [0]
    t = [['.'] * W for _ in range(H)]; room = [[-1] * W for _ in range(H)]
    for i, (x, y, w, d, f) in enumerate(h['rooms']):
        for b in range(y, y + d):
            for a in range(x, x + w): t[b][a] = f; room[b][a] = i
    for x, y, w, d in h.get('worn', []):
        for b in range(y, y + d):
            for a in range(x, x + w):
                if r.random() < (.55 if w < 9 else .3): t[b][a] = 'q'
    wh = [['.'] * W for _ in range(H + 1)]; wv = [['.'] * (W + 1) for _ in range(H)]
    at = lambda x, y: room[y][x] if 0 <= x < W and 0 <= y < H else -1
    for y in range(H + 1):
        for x in range(W):
            if at(x, y) != at(x, y - 1): wh[y][x] = 'W' if not h.get('blind') and -1 in (at(x, y), at(x, y - 1)) and x % 4 == 1 else 'p'
    for y in range(H):
        for x in range(W + 1):
            if at(x, y) != at(x - 1, y): wv[y][x] = 'W' if not h.get('blind') and -1 in (at(x, y), at(x - 1, y)) and y % 4 == 1 else 'p'
    for x, y, n_, way in h['gaps']:
        for i in range(n_):
            if way == 'h': wh[y][x + i] = '.'
            else: wv[y + i][x] = '.'
    x, y, w, d = h.get('step', (0, 0, 0, 0))     # a piece of the street before the gate
    for b in range(y, y + d):
        for a in range(x, x + w): t[b][a] = 'm'
    objs = []
    for k, x, y, o in h['things']:
        n[0] += 1; objs.append(dict(dict(id=f'{name}{n[0]:03d}', k='p', t=k, x=x, y=y, r=0), **o))
    flat = lambda q: ''.join(''.join(row) for row in q)
    zero = '0' * (W * H)
    return dict(app='cartografo-de-mazmorras', version=1, name=name, w=W, h=H, terrain=flat(t), lk={}, wh=flat(wh), wv=flat(wv), el=zero, ck=zero, fog='', objects=objs, order=1,
                combat={'on': False, 'round': 1, 'turn': None}, light={'dark': False, 'auto': True}, floor0='Ground', grid=False, amb={}, blend=1, createdAt=0, updatedAt=0)


def sanded(im, cx, cy, rx, ry):
    """Sand strewn over the flags, thin at its edge, keeping the shadows that lie there."""
    import numpy as np
    from PIL import Image
    r = np.random.default_rng(5); w, h = im.size; a = np.asarray(im).astype(np.float32); y, x = np.mgrid[0:h, 0:w].astype(np.float32) / PX
    def fog(n): g = r.random((max(3, int(h / n)), max(3, int(w / n)))).astype(np.float32); return np.asarray(Image.fromarray(g).resize((w, h), Image.BICUBIC)) - .5
    big, mid, fine = fog(150), fog(38), r.random((h, w)).astype(np.float32) - .5
    d = ((abs(x - cx) / rx) ** 3 + (abs(y - cy) / ry) ** 3) ** (1 / 3) + big * .28 + mid * .10
    k = np.clip((1.0 - d) / .16 + fine * .9, 0, 1)[..., None] * .94
    rake = np.sin((np.hypot(x - cx + big * .6, (y - cy) * 1.5) * 9.0)) * .025        # (raked in rings, the way they leave it)
    tone = np.array([196, 168, 118], np.float32) * (1 + big * .16 + mid * .10 + fine * .10 + rake)[..., None]
    dark = np.asarray(im.convert('L').resize((w // 24, h // 24), Image.BOX).resize((w, h), Image.BICUBIC)).astype(np.float32) / 158     # what shade there is
    a[..., :3] = a[..., :3] * (1 - k) + tone * np.clip(dark, .3, 1.06)[..., None] * k
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), 'RGBA')


if __name__ == '__main__':
    only = sys.argv[2:]
    for name, h in HALLS.items():
        if only and name not in only: continue
        doc = compose(name, h); DIR = f'test/halls/{name}/'; os.makedirs(DIR, exist_ok=True); os.makedirs('godot/assets/halls', exist_ok=True)
        json.dump(dict(doc=doc, px=PX, channels=h.get('channels', []), soot=h.get('soot', [])), open(DIR + 'job.json', 'w'))
        subprocess.run(['node', 'tools/carto/halls.cjs', sys.argv[1], DIR], check=True, timeout=110)
        from PIL import Image
        im = Image.open(DIR + 'floor.png').convert('RGBA')
        if 'sand' in h: im = sanded(im, *h['sand'])
        im.save(f'godot/assets/halls/{name}.webp', 'WEBP', quality=88, method=4)
        sol = json.load(open(DIR + 'solids.json')); U = lambda v: round(v * T, 1); rects, circles = [], []
        for t, x, y, o in h['things']:                  # what the Cartographer lets you walk over, and here you shouldn't
            if t in SOLID: a, b = SOLID[t][::-1 if o.get('r', 0) % 2 else 1]; rects.append([U(x + .06), U(y + .06), U(a - .12), U(b - .12), 1])
        rects += [[U(v) for v in q] + [1] for q in h.get('bars', [])]
        for x1, y1, x2, y2, k in sol['edges']: rects.append([U(x1 - .12), U(y1 - .12), U(x2 - x1 + .24), U(y2 - y1 + .24), 1 if k == 'low' else 0])
        for o in sol['objects']:
            k = 0 if o['kind'] == 'tall' else 1
            if o.get('shape') == 'circle': circles.append([U(o['cx']), U(o['cy']), U(o['r']), k])
            elif 'w' in o: rects.append([U(o['x']), U(o['y']), U(o['w']), U(o['h']), k])
        circles += [[U(x), U(y), U(r), 1] for x, y, r in h.get('solid', []) if r > .01]
        W, H = h['size']
        json.dump(dict(name=name, img=f'res://assets/halls/{name}.webp', w=W * T, h=H * T, rects=rects, circles=circles, places=[], roadEnds=[], exits=[], layout=None), open(f'godot/zones/{name}.json', 'w'))
        print(name, len(rects), 'rects', len(circles), 'circles', sorted({o['what'] for o in sol['objects']}))
