"""tokens.json (referência) + @keyframes do bundle.css -> assets/css/ledger_ui.css (Tailwind v4).

Uso:  python3 scripts/tw/tw_theme.py   (LEDGER_UI_CSS_OUT=/caminho grava em outro lugar; nunca edite assets/css/ledger_ui.css à mão)

Entradas do tema (como no Flux): --color-accent* e --color-gray-50…950; o resto deriva em oklch.
As variáveis de runtime ganham o prefixo --lu-; o @theme inline expõe bg-panel, text-ink, border-line,
shadow-btn, bg-accent-500… Adaptado de tools/tw_theme.py da referência.
"""
import json, re, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ref, render

T = render.T
# Só os TOKENS de design ganham o prefixo --lu- (nomes do tokens.json + chaves das paletas + fontes); as variáveis locais do
# componente (--c, --th, --tw, --t1, --n, --to, --o1…) ficam como no bundle, e o que já nasce --lu-* não é prefixado de novo.
# ANIMATED: variáveis animadas que os componentes definem com o prefixo (`--lu-sp`, `--lu-stp`).
_T = json.load(open(ref.TOKENS))
TOKEN_NAMES = ({t["name"] for k in ("color", "shadow", "radius", "spacing") for t in _T[k]["tokens"]} | {"font-sans", "font-mono", "font-display", "font-system"}
               | {k for p in _T["color"].get("palettes", []) for k in (p.get("overrides") or {})})
ANIMATED = {"stp", "sp"}
def _pref(m):
    n = m.group(1)
    if n.startswith("lu-") or not (n in TOKEN_NAMES or n in ANIMATED): return m.group(0)
    return "--lu-" + n
# `none` num token de sombra invalida a lista inteira quando o utilitário a compõe com o anel (`shadow-xs ring-1` -> `ring, none`):
# a sombra de zero pixel (`0 0 #0000`, a forma do Tailwind) tem o mesmo efeito sozinha e deixa o anel aparecer.
_NO_SHADOW = lambda s: re.sub(r"(--lu-shadow-[a-z]+):none;", r"\1:0 0 #0000;", s)
pref = lambda s: _NO_SHADOW(re.sub(r"--([a-z][a-z0-9-]*)", _pref, s).replace("--lu-teal-", "--lu-accent-"))

# ---------- oklch: o tema derivado reproduz os valores do Ledger ----------
import math
def oklch(h):
    h = h.lstrip("#"); lin = lambda c: c / 12.92 if c <= .04045 else ((c + .055) / 1.055) ** 2.4
    r, g, b = [lin(int(h[i:i+2], 16) / 255) for i in (0, 2, 4)]
    l = (.4122214708*r + .5363325363*g + .0514459929*b) ** (1/3); m = (.2119034982*r + .6806995451*g + .1073969566*b) ** (1/3); q = (.0883024619*r + .2817188376*g + .6299787005*b) ** (1/3)
    L = .2104542553*l + .7936177850*m - .0040720468*q; A = 1.9779984951*l - 2.4285922050*m + .4505937099*q; B = .0259040371*l + .7827717662*m - .8086757660*q
    return L, math.hypot(A, B), math.degrees(math.atan2(B, A)) % 360
TOK = {t["name"]: t["value"] for t in T["color"]["tokens"]}
STEPS = [50, 100, 200, 300, 400, 500, 600, 700, 800, 900]
NEUTRAL = ["bg-page", "bg-shell", "bg-tray", "bg-panel", "bg-nest", "bg-raised", "bg-sunken", "bg-hover", "bg-selected", "line", "line-raised", "line-strong",
           "ink", "ink-2", "muted", "subtle", "inverse", "on-inverse", "chart-grid", "chart-ghost"]
# Panelo (padrão da Fase 9): o accent de entrada É o degrau 500 (accent-500 = --color-accent = #4062e0 / #7498ff: seleção, foco, progresso);
# as paletas anteriores (ledger, classic, crepusculo, midone) seguem com o 600 como entrada, cada uma com seus literais.
ACC_STEP = 500
ACC = {th: TOK[f"teal-{ACC_STEP}"][th] for th in ("light", "dark")}
# accent-content (accent-ink: text/icon in the brand colour) is its own input: light is slightly darker than the accent (#0a7a69 vs #0b8572)
INK = {th: re.sub(r"\{([^}]+)\}", lambda m: TOK[m.group(1)][th], TOK["accent-ink"][th]) for th in ("light", "dark")}
INPUT = {"light": {"accent": ACC["light"], "accent-content": INK["light"], "accent-foreground": TOK["on-accent"]["light"]},
         "dark": {"accent": ACC["dark"], "accent-content": INK["dark"], "accent-foreground": TOK["on-accent"]["dark"]}}
