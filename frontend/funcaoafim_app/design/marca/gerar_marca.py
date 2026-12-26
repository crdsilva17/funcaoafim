"""Gera os recursos gráficos da EixoLab (SVG e PNG) a partir de uma única geometria.

Uso (precisa de Pillow):  python design/marca/gerar_marca.py
A mesma geometria está em lib/widgets/eixolab_logo.dart (_SimboloPainter).
"""
import math
import os
from PIL import Image, ImageDraw

AZUL, TURQUESA, AMBAR, BRANCO = "#173B67", "#087E8B", "#F2B544", "#FFFFFF"
RAIZ = os.path.normpath(os.path.join(os.path.dirname(__file__), "..", ".."))
NOS = [(20, 32), (40, 23), (56, 28), (78, 10)]


def pagina_pts(direita, passos=24):
    x = (lambda v: 100 - v) if direita else (lambda v: v)

    def bez(p0, p1, p2, p3):
        out = []
        for i in range(passos + 1):
            t = i / passos
            u = 1 - t
            out.append((u**3*p0[0] + 3*u*u*t*p1[0] + 3*u*t*t*p2[0] + t**3*p3[0],
                        u**3*p0[1] + 3*u*u*t*p1[1] + 3*u*t*t*p2[1] + t**3*p3[1]))
        return out

    pts = bez((x(47), 84), (x(37), 77), (x(22), 74), (x(9), 76))
    pts += [(x(9), 40)]
    pts += bez((x(9), 40), (x(22), 38), (x(37), 42), (x(47), 51))
    return pts


def seta_pts():
    (x2, y2), (x3, y3) = NOS[2], NOS[3]
    d = math.hypot(x3 - x2, y3 - y2)
    ux, uy = (x3 - x2) / d, (y3 - y2) / d
    px, py = -uy, ux
    return [(x3 + ux*7, y3 + uy*7),
            (x3 - ux*2 + px*6, y3 - uy*2 + py*6),
            (x3 - ux*2 - px*6, y3 - uy*2 - py*6)]


def svg_simbolo(escuro=False, tx=0, ty=0, esc=1.0):
    esq = BRANCO if escuro else AZUL

    def d(pts):
        return "M" + " L".join(f"{x:.2f} {y:.2f}" for x, y in pts) + " Z"

    linha = " ".join(f"{x} {y}" for x, y in NOS)
    nos = "".join(f'<circle cx="{x}" cy="{y}" r="3.8" fill="{AMBAR}"/>' for x, y in NOS[:3])
    return (f'<g transform="translate({tx} {ty}) scale({esc})">'
            f'<path d="{d(pagina_pts(False))}" fill="{esq}"/>'
            f'<path d="{d(pagina_pts(True))}" fill="{TURQUESA}"/>'
            f'<polyline points="{linha}" fill="none" stroke="{AMBAR}" stroke-width="4.6" '
            f'stroke-linecap="round" stroke-linejoin="round"/>{nos}'
            f'<path d="{d(seta_pts())}" fill="{AMBAR}"/></g>')


def salvar(caminho, conteudo):
    caminho = os.path.join(RAIZ, caminho)
    os.makedirs(os.path.dirname(caminho), exist_ok=True)
    with open(caminho, "w", encoding="utf-8") as f:
        f.write(conteudo)


def svg_doc(w, h, corpo, fundo=None):
    bg = f'<rect width="{w}" height="{h}" fill="{fundo}"/>' if fundo else ""
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}">'
            f'{bg}{corpo}</svg>\n')


def texto_logo(x, y, tam, escuro):
    c1, c2 = (BRANCO, AMBAR) if escuro else (AZUL, TURQUESA)
    return (f'<text x="{x}" y="{y}" font-family="Roboto, Arial, sans-serif" font-size="{tam}" '
            f'font-weight="800" letter-spacing="-1"><tspan fill="{c1}">Eixo</tspan>'
            f'<tspan fill="{c2}">Lab</tspan></text>')


