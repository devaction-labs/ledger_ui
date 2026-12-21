defmodule LedgerUI.Components.BoardGapsTest do
  @moduledoc "The 0.23 attrs taken from the DevAction Hub boards: each new class, and the default HTML unchanged."
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.Alert
  import LedgerUI.Components.Chip
  import LedgerUI.Components.DatetimePicker
  import LedgerUI.Components.Drawer
  import LedgerUI.Components.EmptyState
  import LedgerUI.Components.Icon
  import LedgerUI.Components.Modal
  import LedgerUI.Components.Prose
  import LedgerUI.Components.Radio
  import LedgerUI.Components.Segmented
  import LedgerUI.Components.Select
  import LedgerUI.Components.Steps
  import LedgerUI.Components.Switch
  import LedgerUI.Components.Tabs
  import LedgerUI.Components.Toast

  describe "icon box" do
    test "box_radius, box_icon and the violet tone" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.icon name="check" boxed box_size="40" box_radius="md" box_icon="18" tone="violet" />|
        )

      assert html =~ "rounded-md bg-violet-soft text-violet"
      assert html =~ "[&amp;&gt;svg]:size-[18px]"
      refute html =~ "rounded-full"
      refute html =~ "[&amp;&gt;svg]:size-5"
      assert html =~ "width:40px;height:40px"
    end

    test "the default box is unchanged" do
      assigns = %{}
      html = rendered_to_string(~H|<.icon name="check" boxed />|)
      assert html =~ "border [&amp;&gt;svg]:size-5 size-9 rounded-full bg-transparent"
    end
  end

  describe "modal" do
    test "the default card is the white panel surface with the popover shadow" do
      assigns = %{}
      html = rendered_to_string(~H|<.modal id="m" title="T" icon="check">x</.modal>|)
      refute html =~ ~s(data-surface="nest")
      assert html =~ "bg-panel"
      assert html =~ "shadow-popover"
      assert html =~ "rounded-lg"
      refute html =~ "rounded-2xl"
      assert html =~ "size-9 rounded-full"
      assert html =~ "ml-auto grid size-8 flex-none cursor-pointer place-items-center rounded-md"
    end

    test "surface panel and tray, radius lg, tile icon and a larger close" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.modal
          id="m"
          title="T"
          icon="check"
          icon_tone="error"
          icon_style="tile"
          surface="panel"
          radius="lg"
          close_size="lg"
        >
          x
        </.modal>
        """)

      assert html =~ "bg-panel"
      refute html =~ "bg-nest"
      refute html =~ ~s(data-surface)
      assert html =~ "shadow-popover"
      assert html =~ "rounded-[18px]"
      assert html =~ "width:40px;height:40px"
      assert html =~ "rounded-md bg-neg-soft text-neg"
      assert html =~ "rounded-[9px]"

      tray = rendered_to_string(~H|<.modal id="m" title="T" surface="tray">x</.modal>|)
      assert tray =~ "bg-tray"
      refute tray =~ "bg-nest"
    end
  end

  describe "drawer" do
    test "title_tag, panel surface, tile icon and a larger close" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.drawer
          id="d"
          title="T"
          description="d"
          title_tag="h2"
          surface="panel"
          icon="check"
          icon_style="tile"
          close_size="lg"
          placement="right"
        >
          x
        </.drawer>
        """)

      assert html =~ ~r/<h2[^>]*data-part="drawer-title"/
      assert html =~ "bg-panel"
      refute html =~ "bg-nest"
      refute html =~ ~s(data-surface)
      assert html =~ "shadow-popover"
      assert html =~ "width:40px;height:40px"
      assert html =~ "rounded-[9px]"
    end

    test "the default drawer is the white panel surface" do
      assigns = %{}
      html = rendered_to_string(~H|<.drawer id="d" title="T" placement="right">x</.drawer>|)
      assert html =~ ~r/<h3[^>]*data-part="drawer-title"/
      refute html =~ ~s(data-surface="nest")
      assert html =~ "bg-panel"
      assert html =~ "shadow-popover"
      assert html =~ "rounded-md border-0 bg-transparent text-muted"
    end

    test "the page layout title_tag is left alone" do
      assigns = %{}
      html = rendered_to_string(~H|<.drawer id="d" layout="page" open title="T">x</.drawer>|)
      assert html =~ ~r/<h3[^>]*data-part="drawer-title"/
    end
  end

  describe "switch" do
    test "size slim is 36x20 round with a 2px inset" do
      assigns = %{}
      html = rendered_to_string(~H|<.switch size="slim" label="L" />|)
      assert html =~ "[--tw:36px] [--th:20px]"
      assert html =~ "[--r:999px]"
      assert html =~ "[--in:2px]"
    end

    test "knob panel (named and button forms); the default knob stays white" do
      assigns = %{}
      panel = rendered_to_string(~H|<.switch knob="panel" color="neutral" label="L" />|)
      assert panel =~ "after:bg-panel after:shadow-[0_1px_2px_rgba(0,0,0,.2)]"
      refute panel =~ "after:bg-white"

      named = rendered_to_string(~H|<.switch knob="panel" name="n" label="L" />|)
      assert named =~ "peer-checked:bg-(--c) after:bg-panel"

      default = rendered_to_string(~H|<.switch label="L" />|)
      assert default =~ "after:bg-white after:shadow-[0_1px_2px_rgba(0,0,0,.25)]"
      assert default =~ "[--tw:32px] [--th:18px]"
    end
  end

  describe "segmented" do
    test "radius tight, nowrap, sunken surface and roomy padding" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.segmented
          id="s"
          size="sm"
          radius="tight"
          nowrap
          surface="sunken"
          pad="roomy"
          value="a"
          options={~w(a b)}
        />
        """)

      assert html =~ "rounded-[7px]"
      assert html =~ "whitespace-nowrap"
      assert html =~ "bg-sunken p-[3px]"
      refute html =~ "bg-tray"
      assert html =~ "h-6 px-2.5 text-[12.5px]"
    end

    test "the default is unchanged" do
      assigns = %{}
      html = rendered_to_string(~H|<.segmented id="s" size="sm" value="a" options={~w(a b)} />|)
      assert html =~ "bg-tray p-[3px]"
      assert html =~ "rounded-sm"
      refute html =~ "whitespace-nowrap"
      refute html =~ "rounded-[7px]"
      assert html =~ "h-6 px-[9px] text-[12.5px]"
    end
  end

  describe "chip" do
    test "size xs is 22px and icon_size 15" do
      assigns = %{}
      html = rendered_to_string(~H|<.chip size="xs" icon="plus" icon_size="15">x</.chip>|)
      assert html =~ "h-[22px]"
      assert html =~ "[&amp;_svg]:size-[15px]"
      plain = rendered_to_string(~H|<.chip icon="plus">x</.chip>|)
      assert plain =~ "h-[30px]"
      refute plain =~ "size-[15px]"
    end
  end

  describe "select" do
    @opts [{"Alta", "high"}, {"Baixa", "low"}]

    test "a single select draws the chosen value with the :option slot" do
      assigns = %{opts: @opts}

      html =
        rendered_to_string(~H"""
        <.select id="s" name="s" options={@opts} value="high">
          <:option :let={o}><i data-dot />{o.label}</:option>
        </.select>
        """)

      assert html =~ "data-lu-rich"
      assert html =~ ~r/data-part="select-value"[^>]*>\s*<i data-dot><\/i>Alta/
    end

    test "without the slot the value is the label and there is no data-lu-rich" do
      assigns = %{opts: @opts}
      html = rendered_to_string(~H|<.select id="s" name="s" options={@opts} value="high" />|)
      refute html =~ "data-lu-rich"
      assert html =~ "min-w-0 flex-1 truncate text-sm text-ink data-ph:text-muted"
    end

    test "truncate={false} wraps the text and lets the box grow" do
      assigns = %{opts: @opts}

      html =
        rendered_to_string(
          ~H|<.select id="s" name="s" options={@opts} value="high" truncate={false} />|
        )

      [value_span] = Regex.run(~r/<span data-part="select-value"[^>]*>/, html)
      refute value_span =~ "truncate"
      assert html =~ "min-w-0 flex-1 text-sm leading-5 text-ink data-ph:text-muted"
      assert html =~ "h-auto! min-h-9"
    end
  end

  describe "datetime_picker" do
    test "the trigger slot receives the formatted text (the placeholder while empty)" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.datetime_picker id="d" name="d" placeholder="Pick one">
          <:trigger :let={text}>
            <button type="button"><span data-lu-text data-lu-empty="Pick one">{text}</span></button>
          </:trigger>
        </.datetime_picker>
        """)

      assert html =~ ~r/<span data-lu-text data-lu-empty="Pick one">Pick one<\/span>/
    end
  end

  describe "empty_state tile" do
    test "the quiet block of the boards" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.empty_state variant="tile" icon="plus" title="Add the first">
          Because it is empty.
          <:action><button type="button">Go</button></:action>
        </.empty_state>
        """)

      assert html =~ "flex flex-col items-center gap-3 px-6 py-12 text-center"

      assert html =~
               "size-14 place-items-center rounded-[18px] border border-line bg-panel text-ink-2 shadow-xs"

      assert html =~
               ~r/<h3[^>]*font-display text-\[19px\] font-semibold tracking-\[-\.02em\] text-ink/

      assert html =~ "max-w-[44ch] text-[14px] leading-[21px] text-muted"
      assert html =~ "mt-1 flex flex-wrap justify-center gap-2"
      refute html =~ "before:border-dashed"
      refute html =~ "mo-ring"
    end
  end

  describe "toast look board" do
    test "status_toast draws the icon, the dimmed second line and the action as a link" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.status_toast look="board" icon="sparkles" title="Draft ready" description="1,284 words">
          <:action href="/posts/7">Review</:action>
        </.status_toast>
        """)

      assert html =~
               "rounded-[12px] border border-line-strong bg-panel px-4 py-3 text-ink shadow-popover"

      assert html =~ "text-pos"
      assert html =~ "text-[14px] font-medium"
      assert html =~ "text-[13px] text-muted"

      assert html =~
               "ml-2 cursor-pointer border-0 bg-transparent p-0 text-[13px] font-semibold text-ink no-underline"

      assert html =~ ~s(href="/posts/7")
    end

    test "without an icon it is the dot; an error takes the red icon" do
      assigns = %{}
      dot = rendered_to_string(~H|<.status_toast look="board" title="Saved" state="ok" />|)
      assert dot =~ ~s(data-part="status-toast-dot")

      err =
        rendered_to_string(
          ~H|<.status_toast look="board" icon="x-circle" status="err" title="Failed" />|
        )

      assert err =~ "text-neg"
    end

    test "the look reaches the hook and its classes; the default pill is unchanged" do
      assert normalize(look: "board", icon: "sparkles")["look"] == "board"
      assert hook_classes()["board"] =~ "bg-panel"
      assert hook_classes()["board_act"] =~ "font-semibold"

      assigns = %{}
      html = rendered_to_string(~H|<.status_toast state="ok" title="Done" />|)
      assert html =~ "flex h-14 w-(--lu-toast-w) flex-none max-[432px]:max-w-full"
      refute html =~ "data-look"
    end
  end

  describe "prose" do
    test "styles the markdown elements with tokens and takes a size and a tag" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.prose size="lg" tag="article" class="x">
          <h2>T</h2><p>p</p>
        </.prose>
        """)

      assert html =~ ~r/<article[^>]*data-part="prose"/
      assert html =~ "[&amp;_h2]:text-[26px]"
      assert html =~ "[&amp;_blockquote]:border-accent-500"
      assert html =~ "[&amp;_pre]:bg-tray"
      assert html =~ "[&amp;_table]:w-full"
      assert html =~ "[&amp;_hr]:border-line"
      assert html =~ "[&amp;_a]:text-accent-content"
      assert html =~ "text-[18px] leading-[30px]"
      assert html =~ " x"

      base = rendered_to_string(~H|<.prose>x</.prose>|)
      assert base =~ "text-[14.5px] leading-[22px]"
      assert base =~ "<div"
    end
  end

  describe "stepper inline" do
    test "the wizard bar of the boards" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.stepper variant="inline" current={1}>
          <:step label="Cliente" />
          <:step label="Valores" />
          <:step label="Assinatura" />
        </.stepper>
        """)

      assert html =~ "<ol"
      assert html =~ "m-0 flex list-none items-center gap-3 p-0"
      assert html =~ "bg-inverse text-on-inverse"
      assert html =~ "border-inverse bg-panel text-ink shadow-[0_0_0_4px_var(--lu-focus)]"
      assert html =~ "border-line-strong bg-panel text-muted"
      assert html =~ "h-0.5 w-10 flex-none rounded-full bg-inverse"
      assert html =~ "h-0.5 w-10 flex-none rounded-full bg-line-strong"
      assert html =~ ~s(aria-current="step")
      assert html =~ "text-[13.5px] font-medium text-ink"
      assert html =~ ~s(data-icon="check")
    end
  end

  describe "alert tags" do
    test "title_tag and body_tag; the default is b and div" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.alert title="Heads up" title_tag="span" body_tag="span">Body</.alert>
        """)

      assert html =~
               ~r/<span[^>]*class="font-semibold midone:font-medium"[^>]*data-part="alert-title"/

      assert html =~ ~r/<span[^>]*data-part="alert-body"/

      default = rendered_to_string(~H|<.alert title="Heads up">Body</.alert>|)
      assert default =~ ~s(<b data-part="alert-title">Heads up</b>)
      assert default =~ ~r/<div[^>]*data-part="alert-body"/
    end
  end

  describe "radio card label weight" do
    test "medium drops the bold; bold is the default" do
      assigns = %{}

      medium =
        rendered_to_string(
          ~H|<.radio_group name="t" variant="card" label_weight="medium" options={~w(a b)} />|
        )

      assert medium =~ ~s(data-part="choice-label" class="text-sm font-medium")

      default = rendered_to_string(~H|<.radio_group name="t" variant="card" options={~w(a b)} />|)
      assert default =~ ~s(data-part="choice-label" class="text-sm")
      refute default =~ "font-medium\">"
    end
  end

  describe "tabs" do
    test "a link tab with active is the only selected one next to soon button tabs" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.tabs id="t">
          <:tab name="a" navigate="/a" active>A</:tab>
          <:tab name="b" navigate="/b">B</:tab>
          <:tab name="c" soon>C</:tab>
          <:tab name="d" soon>D</:tab>
        </.tabs>
        """)

      assert length(Regex.scan(~r/data-state="on"/, html)) == 1

      assert html =~
               ~r/<a[^>]*data-state="on"[^>]*aria-current="page"|<a[^>]*aria-current="page"[^>]*data-state="on"/

      assert html =~ ~s(aria-selected="false")
    end
  end
end