# Escala de cinza do Ledger (como a zinc do Flux): L da zinc do Tailwind, croma/matiz médios
# dos neutros do Ledger que caem em cada degrau. Cada neutro guarda seu L exato e pega c/h do degrau.
GSTEPS = [50, 100, 200, 300, 400, 500, 600, 700, 800, 900, 950]
ZINC_L = [.985, .967, .92, .871, .705, .552, .442, .37, .274, .21, .141]
def gstep(L): return min(range(len(GSTEPS)), key=lambda i: abs(ZINC_L[i] - L))
# Escala de cinza do tema padrão (Aurora): c/h médios por degrau, calculados com os valores do tokens.json. A paleta `classic`
# (neutros quentes de antes da Aurora, com o subtle escurecido por contraste em #117) carrega a escala antiga própria
# (`gray` em color.palettes[classic]) e os neutros antigos literais; nada dela entra neste cálculo.
GRAY_SRC = {}
_acc = {i: [] for i in range(len(GSTEPS))}
for _n in NEUTRAL:
    for _th in ("light", "dark"):
        _v = GRAY_SRC.get(_n, TOK[_n])[_th]
        if _v.startswith("#"):
            _L, _C, _H = oklch(_v)
            if _C > .0002: _acc[gstep(_L)].append((_C, _H))
_all = [x for v in _acc.values() for x in v]
def _avg(v): v = v or _all; return sum(c for c, _ in v) / len(v), sum(h for _, h in v) / len(v)
GRAY = {GSTEPS[i]: (ZINC_L[i],) + _avg(_acc[i]) for i in range(len(GSTEPS))}
CHART_ACCENT = []   # Aurora: chart-2 (ameixa) e chart-5 (lavanda) não são tons do accent; a classic os deriva do accent (override)
# tokens do kit que não vêm do tokens.json (valores do bundle; iguais nos dois temas salvo indicação)
EXTRA = {"star": {"light": "#e3a008", "dark": "#e3a008"},                     # rating: estrelas e barras
         "ai-1": {"light": "#0d8f91", "dark": "#2bbfbd"}, "ai-2": {"light": "#8a5cd6", "dark": "#a98bf0"},   # aura tone=ai
         "aura-2": {"light": "#8a5cd6", "dark": "#8a5cd6"}}                      # 2ª cor das demais tonalidades da aura

def hero_tokens():
    """--hero-* do bundle (`.lu-hero, .lu-auth .art, .lu-summit-host` claro e `[data-theme=dark] …` escuro) viram --lu-hero-* no tema."""
    src = open(ref.BUNDLE_CSS).read(); out = {}
    for th, pat in (("light", r"\n\.lu-hero, \.lu-auth \.art, \.lu-summit-host \{([^}]*)\}"),
                    ("dark", r'\n\[data-theme="dark"\] \.lu-hero, \[data-theme="dark"\] \.lu-auth \.art, \[data-theme="dark"\] \.lu-summit-host \{([^}]*)\}')):
        m = re.search(pat, src); assert m, "hero tokens não encontrados no bundle"
        for k, v in re.findall(r"--hero-([\w-]+):\s*([^;]+);", m.group(1)): out.setdefault(f"hero-{k}", {})[th] = v.strip()
    return out

def f(x): return f"{x:.4f}".rstrip("0").rstrip(".")
def derived(th):
    """Variáveis --lu-* calculadas a partir de --color-accent e --color-gray."""
    La, Ca, Ha = oklch(ACC[th])
    out = []
    for st in STEPS:
        if st == ACC_STEP: out.append(f"--lu-accent-{st}:var(--color-accent);"); continue
        L, C, H = oklch(TOK[f"teal-{st}"][th]); d = (H - Ha + 180) % 360 - 180   # L, croma (c * k) e matiz (h + d) relativos ao accent
        out.append(f"--lu-accent-{st}:oklch(from var(--color-accent) {f(L)} calc(c * {f(C / Ca)}) calc(h {'+' if d >= 0 else '-'} {f(abs(d))}));")
    out += ["--lu-accent:var(--lu-accent-500);", "--lu-accent-ink:var(--color-accent-content);", "--lu-accent-soft:var(--lu-accent-50);",
            "--lu-on-accent:var(--color-accent-foreground);"]
    # --lu-focus: Aurora = anel translúcido (token focus do tokens.json); #116 (accent-600 opaco, 3:1) vale só na paleta `classic`
    # chart-2/chart-5 são tons do accent (L e croma do Ledger, matiz do accent): recolorem com o tema
    for n in CHART_ACCENT:
        L, C, _ = oklch(TOK[n][th])
        out.append(f"--lu-{n}:oklch(from var(--color-accent) {f(L)} calc(c * {f(C / Ca)}) h);")
    out += [f"--lu-{k}:{v[th]};" for k, v in EXTRA.items()] + [f"--lu-{k}:{v[th]};" for k, v in hero_tokens().items()]
    for n in NEUTRAL:
        v = TOK[n][th]
        if not v.startswith("#"): continue
        L, C, H = oklch(v); st = GSTEPS[gstep(L)]
        if C < .0002: out.append(f"--lu-{n}:oklch(from var(--color-gray-{st}) {f(L)} 0 h);"); continue
        # L exato; croma e matiz do neutro relativos ao degrau (c * k, h + d): reproduz o hex e ainda recolore se o app trocar a escala
        _, Cb, Hb = GRAY[st]; d = (H - Hb + 180) % 360 - 180
        out.append(f"--lu-{n}:oklch(from var(--color-gray-{st}) {f(L)} calc(c * {f(C / Cb)}) calc(h {'+' if d >= 0 else '-'} {f(abs(d))}));")
    return "".join(out)

