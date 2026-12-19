defmodule LedgerUI.Components.Illustration do
  @moduledoc """
  Light illustrations for empty states and result screens, drawn with the theme tokens (or
  inline SVG), so the package needs no static images. The sketch and the girl with the box are
  styled only with Tailwind utilities.

      <.illustration name="empty" />
      <.illustration name="success" />
      <.empty_box class="h-28" />
      <.summit class="h-48 w-full" />
      <.scene name="voyage" />

    * `illustration/1`: a small card sketch with a round icon badge, in five states:
      `empty`, `success`, `error`, `search` and `offline`. `empty-inbox` is accepted for
      `empty`. `tone` and `icon` override the preset.
    * `empty_box/1`: a girl with a box, for an empty area.
    * `summit/1`: the landscape of `hero_card` and `auth_art` (`svg[data-part=summit]`), cropped to fill its box.
    * `scene/1`: portrait scenes (`voyage`, `lighthouse`, `balloons`, `aurora`, viewBox 300x500) for the
      picture half of `auth_split`, and the landscape `secure` scene (viewBox 400x300) of
      `auth_split variant="panel"`: a statement card, a shield with a padlock, a seal and a "2 etapas" block.
      See `scene/1`.

  An illustration always comes with a title and a sentence; never alone.
  """
  use LedgerUI.Component

  @presets %{
    "empty" => {"neutral", "inbox"},
    "empty-inbox" => {"neutral", "inbox"},
    "success" => {"success", "check-circle"},
    "error" => {"error", "x-circle"},
    "search" => {"info", "search"},
    "offline" => {"warning", "wifi"}
  }
  @tones ~w(primary neutral success error info warning)

  attr :name, :string, default: "empty", values: Map.keys(@presets)
  attr :tone, :string, default: nil, values: [nil | @tones], doc: "Overrides the preset's colour."

  attr :color, :string,
    default: nil,
    values: [nil | @tones],
    doc: "The same as `tone`; `tone` wins when both are given."

  attr :icon, :string, default: nil, doc: "Overrides the preset's icon."
  attr :class, :any, default: nil
  attr :rest, :global

  def illustration(assigns) do
    changed0 = assigns.__changed__
    {tone, icon} = @presets[assigns.name]

    assigns =
      assigns
      |> assign(:vars, LedgerUI.Color.vars(assigns.tone || assigns.color || tone))
      |> assign(:icon_name, assigns.icon || icon)

    assigns =
      settle(assigns, changed0,
        vars: [:tone, :color, :name],
        icon_name: [:icon, :name]
      )

    ~H"""
    <div data-part="illustration" class={["relative h-[90px] w-[120px]", @vars, @class]} {@rest}>
      <span
        data-part="illustration-card"
        class="absolute inset-x-5 inset-y-2.5 rounded-lg bg-sunken shadow-[inset_0_0_0_1px_var(--lu-line)]"
      ></span><span
        data-part="illustration-line"
        class="absolute top-[26px] left-[34px] h-2 w-[52px] rounded-[4px] bg-line-strong"
      ></span><span
        data-part="illustration-line"
        class="absolute top-[42px] left-[34px] h-2 w-9 rounded-[4px] bg-line-strong"
      ></span><span
        data-part="illustration-badge"
        class="absolute right-3 bottom-1.5 grid size-[34px] place-items-center rounded-full bg-(--c-soft) text-(--c-ink) shadow-[0_0_0_4px_var(--lu-bg-panel)]"
      ><.icon name={@icon_name} size="md" /></span>
    </div>
    """
  end

  attr :class, :any, default: "h-36", doc: "Sets the size; the width follows the height."
  attr :rest, :global

  attr :label, :string, default: nil, doc: "The accessible name; default: the locale's \"Empty\"."

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def empty_box(assigns) do
    assigns = I18n.texts(assigns, label: "illustration.empty")

    ~H"""
    <svg
      data-part="empty-box"
      class={@class}
      viewBox="0 0 160 180"
      role="img"
      aria-label={@label}
      {@rest}
    >
      <ellipse cx="80" cy="168" rx="52" ry="7" class="fill-sunken" />
      <path
        d="M44 112h72l-6 50H50z"
        class="fill-selected stroke-line-strong"
        stroke-width="2"
        stroke-linejoin="round"
      />
      <path
        d="M38 100h84l-4 14H42z"
        class="fill-sunken stroke-line-strong"
        stroke-width="2"
        stroke-linejoin="round"
      />
      <path d="M62 124h36" class="stroke-line-strong" stroke-width="3" stroke-linecap="round" />
      <path d="M62 52c0-20 36-20 36 0v8H62z" class="fill-ink" />
      <circle cx="80" cy="66" r="15" class="fill-panel stroke-ink" stroke-width="2" />
      <circle cx="75" cy="66" r="1.6" class="fill-ink" />
      <circle cx="85" cy="66" r="1.6" class="fill-ink" />
      <path
        d="M76 72q4 3 8 0"
        class="fill-none stroke-ink"
        stroke-width="1.6"
        stroke-linecap="round"
      />
      <path d="M66 84h28l4 18H62z" class="fill-accent-500" />
      <path
        d="M62 90l-12 14M98 90l12 14"
        class="stroke-accent-500"
        stroke-width="6"
        stroke-linecap="round"
      />
    </svg>
    """
  end

  attr :id, :string,
    default: "hs",
    doc: "Prefix of the SVG's gradient ids (`hs-sky`...); give each summit on a page its own."

  attr :tone, :string,
    default: "teal",
    doc:
      "Kept for compatibility and ignored: the palette follows the theme (`--lu-hero-*`); free-form, not an enum."

  attr :class, :any, default: nil
  attr :rest, :global

  @doc """
  The summit landscape of the design: sky, sun, stars, three ridges and a dotted trail, painted with
  the `--lu-hero-*` tokens (light, dark and `crepusculo`, defined by the theme: no host class needed).
  It fills its box, cropping the sides (give it a size: `class="size-full"`). The groups keep the
  short names `sun`, `sun-c`, `st`, `m1`..`m3` and `ln` as hooks for animations. Decorative: `aria-hidden`. This is the only drawing of it: `hero_summit/1` and `auth_art/1` render it.
  """
  def summit(assigns) do
    ~H"""
    <svg
      data-part="summit"
      class={cx(["block", @class])}
      viewBox="0 0 520 300"
      preserveAspectRatio="xMidYMid slice"
      aria-hidden="true"
      {@rest}
    >
      <defs>
        <linearGradient id={"#{@id}-sky"} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stop-color="var(--lu-hero-sky1)" />
          <stop offset="1" stop-color="var(--lu-hero-sky2)" />
        </linearGradient>
        <linearGradient id={"#{@id}-m1"} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stop-color="var(--lu-hero-m1a)" />
          <stop offset="1" stop-color="var(--lu-hero-m1b)" />
        </linearGradient>
        <linearGradient id={"#{@id}-m2"} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stop-color="var(--lu-hero-m2a)" />
          <stop offset="1" stop-color="var(--lu-hero-m2b)" />
        </linearGradient>
        <linearGradient id={"#{@id}-m3"} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stop-color="var(--lu-hero-m3a)" />
          <stop offset="1" stop-color="var(--lu-hero-m3b)" />
        </linearGradient>
        <radialGradient id={"#{@id}-sun"} cx=".5" cy=".5" r=".5">
          <stop offset="0" stop-color="var(--lu-hero-sun)" />
          <stop offset="1" stop-color="var(--lu-hero-sun)" stop-opacity="0" />
        </radialGradient>
      </defs>
      <rect width="520" height="300" fill={"url(##{@id}-sky)"} />
      <circle class="sun" cx="350" cy="110" r="90" fill={"url(##{@id}-sun)"} />
      <circle class="sun-c" cx="350" cy="110" r="26" fill="var(--lu-hero-sun)" opacity=".9" />
      <g data-part="summit-stars" class="st fill-white opacity-0 dark:opacity-70">
        <circle cx="90" cy="40" r="1.2" />
        <circle cx="160" cy="70" r="1" />
        <circle cx="430" cy="34" r="1.3" />
        <circle cx="470" cy="80" r="1" />
        <circle cx="250" cy="28" r="1" />
      </g>
      <path
        class="m3"
        d="M0 205 L70 150 L120 175 L190 110 L250 160 L310 120 L380 170 L450 125 L520 160 V300 H0 Z"
        fill={"url(##{@id}-m3)"}
      />
      <path
        class="m2"
        d="M0 235 L60 200 L130 225 L210 170 L270 210 L340 185 L420 225 L520 190 V300 H0 Z"
        fill={"url(##{@id}-m2)"}
      />
      <path
        class="m1"
        d="M0 268 L90 238 L170 258 L260 228 L350 262 L440 240 L520 258 V300 H0 Z"
        fill={"url(##{@id}-m1)"}
      />
      <path
        class="ln"
        d="M180 300 C 230 270, 300 268, 330 250 S 400 230, 430 238"
        fill="none"
        stroke="var(--lu-hero-line)"
        stroke-width="1.5"
        stroke-dasharray="3 5"
        pathLength="1"
      />
    </svg>
    """
  end

  @viewboxes %{"secure" => "0 0 400 300"}

  attr :name, :string, required: true, values: ~w(voyage lighthouse balloons aurora secure)

  attr :position, :string,
    default: "xMidYMid",
    doc:
      "Where the crop holds (`preserveAspectRatio`): `xMidYMax` keeps the bottom, `xMinYMid` the left."

  attr :label, :string, default: "", doc: "Read by screen readers; leave empty for decoration."
  attr :class, :any, default: "h-full w-full"

  attr :rest, :global,
    doc:
      "`id` goes on the `<svg>` and, in the `secure` scene, is also the prefix of the ids of its `clipPath` and gradients (`<id>-cc`, `<id>-sc`, `<id>-sh`; default `lu-scene`): give each `secure` on a page its own."

  @doc """
  A drawn scene, only inline SVG. `voyage`, `lighthouse`, `balloons` and `aurora` are portrait pictures
  with fixed colours (viewBox `0 0 300 500`).

  `secure` is the scene of `auth_split variant="panel"` (viewBox `0 0 400 300`, so size it with a class such
  as `h-[300px] w-[400px]`): a statement card (masked balance and three rows), a shield in an accent gradient
  with a padlock, a green seal with a check, a dashed orbit with two dots and a "2 etapas" block with six
  dots. It is painted only with `color-mix` of the theme tokens (no hex), so it follows the theme (light,
  dark, palette), and it loops a 7s cycle written in the generated CSS (`lu-scene-secure-*` keyframes): a
  scan band runs down the card, the padlock closes, the seal pops and the six dots appear one by one. With
  `prefers-reduced-motion` everything stays still in the final state (padlock closed, no scan band, orbit
  dots hidden). Give each `secure` on a page its own `id`.

      <.scene name="secure" id="login-scene" class="h-[300px] w-[400px]" />
  """
  def scene(assigns) do
    changed0 = assigns.__changed__
    assigns = assign(assigns, :aspect, assigns.position <> " slice")
    assigns = assign(assigns, :viewbox, Map.get(@viewboxes, assigns.name, "0 0 300 500"))
    assigns = assign(assigns, :scene_id, assigns.rest[:id] || "lu-scene")
    assigns = settle(assigns, changed0, aspect: [:position], viewbox: [:name], scene_id: [:rest])

    ~H"""
    <svg
      data-part="scene"
      data-scene={@name}
      class={@class}
      viewBox={@viewbox}
      preserveAspectRatio={@aspect}
      role={if @label != "", do: "img"}
      aria-label={if @label != "", do: @label}
      aria-hidden={if @label == "", do: "true"}
      {@rest}
    >
      {scene_art(@name, @scene_id)}
    </svg>
    """
  end

  defp scene_art("voyage", _id) do
    assigns = %{}

    ~H"""
    <rect width="300" height="500" fill="#bfe3f2" />
    <circle cx="220" cy="110" r="34" fill="#fff4cf" />
    <path d="M30 120q20-18 46-4q18-14 40 2z" fill="#fff" opacity=".9" />
    <rect y="300" width="300" height="200" fill="#2a7ea6" />
    <path d="M0 330q37-14 75 0t75 0 75 0 75 0v170H0z" fill="#226d92" />
    <path d="M70 340h160l-24 36H96z" fill="#7a4b2a" />
    <path d="M150 340V150" stroke="#4a2f1b" stroke-width="5" />
    <path d="M150 160q60 40 60 130h-60zM144 180q-46 30-46 110h46z" fill="#fff" />
    <path d="M0 470q30-60 70-40-20 20-10 40zM300 460q-30-70-70-50 24 20 14 50z" fill="#2f7a4d" />
    """
  end

  defp scene_art("lighthouse", _id) do
    assigns = %{}

    ~H"""
    <rect width="300" height="500" fill="#2b2a5a" />
    <rect y="260" width="300" height="240" fill="#1c1b3d" />
    <circle cx="60" cy="90" r="2" fill="#fff" /><circle cx="230" cy="60" r="2" fill="#fff" /><circle
      cx="140"
      cy="130"
      r="1.6"
      fill="#fff"
    />
    <path d="M150 170 L-20 140 V200z M150 170 L320 140 V200z" fill="#ffe9a8" opacity=".35" />
    <path d="M0 400q80-60 180-40t120 10v130H0z" fill="#3a3a30" />
    <path d="M132 400 142 220h16l10 180z" fill="#f4f1ea" />
    <path d="M138 270h24l-1 18h-22zM135 330h30l-1 18h-28z" fill="#c9503f" />
    <rect x="136" y="196" width="28" height="24" fill="#ffe9a8" />
    <path d="M130 196h40l-20-22z" fill="#c9503f" />
    """
  end

  defp scene_art("balloons", _id) do
    assigns = %{}

    ~H"""
    <rect width="300" height="500" fill="#ffe0c2" />
    <circle cx="80" cy="120" r="40" fill="#fff3d6" />
    <ellipse cx="110" cy="190" rx="34" ry="42" fill="#e5603f" />
    <ellipse cx="200" cy="130" rx="28" ry="36" fill="#1f9282" />
    <ellipse cx="230" cy="260" rx="24" ry="30" fill="#e8b04a" />
    <path d="M110 232v22M200 166v20M230 290v18" stroke="#6b4a2f" stroke-width="2" />
    <rect x="102" y="254" width="16" height="12" fill="#7a4b2a" /><rect
      x="192"
      y="186"
      width="16"
      height="12"
      fill="#7a4b2a"
    /><rect x="224" y="308" width="12" height="10" fill="#7a4b2a" />
    <path d="M0 400q90-70 180-30t120-20v150H0z" fill="#6fb36f" />
    <path d="M0 450q110-50 200-14t100-6v70H0z" fill="#3f8f55" />
    """
  end

  defp scene_art("aurora", _id) do
    assigns = %{}

    ~H"""
    <rect width="300" height="500" fill="#0c1a2e" />
    <path d="M0 140q80-90 150-30t150-40v120q-80 40-150-10T0 250z" fill="#3ddc97" opacity=".35" />
    <path d="M0 190q90-70 160-20t140-30v80q-70 30-140-10T0 280z" fill="#7a6cf0" opacity=".3" />
    <circle cx="50" cy="60" r="1.6" fill="#fff" /><circle cx="210" cy="40" r="1.6" fill="#fff" /><circle
      cx="120"
      cy="90"
      r="1.2"
      fill="#fff"
    />
    <path d="M0 400 90 290l50 70 60-90 100 130v100H0z" fill="#e8eef5" />
    <path d="M0 450 70 380l60 50 70-60 100 90v40H0z" fill="#9db3c9" />
    <rect x="120" y="412" width="60" height="44" fill="#4a2f1b" /><path
      d="M112 414l38-26 38 26z"
      fill="#e8eef5"
    />
    <rect x="140" y="426" width="14" height="14" fill="#ffd36e" />
    """
  end

  # The secure scene (400x300), copied from the canvas board; the canvas tokens are the `--lu-*` of the kit.
  # The base style of each animated part is its FINAL state (padlock closed, seal and digits shown, no scan
  # band): the `animate-*` classes play the 7s cycle from the keyframes of the generated CSS, and
  # `motion-reduce:animate-none` leaves the final state. The orbit dots are SMIL (`animateMotion`), which CSS
  # cannot stop: with `prefers-reduced-motion` they are hidden.
  defp scene_art("secure", id) do
    assigns = %{id: id}

    ~H"""
    <defs>
      <clipPath id={"#{@id}-cc"}><rect x="40" y="40" width="190" height="180" rx="14" /></clipPath>
      <linearGradient id={"#{@id}-sc"} x1="0" y1="0" x2="0" y2="1">
        <stop offset="0" stop-color="var(--lu-accent-500)" stop-opacity="0" />
        <stop offset=".6" stop-color="var(--lu-accent-500)" stop-opacity=".16" />
        <stop offset="1" stop-color="var(--lu-accent-500)" stop-opacity=".5" />
      </linearGradient>
      <linearGradient id={"#{@id}-sh"} x1="0" y1="0" x2="0" y2="1">
        <stop
          offset="0"
          stop-color="color-mix(in oklab,var(--lu-accent-500) 88%,var(--lu-bg-panel))"
        />
        <stop offset="1" stop-color="var(--lu-accent-500)" />
      </linearGradient>
    </defs>
    <ellipse
      cx="240"
      cy="258"
      rx="120"
      ry="9"
      fill="color-mix(in oklab,var(--lu-ink) 6%,transparent)"
    />
    <g transform="rotate(-12 255 160)">
      <ellipse
        cx="255"
        cy="160"
        rx="118"
        ry="36"
        fill="none"
        stroke="var(--lu-accent-500)"
        stroke-opacity=".35"
        stroke-width="1.5"
        stroke-dasharray="2 6"
      />
      <circle class="motion-reduce:hidden" r="4" fill="var(--lu-accent-500)">
        <animateMotion
          dur="6s"
          repeatCount="indefinite"
          path="M137 160 a118 36 0 1 0 236 0 a118 36 0 1 0 -236 0"
        />
      </circle>
      <circle class="motion-reduce:hidden" r="3" fill="var(--lu-pos)">
        <animateMotion
          dur="6s"
          begin="-3s"
          repeatCount="indefinite"
          path="M137 160 a118 36 0 1 0 236 0 a118 36 0 1 0 -236 0"
        />
      </circle>
    </g>
    <rect
      x="40"
      y="40"
      width="190"
      height="180"
      rx="14"
      fill="var(--lu-bg-panel)"
      stroke="var(--lu-line-strong)"
      stroke-width="1.5"
    />
    <text x="58" y="68" font-size="10" fill="var(--lu-muted)">Saldo da empresa</text>
    <text
      x="58"
      y="94"
      font-size="18"
      font-weight="600"
      fill="var(--lu-ink)"
      letter-spacing="1"
    >
      R$ ••••••
    </text>
    <line x1="58" y1="106" x2="212" y2="106" stroke="var(--lu-line)" />
    <circle
      cx="60"
      cy="124"
      r="6"
      fill="color-mix(in oklab,var(--lu-accent-500) 18%,var(--lu-bg-panel))"
    />
    <rect x="74" y="121" width="78" height="6" rx="3" fill="var(--lu-line-strong)" />
    <rect
      x="186"
      y="121"
      width="28"
      height="6"
      rx="3"
      fill="color-mix(in oklab,var(--lu-ink) 12%,var(--lu-bg-panel))"
    />
    <circle
      cx="60"
      cy="150"
      r="6"
      fill="color-mix(in oklab,var(--lu-accent-500) 26%,var(--lu-bg-panel))"
    />
    <rect x="74" y="147" width="62" height="6" rx="3" fill="var(--lu-line-strong)" />
    <rect
      x="186"
      y="147"
      width="28"
      height="6"
      rx="3"
      fill="color-mix(in oklab,var(--lu-ink) 12%,var(--lu-bg-panel))"
    />
    <circle
      cx="60"
      cy="176"
      r="6"
      fill="color-mix(in oklab,var(--lu-accent-500) 34%,var(--lu-bg-panel))"
    />
    <rect x="74" y="173" width="90" height="6" rx="3" fill="var(--lu-line-strong)" />
    <rect
      x="186"
      y="173"
      width="28"
      height="6"
      rx="3"
      fill="color-mix(in oklab,var(--lu-ink) 12%,var(--lu-bg-panel))"
    />
    <g clip-path={"url(##{@id}-cc)"}>
      <rect
        class="opacity-0 animate-[lu-scene-secure-scan_7s_ease-in-out_infinite] motion-reduce:animate-none"
        x="40"
        y="14"
        width="190"
        height="34"
        fill={"url(##{@id}-sc)"}
      />
      <rect
        class="opacity-0 animate-[lu-scene-secure-scan_7s_ease-in-out_infinite] motion-reduce:animate-none"
        x="40"
        y="47"
        width="190"
        height="1.5"
        fill="var(--lu-accent-500)"
        opacity=".7"
      />
    </g>
    <path
      d="M255 70 C 285 84, 305 86, 317 86 L317 150 C317 202 286 230 255 246 C 224 230 193 202 193 150 L193 86 C 205 86 225 84 255 70 Z"
      fill={"url(##{@id}-sh)"}
      stroke="var(--lu-bg-panel)"
      stroke-width="3"
    />
    <path
      d="M255 88 C 277 99, 292 101, 301 101 L301 150 C301 190 280 212 255 226 C 230 212 209 190 209 150 L209 101 C 218 101 233 99 255 88 Z"
      fill="color-mix(in oklab,var(--lu-on-accent) 14%,transparent)"
    />
    <path
      class="animate-[lu-scene-secure-lock_7s_cubic-bezier(.3,1.4,.5,1)_infinite] motion-reduce:animate-none"
      d="M244 150 v-12 a11 11 0 0 1 22 0 v12"
      fill="none"
      stroke="var(--lu-on-accent)"
      stroke-width="5"
      stroke-linecap="round"
    />
    <rect x="232" y="148" width="46" height="38" rx="8" fill="var(--lu-on-accent)" />
    <circle cx="255" cy="164" r="4.5" fill="var(--lu-accent-600)" />
    <rect x="253" y="166" width="4" height="9" rx="2" fill="var(--lu-accent-600)" />
    <g class="origin-center [transform-box:fill-box] animate-[lu-scene-secure-seal_7s_ease-in-out_infinite] motion-reduce:animate-none">
      <circle
        cx="304"
        cy="222"
        r="14"
        fill="var(--lu-pos)"
        stroke="var(--lu-bg-sunken)"
        stroke-width="3"
      />
      <path
        d="M298 222.5l4 4 8-8.5"
        fill="none"
        stroke="var(--lu-on-accent)"
        stroke-width="2.4"
        stroke-linecap="round"
        stroke-linejoin="round"
      />
    </g>
    <rect
      x="306"
      y="26"
      width="80"
      height="52"
      rx="10"
      fill="var(--lu-bg-panel)"
      stroke="var(--lu-line-strong)"
      stroke-width="1.5"
    />
    <text x="318" y="44" font-size="9" font-weight="600" fill="var(--lu-muted)">2 etapas</text>
    <circle
      class="origin-center [transform-box:fill-box] animate-[lu-scene-secure-dig_7s_ease-out_infinite] motion-reduce:animate-none"
      cx="318"
      cy="62"
      r="3.4"
      fill="var(--lu-ink)"
    />
    <circle
      class="origin-center [transform-box:fill-box] animate-[lu-scene-secure-dig_7s_ease-out_.12s_infinite] motion-reduce:animate-none"
      cx="329"
      cy="62"
      r="3.4"
      fill="var(--lu-ink)"
    />
    <circle
      class="origin-center [transform-box:fill-box] animate-[lu-scene-secure-dig_7s_ease-out_.24s_infinite] motion-reduce:animate-none"
      cx="340"
      cy="62"
      r="3.4"
      fill="var(--lu-ink)"
    />
    <circle
      class="origin-center [transform-box:fill-box] animate-[lu-scene-secure-dig_7s_ease-out_.36s_infinite] motion-reduce:animate-none"
      cx="351"
      cy="62"
      r="3.4"
      fill="var(--lu-ink)"
    />
    <circle
      class="origin-center [transform-box:fill-box] animate-[lu-scene-secure-dig_7s_ease-out_.48s_infinite] motion-reduce:animate-none"
      cx="362"
      cy="62"
      r="3.4"
      fill="var(--lu-ink)"
    />
    <circle
      class="origin-center [transform-box:fill-box] animate-[lu-scene-secure-dig_7s_ease-out_.6s_infinite] motion-reduce:animate-none"
      cx="373"
      cy="62"
      r="3.4"
      fill="var(--lu-ink)"
    />
    """
  end
end
