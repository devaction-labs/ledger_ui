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
    test "the container is the Panelo surface: bg-panel, line-strong border, radius 12, 380 wide" do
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
            "max-[400px]:max-w-full",
            "flex-none",
            "py-2 pr-2 pl-3",
            "gap-2.5",
            "text-[13.5px]",
            "shadow-popover",
            "min-h-11"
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

    test "the ring is 16px, accent-500 over line-strong; fill animates --lu-p, a level is static" do
      auto =
        html(fn ->
          assigns = %{}
          ~H|<.status_toast state="run" title="Working" />|
        end)

      assert auto =~ "size-4"
      assert auto =~ "conic-gradient(var(--lu-accent-500)_var(--lu-p),var(--lu-line-strong)_0)"
      assert auto =~ "[-webkit-mask:radial-gradient("
      assert auto =~ "animate-[lu-ringfill_"
      refute auto =~ "liquid"

      level =
        html(fn ->
          assigns = %{}
          ~H|<.status_toast state="run" percent={40} title="Working" />|
        end)

      assert level =~ ~s(style="--lu-p:40%")
      assert level =~ "transition-[--lu-p] duration-500 motion-reduce:transition-none"
      refute level =~ "lu-ringfill"
    end

    test "variant spin turns the ring (the level is the arc)" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.status_toast state="run" variant="spin" title="Working" />|
        end)

      assert out =~ "animate-[lu-spin_.9s_linear_infinite] motion-reduce:animate-none"
      refute out =~ "lu-ringfill"

      arc =
        html(fn ->
          assigns = %{}
          ~H|<.status_toast state="run" variant="spin" percent={60} title="Working" />|
        end)

      assert arc =~ ~s(style="--lu-p:60%")
    end

    test "the queue is a dashed 1.5px subtle ring with no fill" do
      out =
        html(fn ->
          assigns = %{}
          ~H|<.status_toast state="queue" title="Waiting" />|
        end)

      assert out =~ "border-[1.5px] border-dashed border-subtle"
      refute out =~ "conic-gradient"
    end

    test "the dots are 8px with a 4px soft halo" do
      ok =
        html(fn ->
          assigns = %{}
          ~H|<.status_toast state="ok" title="Done" />|
        end)

      assert ok =~ "mx-1 size-2"
      assert ok =~ "bg-pos shadow-[0_0_0_4px_var(--lu-pos-soft)]"

      err =
        html(fn ->
          assigns = %{}
          ~H|<.status_toast state="err" title="Failed" />|
        end)

      assert err =~ "bg-neg shadow-[0_0_0_4px_var(--lu-neg-soft)]"
      assert Toast.hook_classes()["dot_warn"] =~ "var(--lu-warn-soft)"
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

    test "the hook draws the same: ring, spin and action classes travel to it" do
      cls = Toast.hook_classes()
      assert cls["st_auto"] =~ "lu-ringfill"
      assert cls["st_set"] =~ "transition-[--lu-p]"
      assert cls["st_spin"] =~ "lu-spin"
      assert cls["act"] =~ "bg-inverse text-on-inverse"
      assert cls["more"] =~ "text-muted"
      assert cls["more"] =~ "hover:bg-hover hover:text-ink"
      assert cls["st_pct"] =~ "text-muted"
      refute Map.has_key?(cls, "st_liquid")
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