def cname(n):
    return n[3:] if n.startswith("bg-") else n

colors = [t["name"] for t in T["color"]["tokens"]]
shadows = [t["name"] for t in T["shadow"]["tokens"]]
radius = {t["name"]: t["value"] for t in T["radius"]["tokens"]}

BG_ONLY = {"bg-app"}   # `background` (gradientes), não cor: sem --color-*; vira o utilitário bg-app
SKIP = {"accent", "accent-ink", "on-accent"} | BG_ONLY | {f"teal-{s}" for s in STEPS}
inputs = ["/* Entradas do tema — sobrescreva no app, como no Flux */", "@theme {",
          f"  --color-accent: {INPUT['light']['accent']};", f"  --color-accent-content: {INPUT['light']['accent-content']};",
          f"  --color-accent-foreground: {INPUT['light']['accent-foreground']};"] + [
          f"  --color-gray-{st}: oklch({f(L)} {f(C)} {f(H)});" for st, (L, C, H) in GRAY.items()] + ["}",
          "@layer theme {", "  [data-theme=dark] {"] + [f"    --color-{k}: {v};" for k, v in INPUT["dark"].items()] + ["  }",
          "  /* light nested in dark (e.g. a mode preview): back to the light inputs */",
          "  [data-theme=dark] [data-theme=light] {"] + [f"    --color-{k}: {v};" for k, v in INPUT["light"].items()] + ["  }", "}"]
theme = ["@theme inline {"]
theme += [f"  --color-{cname(n)}: var(--lu-{n});" for n in colors if n not in SKIP]
theme += ["  --color-star: var(--lu-star);", "  --color-on-fill-brand: var(--lu-on-fill-brand);"]
theme += [f"  --color-accent-{st}: var(--lu-accent-{st});" for st in STEPS]
theme += ["  --shadow-*: initial;"] + [f"  --{n}: var(--lu-{n});" for n in shadows]
# Anéis de foco AA (um mecanismo só; os componentes usam shadow-focus-*): anel sólido focus-ring de 2px com 2px de folga na cor do
# painel (sem halo, como .lu-btn:focus-visible do canvas). Campos: borda focus-ring + anel 1px + halo até 5px. Inset: para itens cortados
# por overflow (sem folga). forced-colors descarta box-shadow; a regra de :focus-visible mais abaixo cobre.
FOCUS_SHADOWS = {"focus-control": "0 0 0 2px var(--lu-bg-panel), 0 0 0 4px var(--lu-focus-ring)",
                 "focus-field": "0 0 0 1px var(--lu-focus-ring), 0 0 0 5px var(--lu-focus)",
                 "focus-inset": "inset 0 0 0 2px var(--lu-focus-ring)"}
theme += [f"  --shadow-{n}: {v};" for n, v in FOCUS_SHADOWS.items()]
# Raios por variável (var(--lu-radius-*), definidos no :root): a paleta `midone` troca radius-sm/md/lg (7/10/15px) sem tocar nos componentes.
theme += ["  --radius-*: initial;"] + [f"  --{n}: var(--lu-{n});" for n in radius]
theme += ["  --font-sans: var(--lu-font-sans);", "  --font-mono: var(--lu-font-mono);", "  --font-display: var(--lu-font-display);",
          "  --font-system: var(--lu-font-system);", "}"]

def palette_inputs():
    """Paletas prontas (data-palette) também alimentam as entradas do accent."""
    out = []
    for p in T["color"].get("palettes", []):
        o = p.get("overrides") or {}
        if "teal-600" not in o: continue
        q = f'[data-palette="{p["id"]}"]'
        for th, sel in (("light", f"{q}, [data-theme=light]{q}, {q} [data-theme=light], [data-theme=light] {q}"),
                        ("dark", f"[data-theme=dark]{q}, [data-theme=dark] {q}, {q} [data-theme=dark]")):
            v = lambda k, d: pref(re.sub(r"\{([^}]+)\}", r"var(--\1)", (o.get(k) or TOK[d])[th]))
            gray = "".join(f"--color-gray-{st}:{x};" for st, x in (p.get("gray") or {}).items())   # escala de cinza própria (classic)
            out.append(f"{sel}{{--color-accent:{v('teal-600','teal-600')};--color-accent-content:{v('accent-ink','accent-ink')};--color-accent-foreground:{v('on-accent','on-accent')};{gray}}}")
    return "\n".join(out)

