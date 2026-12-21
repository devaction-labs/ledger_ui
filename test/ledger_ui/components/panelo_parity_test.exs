defmodule LedgerUI.Components.PaneloParityTest do
  # Round 2 of the Panelo direction: the measures of the board "Paridade de componentes".
  use ExUnit.Case, async: true
  alias LedgerUI.Components.Toast
  import Phoenix.Component
  import Phoenix.LiveViewTest

  import LedgerUI.Components.{
    Avatar,
    Badge,
    Button,
    CommandPalette,
    Input,
    DatePicker,
    Segmented,
    Select,
    Tag,
    Toast
  }

  defp html(fun), do: rendered_to_string(fun.())

  describe "tag" do
    test "24px, px 6, gap 6, radius 8, 12.5px/400" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.tag as="span">Interno</.tag>|
        end)

      for c <- ~w(h-6 px-1.5 gap-1.5 rounded-sm text-[12.5px] font-normal), do: assert(out =~ c)
      refute out =~ "h-[22px]"
    end

    test "the neutral tag is ink 5.5% with the text at 85%; outline has the line-strong border" do
      soft =
        html(fn ->
          assigns = %{}
          ~H|<.tag as="span">Interno</.tag>|
        end)

      assert soft =~ "bg-ink/[5.5%]"
      assert soft =~ "text-ink/85"

      outline =
        html(fn ->
          assigns = %{}
          ~H|<.tag as="span" variant="outline">Interno</.tag>|
        end)

      assert outline =~ "border-line-strong"
    end

    test "a tone is tone-bg + tone-fg without a border colour; the dot is the solid tone" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.tag as="span" tone="violet" dot>Novo</.tag>|
        end)

      assert out =~ "bg-tone-violet-bg"
      assert out =~ "text-tone-violet-fg"
      assert out =~ "bg-tone-violet-solid"
      assert out =~ "size-1.5"
      refute out =~ "border-tone-violet-bd"
    end
  end

  describe "badge" do
    test "24px, radius 8, 12.5px/400 and the neutral look" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.badge>Pago</.badge>|
        end)

      for c <-
            ~w(h-6 px-1.5 gap-1.5 rounded-sm text-[12.5px] font-normal bg-ink/[5.5%] text-ink/85),
          do: assert(out =~ c)
    end
  end

  describe "avatar" do
    test "a rounded square (radius 25%), initials 9px/600 -0.02em, not a circle" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.avatar name="Ana Nogueira" />|
        end)

      assert out =~ "rounded-[25%]"
      assert out =~ "tracking-[-.02em]"
      assert out =~ "max(9px,calc(var(--s)*.32))"
      assert out =~ "--s:28px"
      refute out =~ "rounded-full"
    end

    test "shape=circle stays available" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.avatar name="Ana Nogueira" shape="circle" />|
        end)

      assert out =~ "rounded-full"
    end

    test "the group overlaps 5px, rings 2px and the +N is 28px, radius 25%, violet 11/600" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.avatar_group more={4}><.avatar name="Ana Nogueira" /></.avatar_group>|
        end)

      assert out =~ "-ml-[5px]"
      assert out =~ "0_0_0_2px_var(--lu-bg-shell)"
      assert out =~ "rounded-[25%]"
      assert out =~ "text-[11px] font-semibold"
      assert out =~ "bg-tone-violet-bg"
      assert out =~ "+4"
    end
  end

  describe "button" do
    test "sizes 36 / 32 / 28 / 40 with radius 10 / 8 / 8 / 10 and 13px/500 (lg 14)" do
      for {size, h, r, t} <- [
            {"md", "h-9", "rounded-md", "text-[13px]"},
            {"sm", "h-8", "rounded-sm", "text-[13px]"},
            {"xs", "h-7", "rounded-sm", "text-[13px]"},
            {"lg", "h-10", "rounded-md", "text-sm"}
          ] do
        out =
          html(fn ->
            assigns = %{size: size}
            ~H|<.button size={@size} variant="outline">Salvar</.button>|
          end)

        for c <- [h, r, t, "font-medium"], do: assert(out =~ c, "#{size}: #{c}")
      end
    end

    test "outline is panel with the line-strong border and no shadow; soft is tray; link is muted" do
      outline =
        html(fn ->
          assigns = %{}
          ~H|<.button variant="outline">Salvar</.button>|
        end)

      assert outline =~ "border-line-strong bg-panel"
      refute outline =~ " shadow-"

      soft =
        html(fn ->
          assigns = %{}
          ~H|<.button variant="soft">Salvar</.button>|
        end)

      assert soft =~ "bg-tray"

      link =
        html(fn ->
          assigns = %{}
          ~H|<.button variant="link">Limpar</.button>|
        end)

      assert link =~ "text-muted"
    end

    test "the main action has px 14 and gap 6" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.button color="mono">Novo contato</.button>|
        end)

      assert out =~ "px-3.5"
      assert out =~ "gap-1.5"
      assert out =~ "bg-inverse text-on-inverse"
    end

    test "kbd is 18x18, radius 5, on-inverse 15% on the filled button" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.button kbd="K">Perguntar</.button>|
        end)

      assert out =~ "h-[18px] min-w-[18px]"
      assert out =~ "rounded-[5px]"
      assert out =~ "var(--c-on)_15%"
    end

    test "the icon button is 36px, radius 10, panel with a line-card/70 border and a 6px neg dot" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.button variant="outline" icon="bell" dot aria-label="Notificações" />|
        end)

      for c <- ~w(w-9 h-9 rounded-md border-line-card/70 bg-panel), do: assert(out =~ c)
      assert out =~ "size-1.5"
      assert out =~ "bg-neg"
      assert out =~ "var(--lu-bg-panel)"

      top =
        html(fn ->
          assigns = %{}
          ~H|<.button canvas appearance="topbar" icon="bell" pip aria-label="Avisos" />|
        end)

      assert top =~ "size-9"
      assert top =~ "rounded-md"
      assert top =~ "border-line-card/70"
    end
  end

  describe "field size=sm (#240)" do
    test "input: 32px, radius 8, px 10, icon 16px muted" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.input name="q" size="sm" icon="search" />|
        end)

      for c <- ~w(h-8 px-2.5 rounded-[8px] size-4 text-muted), do: assert(out =~ c)
      refute out =~ "rounded-[9px]"
      refute out =~ "size-[18px]"
    end

    test "input md keeps the 18px ink icon" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.input name="q" icon="search" />|
        end)

      assert out =~ "h-9"
      assert out =~ "size-[18px]"
    end

    test "select sm: 32px, radius 8, icon 16px muted" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.select native id="s" name="s" size="sm" icon="search" options={["a"]} />|
        end)

      for c <- ~w(h-8 rounded-[8px] size-4 text-muted), do: assert(out =~ c)
      refute out =~ "rounded-[9px]"
    end

    test "date_picker sm: 32px, radius 8, calendar icon 16px muted" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.date_picker id="d" name="d" size="sm" />|
        end)

      for c <- ~w(h-8 px-2.5 rounded-[8px] size-4 text-muted), do: assert(out =~ c)
    end
  end

  describe "input and segmented" do
    test "placeholder is muted" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.input name="q" placeholder="Buscar" />|
        end)

      assert out =~ "placeholder:text-muted"
    end

    test "segmented: the idle item is 400 and the chosen one 500" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.segmented name="v" value="day" options={[{"Dia", "day"}, {"Semana", "week"}]} />|
        end)

      assert out =~ "font-normal"
      assert out =~ "aria-pressed:font-medium"
    end
  end

  describe "command trigger" do
    test "is the sidebar command button: 32px, radius 9, ink 3%, ring line-card/70" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.command_palette id="cmd" variant="trigger" label="Comando" />|
        end)

      for c <- [
            "h-8",
            "rounded-[9px]",
            "bg-ink/3",
            "border-line-card/70",
            "text-[13.5px]",
            "text-muted/80"
          ],
          do: assert(out =~ c)

      assert out =~ ~s(data-part="command-trigger")
      assert out =~ "text-[12px] text-subtle"
      assert out =~ ">/</span>"
      assert out =~ "Comando"
    end

    test "kbd={false} hides the shortcut and the default label is translated" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.command_palette id="cmd" variant="trigger" kbd={false} locale="pt_BR" />|
        end)

      refute out =~ "command-trigger-kbd"
      assert out =~ "Comando"
    end

    test "icon defaults to search and can be changed" do
      default =
        html(fn ->
          assigns = %{}
          ~H|<.command_palette id="cmd" variant="trigger" />|
        end)

      assert default =~ ~s(data-icon="search")

      custom =
        html(fn ->
          assigns = %{}
          ~H|<.command_palette id="cmd" variant="trigger" icon="command" />|
        end)

      assert custom =~ ~s(data-icon="command")
      refute custom =~ ~s(data-icon="search")
    end
  end

  describe "status_toast" do
    test "look board: the same surface (bg-panel, line-strong 1px, radius 12, shadow-popover, 400 x 56)" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.status_toast look="board" state="ok" title="Done" />|
        end)

      for c <- [
            "bg-panel",
            "border-line-strong",
            "rounded-[12px]",
            "shadow-popover",
            "w-(--lu-toast-w)",
            "flex-none"
          ] do
        assert out =~ c, c
      end

      refute out =~ "rounded-[15px]"
    end

    test "the container is the Panelo surface: bg-panel, line-strong border, radius 12, 400 x 56" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.status_toast state="ok" title="Done" />|
        end)

      for c <- [
            "bg-panel",
            "border-line-strong",
            "rounded-[12px]",
            "w-(--lu-toast-w)",
            "max-[432px]:max-w-full",
            "flex-none",
            "py-2.5 pr-2.5 pl-3",
            "gap-2.5",
            "text-[14px]",
            "shadow-popover",
            "h-14"
          ] do
        assert out =~ c, c
      end

      refute out =~ "--stp"
      refute out =~ "color-mix"
    end

    test "the message is ink 85% and the names are ink 600" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.status_toast state="ok">Sent <b>ORD-7</b></.status_toast>|
        end)

      assert out =~ "min-w-0 flex-1 text-ink/85"
      assert out =~ "[&amp;_b]:font-semibold"
      assert out =~ "[&amp;_b]:text-ink"
    end

    test "run is water: 18px lead, the rim is its ::after, the liquid is cut by a 5.5px circle" do
      auto =
        html(fn ->
          assigns = %{}
          ~H|<.status_toast state="run" title="Working" />|
        end)

      assert auto =~ ~s(data-part="status-toast-lead")
      assert auto =~ ~s(data-part="status-toast-liquid")
      assert auto =~ "size-[18px]"
      assert auto =~ "[--stc:var(--lu-accent-500)]"
      assert auto =~ "[--stw:color-mix(in_oklab,var(--lu-accent-500)_55%,var(--lu-bg-panel))]"

      # the rim is `lead::after` (inset 0, 1.5px inset shadow of --stc, above the water), never a shadow of the lead
      for c <- [
            "after:absolute",
            "after:inset-0",
            "after:rounded-full",
            "after:pointer-events-none",
            "after:z-1"
          ] do
        assert auto =~ c, c
      end

      assert auto =~ "after:shadow-[inset_0_0_0_1.5px_var(--stc)]"
      refute auto =~ ~r/class="relative box-border size-\[18px\][^"]* shadow-\[inset/

      # uniform 2px gap: a clip-path circle, never an inset
      assert auto =~ "[clip-path:circle(5.5px_at_50%_50%)]"
      assert auto =~ "absolute inset-0 overflow-hidden rounded-full"
      refute auto =~ "inset-[3px]"
      refute auto =~ "conic-gradient"
      refute auto =~ "lu-ringfill"
      refute auto =~ "mask"

      # the background under the waves and the two waves (4s, the second turns back)
      assert auto =~
               "bg-[linear-gradient(to_top,var(--stw)_calc(var(--lu-stp)_-_8%),color-mix(in_oklab,var(--lu-accent-500)_8%,transparent)_0)]"

      assert auto =~ "before:rounded-[42%]"
      assert auto =~ "after:rounded-[38%]"
      assert auto =~ "before:animate-[lu-st-wave_4s_linear_infinite]"
      assert auto =~ "after:animate-[lu-st-wave_4s_linear_infinite_reverse]"
      assert auto =~ "before:[translate:0_calc(var(--lu-stp)_*_-1.12_/_2.4)]"
      assert auto =~ "motion-reduce:before:animate-none"

      # no level: it fills by itself, 6s
      assert auto =~ "animate-[lu-st-fill_6s_ease-in-out_infinite]"
      refute auto =~ "style="

      level =
        html(fn ->
          assigns = %{}
          ~H|<.status_toast state="run" percent={40} title="Working" />|
        end)

      assert level =~ ~s(style="--lu-stp:40%")
      assert level =~ "[transition:--lu-stp_500ms]"
      assert level =~ ">40%</span>"
      assert level =~ "font-mono text-xs"
      assert level =~ "tabular-nums"
      refute level =~ "lu-st-fill"
    end

    test "the queue is a dashed 1.5px subtle ring with no fill" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.status_toast state="queue" title="Waiting" />|
        end)

      assert out =~ "size-[18px]"
      assert out =~ "border-[1.5px] border-dashed border-subtle"
      refute out =~ "conic-gradient"
      refute out =~ "status-toast-liquid"
      refute out =~ "animate-"
      refute out =~ "lu-stp"
    end

    test "the result fills the 18px ball of the water in its colour (no dot)" do
      ok =
        html(fn ->
          assigns = %{}
          ~H|<.status_toast state="ok" title="Done" />|
        end)

      assert ok =~ "size-[18px]"
      assert ok =~ "border-pos bg-pos"
      refute ok =~ "mx-1 size-2"

      err =
        html(fn ->
          assigns = %{}
          ~H|<.status_toast state="err" title="Failed" />|
        end)

      assert err =~ "border-neg bg-neg"

      warn =
        html(fn ->
          assigns = %{}
          ~H|<.status_toast state="warn" title="Slow" />|
        end)

      assert warn =~ "border-warn bg-warn"
      assert Toast.hook_classes()["ball_warn"] =~ "border-warn bg-warn"

      assert Toast.hook_classes()["dot_warn"] =~ "var(--lu-warn-soft)",
             "the board look keeps its dot"
    end

    test "the action is the mono xs button, the ghost one is muted text" do
      out =
        html(fn ->
          assigns = %{}

          ~H"""
          <.status_toast state="ok" title="Done">
            <:action>Open</:action>
            <:action ghost>Hide</:action>
          </.status_toast>
          """
        end)

      assert out =~ "bg-inverse text-on-inverse"
      assert out =~ "h-7"
      assert out =~ "rounded-sm"
      assert out =~ "px-2.5"

      assert out =~
               "bg-transparent px-2.5 text-[13px] leading-none font-medium whitespace-nowrap text-muted shadow-none hover:bg-hover hover:text-ink"
    end

    test "the hook draws the same: water, queue and action classes travel to it" do
      cls = Toast.hook_classes()
      assert cls["st_auto"] =~ "lu-st-fill_6s"
      assert cls["st_set"] =~ "[transition:--lu-stp_500ms]"
      assert cls["st_liquid"] =~ "[clip-path:circle(5.5px_at_50%_50%)]"
      assert cls["st_queue"] =~ "size-[18px]"
      refute Map.has_key?(cls, "st_spin")
      refute Map.has_key?(cls, "bar")
      refute Map.has_key?(cls, "bar_fill")
      assert cls["act"] =~ "bg-inverse text-on-inverse"
      assert cls["more"] =~ "text-muted"
      assert cls["more"] =~ "hover:bg-hover hover:text-ink"
      assert cls["st_pct"] =~ "text-muted"
    end

    test "the surface is the same in the three kinds, in tokens only (no loose colour)" do
      status =
        html(fn ->
          assigns = %{}
          ~H|<.status_toast state="ok" title="Done" />|
        end)

      card =
        html(fn ->
          assigns = %{}
          ~H|<.toast_card title="Done" />|
        end)

      cls = Toast.hook_classes()

      for {name, c} <- [
            status: status,
            card: card,
            hook_status: cls["stoast"],
            hook_card: cls["card"] <> " " <> cls["light"]
          ] do
        for token <- [
              "bg-panel",
              "border-line-strong",
              "rounded-[12px]",
              "shadow-popover",
              "w-(--lu-toast-w)"
            ] do
          assert c =~ token, "#{name}: #{token}"
        end

        refute c =~ ~r/bg-tip|#[0-9a-fA-F]{3,8}|rgba?\(|max-w-\[440px\]|(?<![-\w])w-full/,
               to_string(name)
      end

      assert card =~ "min-h-14"
      assert status =~ "h-14"
    end

    test "the close button is 24px, round, the x is 14px in muted; the timer adds the draining water" do
      cls = Toast.hook_classes()
      plain = cls["close"]

      for c <- ~w(size-6 rounded-full text-muted) do
        assert plain =~ c, c
      end

      refute plain =~ "lu-drain"
      refute plain =~ "isolate"
      assert cls["icon_sm"] == "size-3.5"

      timer = cls["close_timer"]
      assert timer =~ plain
      assert timer =~ "isolate"
      assert timer =~ "after:absolute after:inset-px after:-z-1 after:rounded-full"

      assert timer =~
               "after:shadow-[inset_0_0_0_1.5px_color-mix(in_oklab,var(--lu-accent-500)_45%,transparent)]"

      assert timer =~ "before:absolute before:inset-px before:-z-1 before:rounded-full"
      assert timer =~ "before:[clip-path:circle(calc(50%_-_3.5px)_at_50%_50%)]"
      assert timer =~ "radial-gradient(11px_3px_at_50%_calc(100%_-_var(--lu-lvl))"

      assert timer =~
               "color-mix(in_oklab,var(--lu-accent-500)_34%,var(--lu-bg-panel))_60%,transparent_62%"

      assert timer =~
               "color-mix(in_oklab,var(--lu-accent-500)_22%,var(--lu-bg-panel))_var(--lu-lvl),transparent_var(--lu-lvl)"

      assert timer =~ "/22px_100%_repeat-x"
      assert timer =~ "lu-drain_var(--lu-dur)_linear_forwards"
      assert timer =~ "lu-wave_1.6s_linear_infinite"
      assert cls["close_icon"] =~ "relative z-1"
    end

    test "the timer keyframes are in the theme; there is no bar" do
      css = File.read!("assets/css/ledger_ui.css")

      assert css =~
               ~s(@property --lu-lvl { syntax: "<percentage>"; inherits: false; initial-value: 100%; })

      assert css =~ "@keyframes lu-drain { from { --lu-lvl: 100%; } to { --lu-lvl: 0%; } }"
      assert css =~ "@keyframes lu-wave { to { background-position: 22px 0, 0 0; } }"
      assert css =~ "@keyframes lu-st-fill { 0% { --lu-stp: -8%; }"
      assert css =~ "@keyframes lu-st-wave { to { rotate: 360deg; } }"

      assert css =~
               ~s(@property --lu-stp { syntax: "<percentage>"; inherits: true; initial-value: 0%; })

      src = File.read!("lib/ledger_ui/components/toast.ex")
      refute src =~ "toast-bar"
      refute src =~ "bar_fill"
    end
  end

  describe "toast_card dark/invert" do
    test "tone dark is the same Panelo surface, not a dark one" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.toast_card tone="dark" title="T" description="D" />|
        end)

      assert out =~ "border-line-strong bg-panel text-ink"
      assert out =~ "text-[13px] leading-[18px] text-ink/85"
      refute out =~ "text-white"
      refute out =~ "bg-tip"
      refute out =~ "rgba(255,255,255"

      failed =
        html(fn ->
          assigns = %{}
          ~H|<.toast_card tone="dark" title="T" progress={20} progress_state="fail" />|
        end)

      refute failed =~ "text-white"
    end

    test "the classes the hook draws for an inverted toast are the light ones" do
      cls = Toast.hook_classes()
      assert cls["dark"] == cls["light"]
      assert cls["tile_dark"] == cls["tile_light"]
      assert cls["desc_dark"] =~ "text-ink/85"
    end
  end
end