def svgs():
    d = "design/marca/"
    salvar(d + "eixolab_simbolo.svg", svg_doc(100, 100, svg_simbolo(False)))
    salvar(d + "eixolab_simbolo_escuro.svg", svg_doc(100, 100, svg_simbolo(True), AZUL))
    for escuro, nome in ((False, "eixolab_logo.svg"), (True, "eixolab_logo_escuro.svg")):
        sl = "#DCE5F1" if escuro else "#51617A"
        corpo = (svg_simbolo(escuro, 0, 0, 1.2) + texto_logo(136, 78, 64, escuro) +
                 f'<text x="138" y="108" font-family="Roboto, Arial, sans-serif" font-size="19" '
                 f'fill="{sl}" letter-spacing="0.5">Aprenda. Pratique. Evolua.</text>')
        salvar(d + nome, svg_doc(440, 130, corpo, AZUL if escuro else None))
    salvar(d + "eixolab_icone.svg",
           svg_doc(512, 512, svg_simbolo(True, 96, 100, 3.2), AZUL))


def png_simbolo(tam, escuro):
    s = 8
    img = Image.new("RGBA", (tam*s, tam*s), (0, 0, 0, 0))
    dr = ImageDraw.Draw(img)
    k = tam*s/100
    sc = lambda pts: [(x*k, y*k) for x, y in pts]
    dr.polygon(sc(pagina_pts(False)), fill=BRANCO if escuro else AZUL)
    dr.polygon(sc(pagina_pts(True)), fill=TURQUESA)
    dr.line(sc(NOS), fill=AMBAR, width=int(4.6*k), joint="curve")
    for x, y in NOS:  # nós e pontas arredondadas
        r = (3.8 if (x, y) != NOS[3] else 2.3)*k
        dr.ellipse([x*k-r, y*k-r, x*k+r, y*k+r], fill=AMBAR)
    dr.polygon(sc(seta_pts()), fill=AMBAR)
    return img.resize((tam, tam), Image.LANCZOS)


def icone(tam, maskable=False, arredondado=True):
    s = 4
    base = Image.new("RGBA", (tam*s, tam*s), AZUL)
    if arredondado and not maskable:
        mask = Image.new("L", (tam*s, tam*s), 0)
        ImageDraw.Draw(mask).rounded_rectangle([0, 0, tam*s-1, tam*s-1], radius=int(tam*s*0.22), fill=255)
        fundo = Image.new("RGBA", (tam*s, tam*s), (0, 0, 0, 0))
        fundo.paste(base, (0, 0), mask)
        base = fundo
    frac = 0.58 if maskable else 0.68
    sim = png_simbolo(int(tam*s*frac), True)
    o = (tam*s - sim.width)//2
    base.alpha_composite(sim, (o, o + int(tam*s*0.01)))
    return base.resize((tam, tam), Image.LANCZOS)


def pngs():
    def salva(img, rel):
        p = os.path.join(RAIZ, rel)
        os.makedirs(os.path.dirname(p), exist_ok=True)
        img.save(p)

    salva(icone(1024), "design/marca/eixolab_icone_1024.png")
    salva(png_simbolo(512, False), "design/marca/eixolab_simbolo_512.png")
    for t in (192, 512):
        salva(icone(t), f"web/icons/Icon-{t}.png")
        salva(icone(t, maskable=True), f"web/icons/Icon-maskable-{t}.png")
    salva(icone(32), "web/favicon.png")
    for pasta, t in (("mdpi", 48), ("hdpi", 72), ("xhdpi", 96), ("xxhdpi", 144), ("xxxhdpi", 192)):
        salva(icone(t), f"android/app/src/main/res/mipmap-{pasta}/ic_launcher.png")


if __name__ == "__main__":
    svgs()
    pngs()
    print("Recursos da marca gerados.")