def accent_rules():
    """`data-accent` (midnight, sky, cyan, indigo, graphite) sob `data-palette="midone"`: só troca o accent (primary do Midone) e, no claro, a
    moldura (bg-shell = accent-600). A escala accent-50..900 da paleta é feita por mistura sobre accent-600 e acompanha. Vem DEPOIS das
    paletas e com mais especificidade (accent no mesmo elemento que a paleta e o tema)."""
    out = []
    for a in T["color"].get("accents", []):
        q = f'[data-palette="midone"][data-accent="{a["id"]}"]'
        for th, sel in (("light", q), ("dark", f'[data-theme="dark"]{q}, [data-theme="dark"] {q}, {q} [data-theme="dark"]')):
            v = a[th]
            body = f"--color-accent:{v['accent']};--lu-accent-600:var(--color-accent);"
            if "on-accent" in v: body += f"--color-accent-foreground:{v['on-accent']};--lu-on-accent:{v['on-accent']};"
            out.append(f"{sel}{{{body}}}")
    return "\n".join(out)

def properties():
    """@property do bundle (variáveis animadas), com o prefixo --lu-. `--a` (par do range, em %) colide com o ângulo do aura
    (`--lu-a`, que o kit não usa: o anel gira por transform) e fica sem registro."""
    src = open(ref.BUNDLE_CSS).read(); props = {}
    for name, body in re.findall(r"@property\s+(--[\w-]+)\s*\{([^}]*)\}", src):
        n = pref(name)
        if n == "--lu-a": continue
        props[n] = f"@property {n} {{ " + re.sub(r"\s+", " ", body.strip()) + " }"   # a última ocorrência vence
    return "\n".join(props.values())

def no_color_mix(css):
    """Tailwind/lightningcss reescreve `color-mix()` dentro de @keyframes como `prop: <1ª cor>` + `@supports (color-mix…) {prop: …}`
    ANINHADO no keyframe (inválido: o anel fica sólido em vez de 22%). `color-mix(in S, X N%, transparent)` é a cor X com alfa N%,
    que a sintaxe de cor relativa escreve sem fallback: `S(from X l a b / N%)`. Misturas de duas cores opacas (lu-pxbd) ficam."""
    pat = re.compile(r"color-mix\(in (oklab|srgb),\s*")
    out, i = [], 0
    while True:
        m = pat.search(css, i)
        if not m: out.append(css[i:]); break
        j, depth = m.end(), 1
        while depth:
            depth += {"(": 1, ")": -1}.get(css[j], 0); j += 1
        inner = css[m.end():j - 1]
        t = re.fullmatch(r"(.+?)\s+([\d.]+)%,\s*transparent", inner, re.S)
        if t and m.group(1) == "oklab":
            out += [css[i:m.start()], f"oklab(from {t.group(1)} l a b / {t.group(2)}%)"]
        elif t:
            out += [css[i:m.start()], f"rgb(from {t.group(1)} r g b / {t.group(2)}%)"]
        else:
            out += [css[i:j]]
        i = j
    return "".join(out)

# O bundle anima `width` (força layout a cada quadro); o kit usa transform (#131). Substitui o corpo do keyframe do bundle.
KEYFRAME_OVERRIDES = {"lu-timer": "{ from { transform: scaleX(1); transform-origin: left; } to { transform: scaleX(0); transform-origin: left; } }",
                      "lu-timerloop": "{ from { transform: scaleX(1); transform-origin: left; } to { transform: scaleX(0); transform-origin: left; } }"}

# --- SPA (frente B): View Transitions e linha de progresso da navegação -------------------------------------------------
# Bloco próprio, sem dependência do resto do gerador: base.js abre a transição e hooks/active_link.js cria a linha.
SPA_NAV = """/* === SPA: transição de página e progresso da navegação (início) ===
   View Transitions, opt-in com <html data-lu-transitions> (priv/static/ledger_ui/base.js abre a transição na navegação do
   LiveView): o painel [data-part=shell-main] é `lu-main` (o antigo esmaece em 120ms, o novo sobe 8px e assenta em 220ms) e a
   aba ativa das folder_tabs é `lu-tab` (desliza até a nova posição): o nome vem da classe que o componente põe na aba
   (`view_transition={false}` tira), não daqui. O resto da página troca seco.
   Cada nome só pode estar em UM elemento visível da página (um shell-main, um grupo de abas com aba ativa).
   Linha de progresso: [data-part=shell-progress] (criada por hooks/active_link.js no topo do shell-main). */
@layer base {
  [data-lu-transitions] [data-part="shell-main"] { view-transition-name: lu-main; }

  [data-part="shell-main"]:has(> [data-part="shell-progress"]) { position: relative; }
  [data-part="shell-progress"] { position: absolute; left: 0; top: 0; z-index: 1; width: 0; height: 2px; border-radius: 2px; background: var(--lu-ink); box-shadow: 0 0 8px var(--lu-ink); pointer-events: none; transition: width .2s ease, opacity .2s ease .1s; }
  [data-part="shell-progress"][data-state="loading"] { width: 80%; transition: width 8s cubic-bezier(.1, .6, .2, 1); }
  [data-part="shell-progress"][data-state="done"] { width: 100%; opacity: 0; background: var(--lu-pos); box-shadow: none; }
}
html[data-lu-transitions]::view-transition-old(root), html[data-lu-transitions]::view-transition-new(root) { animation: none; mix-blend-mode: normal; }
::view-transition-old(lu-main) { animation: lu-out .12s ease both; mix-blend-mode: normal; }
::view-transition-new(lu-main) { animation: lu-in .22s cubic-bezier(.2, .8, .2, 1) both; mix-blend-mode: normal; }
::view-transition-group(lu-tab) { animation-duration: .22s; animation-timing-function: cubic-bezier(.2, .8, .2, 1); }
@media (prefers-reduced-motion: reduce) {
  html[data-lu-transitions]::view-transition-group(*), html[data-lu-transitions]::view-transition-old(*), html[data-lu-transitions]::view-transition-new(*) { animation: none !important; }
}
@keyframes lu-out { to { opacity: 0; } }
@keyframes lu-in { from { opacity: 0; transform: translateY(8px); } }
/* === SPA: transição de página e progresso da navegação (fim) === */"""

