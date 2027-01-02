"""The corner between the battlefield, the mills, the old road and the stone road: 65 x 56 squares of mountain, cut from the old road's own, so draw that one first: python tools/planos/zonas/hueco.py <out.jpg>"""
import sys; from PIL import Image
Image.open('tools/planos/base/carretera.jpg').crop((98*8,302*8,163*8,358*8)).save(sys.argv[1],quality=92)