# pagination `shape="outline"` + `loop` (board "Pagination · outline", Controlada): a página atual passa de número em número.
# Fica aqui (e não no bundle.css da referência) porque é uma adição do kit; `steps(1)` vem do componente.
PGO_ON = ("@keyframes lu-pgo-on { 0% { border-color: color-mix(in oklab, var(--ink) 38%, transparent); color: var(--ink); "
          "font-weight: 600; } 20%, 100% { border-color: transparent; color: var(--ink-2); font-weight: 500; } }")

def keyframes():
    src = open(ref.BUNDLE_CSS).read()
    out, seen, i = [], set(), 0
    for m in re.finditer(r"@keyframes\s+([\w-]+)\s*\{", src):
        if m.start() < i: continue
        depth, j = 1, m.end()
        while depth:
            depth += {"{": 1, "}": -1}.get(src[j], 0); j += 1
        i = j
        name = m.group(1)
        if name in seen: out = [o for o in out if not o.startswith(f"@keyframes {name} ")]
        seen.add(name)
        out.append(f"@keyframes {name} " + KEYFRAME_OVERRIDES.get(name, re.sub(r"\s+", " ", src[m.end()-1:j])))
    out.append(PGO_ON)
    return pref(no_color_mix("\n".join(out)))

# ---------- Fase SPA · frente A (início): entrada animada de itens de lista ----------
# Exceção pedida à regra "nenhuma classe lu-*": `.lu-enter` é a única classe de componente do CSS gerado. O resto do
# "recolher sem relayout" (grid-template-columns com --lu-rail-w, contain no painel, rótulos com opacity + clip-path)
# são utilitários nos componentes (shell.ex, rail.ex, sidebar.ex), não CSS daqui.
# Em @layer components: um utilitário no mesmo elemento (`duration-300`, `opacity-50`) vence a classe.
# Chaves simples (não é f-string): o bloco entra no CSS como está.
SPA_ENTER = """/* Fase SPA: entrada animada de itens de lista e de stream (`class="lu-enter"` na linha de um `phx-update="stream"`).
   O item novo nasce 6px abaixo e transparente (@starting-style) e assenta em 180ms; uma linha só atualizada não anima,
   porque @starting-style vale apenas no primeiro estilo do elemento. Sem @starting-style no navegador: aparece no lugar.
   Movimento reduzido: sem transição. */
@layer components {
  .lu-enter {
    transition: opacity .18s ease-out, translate .18s cubic-bezier(.2,.8,.2,1);
    @starting-style { opacity: 0; translate: 0 6px; }
  }
  @media (prefers-reduced-motion: reduce) {
    .lu-enter { transition: none; }
  }
}"""
# ---------- Fase SPA · frente A (fim) ----------

# ---------- Fase Movimento: entrada de cards e gráficos (data-lu-enter) ----------
# Contrato markup <-> CSS <-> hooks: o card leva `data-lu-enter`, `style="--i: N"` e `phx-hook="LedgerUI.Enter"`; o hook põe `is-ready`
# quando o card entra na tela e `data-animated` quando termina (ou quando já animou nesta sessão). Segunda exceção à regra "nenhuma classe
# lu-*", junto da `.lu-enter`: `is-ready` (o hook liga a entrada), `lu-after-count` (a contagem do número acabou: o selo aparece) e
# `lu-changed` (o dado mudou: contorno pos/neg por 1,2s).
# Esconder antes só com JS (`scripting: enabled`) e sem movimento reduzido, e só no que ainda não animou: sem JS, crawler, impressão e
# prefers-reduced-motion veem tudo no primeiro paint. Em @layer components, como a `.lu-enter`: um utilitário no mesmo elemento vence.
# Grupos: o CSS mapeia as partes que os cards já têm (kpi_card, breakdown_list), sem wrapper novo. Um grupo dentro de outro não anima.
_LU_G_HEAD = '[data-part="kpi-head"], [data-part="kpi-label"], [data-part="kpi-inline"], [data-part="breakdown-head"]'
_LU_G_LIST = '[data-part="kpi-list"], [data-part="kpi-value"], [data-part="kpi-meter"], [data-part="kpi-caption"], [data-part="kpi-detail"], [data-part="breakdown-rows"]'
_LU_G_VIZ = '[data-part="kpi-viz"], [data-part="kpi-footer"], [data-spark], [data-part="breakdown-footer"]'
_LU_G_ALL = f"{_LU_G_HEAD}, {_LU_G_LIST}, {_LU_G_VIZ}"
_LU_PRE = '[data-lu-enter]:not([data-animated])'
_LU_READY = '[data-lu-enter].is-ready:not([data-animated])'
_LU_STEP = "min(var(--i, 0), var(--lu-enter-cap)) * var(--lu-enter-stagger)"
_LU_BAR = '[data-part="bar-fill"], [data-part="kpi-meter-bar"]'

# `:is(G):not(:is(G) :is(G))`: só o grupo de fora anima
_LU_OUTER = f':is({_LU_G_ALL}):not(:is({_LU_G_ALL}) :is({_LU_G_ALL}))'

MOTION_ENTER = (
"""/* Fase Movimento: entrada de cards e gráficos. O card leva `data-lu-enter` + `--i` (índice) + o hook LedgerUI.Enter, que liga
   `is-ready` ao entrar na tela e `data-animated` ao terminar. Cada grupo sobe 8px e aparece; barras crescem, linhas se desenham,
   raios do anel abrem. O "esconder antes" só vale com JS e sem movimento reduzido, e só antes de animar. */
:root { --lu-enter-stagger: 40ms; --lu-enter-dur: 260ms; --lu-enter-ease: cubic-bezier(.2,.8,.2,1); --lu-enter-cap: 12; }
@keyframes lu-changed-fade { from { outline-color: var(--lu-changed-tone); } to { outline-color: transparent; } }
@layer components {
  @media (scripting: enabled) and (prefers-reduced-motion: no-preference) {
    /* grupos: atraso --g + min(--i, cap) * stagger */
    __PRE__ __OUTER__ { opacity: 0; translate: 0 8px; }
    __READY__ __OUTER__ { opacity: 1; translate: 0; transition: opacity var(--lu-enter-dur) var(--lu-enter-ease), translate var(--lu-enter-dur) var(--lu-enter-ease); transition-delay: calc(var(--g, 0ms) + __STEP__); }
    __PRE__ :is(__HEAD__) { --g: 0ms; }
    __PRE__ :is(__LIST__) { --g: 80ms; }
    __PRE__ :is(__VIZ__) { --g: 160ms; }
    /* tick_strip */
    __PRE__ [data-part="tick"] { opacity: 0; }
    __READY__ [data-part="tick"] { opacity: 1; transition: opacity 120ms; transition-delay: calc(__STEP__ + 200ms + var(--n, 0) * 12ms); }
    /* segment_bar, countdown_bar, medidor do kpi_card */
    __PRE__ :is(__BAR__) { transform: scaleX(0); transform-origin: left; }
    __READY__ :is(__BAR__) { transform: scaleX(1); transition: transform 500ms var(--lu-enter-ease); transition-delay: calc(__STEP__ + 200ms); }
    /* target_sparkline (linha) e anel externo do ring_month: pathLength="1" */
    __PRE__ path[pathLength] { stroke-dasharray: 1; stroke-dashoffset: 1; }
    __READY__ path[pathLength] { stroke-dasharray: 1; stroke-dashoffset: 0; transition: stroke-dashoffset 600ms var(--lu-enter-ease); transition-delay: calc(__STEP__ + 200ms); }
    /* raios do ring_month: escala a partir do centro, propriedade `scale` (não `transform`: o raio já usa transform) */
    __PRE__ g[data-tgt="day"] { scale: 0; transform-origin: 160px 160px; transform-box: view-box; }
    __READY__ g[data-tgt="day"] { scale: 1; transition: scale var(--lu-enter-dur) var(--lu-enter-ease); transition-delay: calc(__STEP__ + 160ms + var(--d, 0) * 8ms); }
    /* selo do kpi_card: espera a contagem do número */
    [data-lu-enter]:has([data-part="count-up"]) [data-part="kpi-status"] { transition: opacity 160ms; }
    [data-lu-enter]:has([data-part="count-up"]):not(.lu-after-count):not([data-animated]) [data-part="kpi-status"] { opacity: 0; }
    /* dado atualizado: sem entrada, mas a barra desliza até a nova largura */
    [data-lu-enter][data-animated] :is(__BAR__) { transition: width 500ms var(--lu-enter-ease), flex-basis 500ms var(--lu-enter-ease), flex-grow 500ms var(--lu-enter-ease); }
  }
  /* dado atualizado: contorno pos/neg que some em 1,2s (o hook tira a classe; com movimento reduzido fica fixo até lá) */
  [data-lu-enter].lu-changed { outline: 2px solid var(--lu-changed-tone, transparent); outline-offset: 2px; }
  [data-lu-enter].lu-changed[data-lu-changed="pos"] { --lu-changed-tone: var(--lu-pos); }
  [data-lu-enter].lu-changed[data-lu-changed="neg"] { --lu-changed-tone: var(--lu-neg); }
  @media (prefers-reduced-motion: no-preference) {
    [data-lu-enter].lu-changed { animation: lu-changed-fade 1.2s ease-out forwards; }
  }
}"""
 .replace("__PRE__", _LU_PRE).replace("__READY__", _LU_READY).replace("__OUTER__", _LU_OUTER)
 .replace("__STEP__", _LU_STEP).replace("__HEAD__", _LU_G_HEAD).replace("__LIST__", _LU_G_LIST)
 .replace("__VIZ__", _LU_G_VIZ).replace("__BAR__", _LU_BAR))
# ---------- Fase Movimento (fim) ----------

css = f"""/* Ledger UI · Tailwind CSS v4 — GERADO por scripts/tw/tw_theme.py (tokens.json + @keyframes do bundle). Não edite à mão.
   Regerar: python3 scripts/tw/tw_theme.py (precisa do repo ../ledger_ui_ref, ou LEDGER_REF=...: dele vêm gen/bundle.css e bundle.js).
   test/ledger_ui/theme_generator_test.exs falha se este arquivo divergir do gerado (pula se a referência não existir).
   Uso no app:   @import "tailwindcss";  @import "../../deps/ledger_ui/assets/css/ledger_ui.css"; */
@source "../../lib";

/* dark: vale o tema mais próximo (claro dentro de escuro volta ao claro; escuro>claro>escuro, ao escuro; vale até quatro níveis alternados). Especificidade zero. */
@custom-variant dark (&:where([data-theme=dark], [data-theme=dark] *):not(:where([data-theme=dark] [data-theme=light], [data-theme=dark] [data-theme=light] *):not(:where([data-theme=dark] [data-theme=light] [data-theme=dark], [data-theme=dark] [data-theme=light] [data-theme=dark] *):not(:where([data-theme=dark] [data-theme=light] [data-theme=dark] [data-theme=light], [data-theme=dark] [data-theme=light] [data-theme=dark] [data-theme=light] *)))));
@custom-variant midone (&:where([data-palette=midone], [data-palette=midone] *));

{chr(10).join(inputs)}

{chr(10).join(theme)}

@utility bg-app {{ background: var(--lu-bg-app); }}
@utility w-toast {{ width: var(--lu-toast-w); }}
@utility bg-fill-brand {{ background: var(--lu-fill-brand); background-origin: border-box; background-size: 100% 100%; background-position: 100% 0; }}
@utility bg-fill-brand-y {{ background: var(--lu-fill-brand-y); background-origin: border-box; }}
@utility ring-fill-brand {{ box-shadow: inset 0 0 0 1px var(--lu-fill-brand-edge); }}

{pref(chr(10).join(render.css().splitlines()[:3]))}

/* largura do toast: cabe na tela estreita (o token --lu-toast-w vem do :root acima) */
@media (max-width: 432px) {{ :root {{ --lu-toast-w: calc(100vw - 32px); }} }}

/* derivado de --color-accent e --color-gray (oklch relativo) */
:root, [data-theme="light"]{{color-scheme:light;{derived("light")}}}
[data-theme="dark"]{{color-scheme:dark;{derived("dark")}}}
/* light aninhado em dark: o próprio elemento casa [data-theme="light"] e volta a light (como os tokens --lu-*) */

/* paletas prontas */
{pref(chr(10).join(l for l in render.css().splitlines()[3:] if '.lu-' not in l))}

{palette_inputs()}

/* data-accent (paleta midone): a cor da marca; a moldura e a escala accent-50..900 acompanham */
{accent_rules()}

/* preenchimento de marca: um gradiente do tom escuro da página ao accent, com o texto legível em toda a extensão. A ponta tem a luminosidade
   limitada a .5 (4,5:1 com o texto em qualquer accent); no escuro começa num tom quase preto da cor da marca, porque ali o inverse é claro.
   O app troca as pontas (-from, -to) ou o preenchimento inteiro; :where() não sobe a especificidade, então `:root {{ … }}` do app vence. */
:where(:root, [data-theme], [data-palette]) {{ --lu-fill-brand-from: var(--lu-inverse); --lu-fill-brand-edge: transparent; }}
:where([data-theme="dark"], [data-theme="dark"] [data-palette]) {{ --lu-fill-brand-from: color-mix(in oklab, var(--lu-on-inverse) 80%, var(--lu-accent)); --lu-fill-brand-edge: rgba(255,255,255,.14); }}
:where([data-theme="dark"] [data-theme="light"], [data-theme="dark"] [data-theme="light"] [data-palette]) {{ --lu-fill-brand-from: var(--lu-inverse); --lu-fill-brand-edge: transparent; }}
:where(:root, [data-theme], [data-palette]) {{ --lu-fill-brand-to: oklch(from var(--lu-accent) min(l, .5) c h); --lu-on-fill-brand: #fafafa; --lu-fill-brand: linear-gradient(100deg in oklab, var(--lu-fill-brand-from) 38%, var(--lu-fill-brand-to) 100%); --lu-fill-brand-y: linear-gradient(180deg in oklab, var(--lu-fill-brand-from) 25%, var(--lu-fill-brand-to) 100%); }}

@layer base {{
  /* tipo, cor e fundo do kit: no body (desligue com <body data-lu-base="off">) e em [data-ui="ledger"]; :where() não sobe a especificidade */
  :where(body:not([data-lu-base="off"])), :where([data-ui="ledger"]) {{ background: var(--lu-bg-page); color: var(--lu-ink); font-family: var(--lu-font-sans); font-size: 14px; line-height: 20px; -webkit-font-smoothing: antialiased; font-feature-settings: "cv11", "ss01"; }}
  button, input, select, textarea {{ font: inherit; color: inherit; }}
  /* o bundle/canvas não tem preflight: <small> é o do navegador (`smaller`); o preflight do Tailwind põe 80% */
  small {{ font-size: smaller; }}
  input::placeholder, textarea::placeholder {{ color: var(--lu-muted); opacity: 1; }}
  /* foco AA padrão para o que não define o seu (links, chips, itens soltos): anel sólido 2px focus-ring com 2px de folga;
     os controles do kit sobrepõem com outline-none + shadow-focus-* */
  :focus-visible {{ outline: 2px solid var(--lu-focus-ring); outline-offset: 2px; }}

  /* portais do LiveView (teleport): o contêiner do destino não participa do layout */
  [data-phx-teleported-src] {{ display: contents; }}

  /* movimento reduzido: nada anima sem parar nem demora (o spinner, indicador de carregamento, segue girando).
     !important em @layer base vence os utilitários animate-[...]; WAAPI (toaster) não é afetado. */
  @media (prefers-reduced-motion: reduce) {{
    :not([data-part="spinner"], [data-part="spinner"] *, [data-part="button-spinner"], [data-part="button-auto-spinner"]),
    :not([data-part="spinner"], [data-part="spinner"] *, [data-part="button-spinner"], [data-part="button-auto-spinner"])::before,
    :not([data-part="spinner"], [data-part="spinner"] *, [data-part="button-spinner"], [data-part="button-auto-spinner"])::after {{
      animation-duration: .01ms !important;
      animation-iteration-count: 1 !important;
      transition-duration: .01ms !important;
      scroll-behavior: auto !important;
    }}
  }}
}}

/* alto contraste (forced-colors): box-shadow é descartado e os componentes tiram o outline, então o foco e o estado
   de switch, segmented e checkbox somem. Fora do @layer de propósito: precisa vencer `focus-visible:outline-none`. */
@media (forced-colors: active) {{
  :focus-visible {{ outline: 2px solid Highlight; outline-offset: 2px; }}
  [data-part="switch-track"] {{ forced-color-adjust: none; background: Canvas; border: 2px solid ButtonText; }}
  [data-part="switch-track"]::after {{ background: ButtonText; top: calc(var(--in) - 2px); left: calc(var(--in) - 2px); }}
  [data-part="switch"][aria-checked="true"] [data-part="switch-track"] {{ background: Highlight; border-color: Highlight; }}
  [data-part="switch"][aria-checked="true"] [data-part="switch-track"]::after {{ background: HighlightText; }}
  [data-part="segmented-item"][aria-pressed="true"], [data-part="segmented-item"][aria-selected="true"] {{ forced-color-adjust: none; background: Highlight; color: HighlightText; }}
  [data-part="checkbox-input"]:checked, [data-part="checkbox-input"]:indeterminate {{ forced-color-adjust: none; background: Highlight; border-color: Highlight; }}
  [data-part="checkbox-input"]:checked::after, [data-part="checkbox-input"]:indeterminate::after {{ border-color: HighlightText; }}
  [data-part="checkbox-input"]:indeterminate::after {{ background: HighlightText; }}
}}

{SPA_ENTER}

{MOTION_ENTER}

{SPA_NAV}

/* variáveis animadas (registradas: interpolam nos @keyframes) */
{properties()}

/* keyframes do kit (os componentes usam via animate-[nome_…]) */
{keyframes()}
"""
out = os.environ.get("LEDGER_UI_CSS_OUT") or os.path.join(ref.REPO, "assets", "css", "ledger_ui.css")
os.makedirs(os.path.dirname(out), exist_ok=True)
open(out, "w").write(css)
print("ok", out, len(css))
