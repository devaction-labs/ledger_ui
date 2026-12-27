defmodule LedgerUI.Components.CanvasGapsTest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest

  import LedgerUI.Components.Chip
  import LedgerUI.Components.CommandPalette
  import LedgerUI.Components.DescriptionList
  import LedgerUI.Components.Drawer
  import LedgerUI.Components.ErrorPage
  import LedgerUI.Components.HeroCard
  import LedgerUI.Components.Icon
  import LedgerUI.Components.Input
  import LedgerUI.Components.Navbar
  import LedgerUI.Components.OtpInput
  import LedgerUI.Components.PasswordInput
  import LedgerUI.Components.Segmented
  import LedgerUI.Components.Select
  import LedgerUI.Components.Shell
  import LedgerUI.Components.Sidebar
  import LedgerUI.Components.Textarea
  import LedgerUI.Components.ThemeSwitch
  import LedgerUI.Components.Timeline

  defp same(a, b), do: assert(a == b)

  defp r(rendered),
    do:
      rendered
      |> rendered_to_string()
      |> String.replace("&amp;", "&")
      |> String.replace("&gt;", ">")

  describe "hero_card" do
    test "size sm is the compact card" do
      assigns = %{}
      html = r(~H|<.hero_card title="T" description="D" size="sm" />|)
      assert html =~ "rounded-[20px]"
      assert html =~ "px-8 py-7"
      assert html =~ "text-2xl"
      assert html =~ "max-w-[60%]"
      refute html =~ "min-h-[230px]"
      refute html =~ "max-w-[22ch]"
      refute html =~ "max-w-[46ch]"
    end

    test "layout split, icon_tone accent and the dots slot" do
      assigns = %{}

      html =
        r(~H"""
        <.hero_card title="T" description="D" eyebrow="E" layout="split" icon_tone="accent">
          <:icon><.icon name="sun" /></:icon>
          <:dots><i>1</i></:dots>
        </.hero_card>
        """)

      assert html =~ "w-[46%]"
      refute html =~ "w-[56%]"
      assert html =~ "flex-[0_1_62%]"
      assert html =~ "max-w-[50ch]"
      assert html =~ "max-w-[26ch]"
      assert html =~ "[&_svg]:text-accent-500"
      assert html =~ ~s(data-part="hero-dots")
      assert html =~ "mt-2"
    end

    test "defaults keep the current html" do
      assigns = %{}
      base = r(~H|<.hero_card title="T" description="D" eyebrow="E" />|)

      explicit =
        r(
          ~H|<.hero_card title="T" description="D" eyebrow="E" size="md" layout="default" icon_tone="ink" />|
        )

      same(base, explicit)
      assert base =~ "rounded-xl"
      assert base =~ "min-h-[230px]"
      assert base =~ "w-[56%]"
      assert base =~ "flex-[0_1_60%]"
      refute base =~ "hero-dots"
    end
  end

  describe "chip" do
    test "density roomy" do
      assigns = %{}
      html = r(~H|<.chip label="A" count={3} density="roomy" />|)
      assert html =~ "px-3"
      refute html =~ "px-[11px]"
      assert html =~ "text-[13px] tabular-nums opacity-70"
      refute html =~ "text-muted tabular-nums"
    end

    test "default density is unchanged" do
      assigns = %{}
      base = r(~H|<.chip label="A" count={3} />|)
      same(base, r(~H|<.chip label="A" count={3} density="default" />|))
      assert base =~ "px-[11px]"
      assert base =~ "text-xs text-muted tabular-nums"
    end
  end

  describe "select" do
    test "size compact is 38px, native and custom" do
      assigns = %{}

      custom =
        r(~H|<.select id="s" name="s" options={["a", "b"]} size="compact" />|)

      native =
        r(~H|<.select id="n" name="n" options={["a", "b"]} size="compact" native />|)

      assert custom =~ "h-[38px]"
      assert native =~ "h-[38px]"
      refute custom =~ "h-10"
    end

    test "default size is 36px" do
      assigns = %{}
      html = r(~H|<.select id="s" name="s" options={["a", "b"]} />|)
      assert html =~ "h-9"
      refute html =~ "h-[38px]"
    end
  end

  describe "textarea" do
    test "size compact has a 60px minimum height" do
      assigns = %{}
      html = r(~H|<.textarea id="t" name="t" size="compact" />|)
      assert html =~ "min-h-[60px]"
      refute html =~ "min-h-[84px]"
    end

    test "default stays 84px" do
      assigns = %{}
      html = r(~H|<.textarea id="t" name="t" />|)
      assert html =~ "min-h-[84px]"
    end
  end

  describe "description_list" do
    test "density relaxed" do
      assigns = %{}

      html =
        r(~H"""
        <.description_list density="relaxed">
          <:item label="A">1</:item>
        </.description_list>
        """)

      assert html =~ "gap-y-4"
      assert html =~ "gap-1"
      assert html =~ "text-[12.5px]"
      assert html =~ "font-normal"
      refute html =~ "font-medium"
      refute html =~ "gap-[3px]"
    end

    test "default density is unchanged" do
      assigns = %{}

      base =
        r(~H"""
        <.description_list>
          <:item label="A">1</:item>
        </.description_list>
        """)

      assert base =~ "gap-y-[14px]"
      assert base =~ "gap-[3px]"
      assert base =~ "font-medium"
    end
  end

  describe "timeline" do
    test "ring marker is a 9px dot ringed with the panel color" do
      assigns = %{}

      html =
        r(~H"""
        <.timeline marker="ring"><.timeline_item title="a" /></.timeline>
        """)

      assert html =~ "[--mk:9px]"
      assert html =~ ~s(data-lu-marker="ring")
      assert html =~ "shadow-[0_0_0_3px_var(--lu-bg-panel)]"
    end

    test "item layout inline puts the mono 12px time beside the title" do
      assigns = %{}

      html =
        r(~H"""
        <.timeline_item title="Aprovado" time="14:02" description="Texto" layout="inline" />
        """)

      assert html =~ "font-mono text-xs"
      assert html =~ "text-[13px] text-muted"
      assert html =~ "items-baseline"
      refute html =~ "text-[11.5px]"
    end

    test "default item layout is unchanged" do
      assigns = %{}

      base =
        r(~H|<.timeline_item title="a" time="14:02" description="d" />|)

      same(
        base,
        r(~H|<.timeline_item title="a" time="14:02" description="d" layout="stacked" />|)
      )

      assert base =~ "text-[11.5px]"
    end
  end

  describe "navbar_crumbs" do
    test "flush padding and compact radius" do
      assigns = %{}

      html =
        r(~H"""
        <.navbar_crumbs
          items={[%{label: "A", navigate: "/a"}, %{label: "B"}]}
          link_padding="flush"
          radius="compact"
        />
        """)

      assert html =~ "rounded-[7px] px-0 py-[3px]"
      assert html =~ "rounded-[7px] bg-sunken px-2"
    end

    test "defaults are unchanged" do
      assigns = %{}

      html =
        r(~H|<.navbar_crumbs items={[%{label: "A", navigate: "/a"}, %{label: "B"}]} />|)

      assert html =~ "rounded-md px-2 py-[3px] hover:bg-hover"
    end
  end

  describe "navbar" do
    test "search tall is 38px with a muted icon" do
      assigns = %{}

      html =
        r(~H|<.navbar_search size="tall" icon_tone="muted" placeholder="x" />|)

      assert html =~ "h-[38px]"
      assert html =~ "[&>svg]:text-muted"
      refute html =~ "[&>svg]:text-ink"
    end

    test "search default keeps the ink icon" do
      assigns = %{}
      html = r(~H|<.navbar_search placeholder="x" />|)
      assert html =~ "[&>svg]:text-ink"
      assert html =~ "h-9"
    end

    test "radius lg on the icon, the bell and the theme toggle" do
      assigns = %{}
      icon = r(~H|<.navbar_icon name="help" label="x" radius="lg" />|)
      bell = r(~H|<.navbar_bell dot radius="lg" />|)
      counted = r(~H|<.navbar_bell count={3} radius="lg" />|)
      toggle = r(~H|<.theme_toggle radius="lg" />|)

      for html <- [icon, bell, counted, toggle] do
        assert html =~ "rounded-[12px]"
        refute html =~ "rounded-lg"
      end
    end

    test "theme toggle icon moon shows no sun" do
      assigns = %{}
      auto = r(~H|<.theme_toggle />|)
      moon = r(~H|<.theme_toggle icon="moon" />|)
      assert auto =~ "theme-toggle-sun"
      assert auto =~ "contents dark:hidden"
      refute moon =~ "theme-toggle-sun"
      refute moon =~ "dark:hidden"
    end

    test "user menu width, menu head gap and menu item height" do
      assigns = %{}

      wide =
        r(~H"""
        <.navbar_user id="u" user={%{name: "Ana"}} menu_width="lg">
          <:menu>x</:menu>
        </.navbar_user>
        """)

      narrow =
        r(~H"""
        <.navbar_user id="u" user={%{name: "Ana"}}>
          <:menu>x</:menu>
        </.navbar_user>
        """)

      assert wide =~ "w-[280px]"
      assert narrow =~ "w-[260px]"

      head = r(~H|<.navbar_menu_head user={%{name: "Ana"}} gap="lg" />|)
      head_default = r(~H|<.navbar_menu_head user={%{name: "Ana"}} />|)
      assert head =~ "gap-3"
      assert head_default =~ "gap-2.5"

      tall = r(~H|<.navbar_menu_item size="lg">x</.navbar_menu_item>|)
      normal = r(~H|<.navbar_menu_item>x</.navbar_menu_item>|)
      assert tall =~ "h-9"
      assert normal =~ "h-8"
    end
  end

  describe "input" do
    test "icon_tone muted is 16px muted" do
      assigns = %{}
      html = r(~H|<.input name="q" icon="search" icon_tone="muted" />|)
      assert html =~ "text-muted"
      assert html =~ "size-4"

      refute html =~
               ~s(class="inline flex-none fill-none stroke-current stroke-[1.75] [stroke-linecap:round] [stroke-linejoin:round] align-middle size-[18px] text-ink")
    end

    test "icon default is unchanged" do
      assigns = %{}
      base = r(~H|<.input name="q" icon="search" />|)
      same(base, r(~H|<.input name="q" icon="search" icon_tone="ink" />|))
      assert base =~ "size-[18px]"
      assert base =~ "text-ink"
    end

    test "focus_ring accent" do
      assigns = %{}
      html = r(~H|<.input name="q" focus_ring="accent" />|)
      assert html =~ "focus-within:border-accent-500"
      assert html =~ "focus-within:shadow-[0_0_0_3px_var(--lu-focus)]"
      refute html =~ "focus-within:shadow-focus-field"
    end

    test "password_input icon can be changed or dropped" do
      assigns = %{}
      default = r(~H|<.password_input name="p" />|)
      none = r(~H|<.password_input name="p" icon={nil} />|)
      other = r(~H|<.password_input name="p" icon="key" icon_tone="muted" />|)
      assert default =~ ~s(data-icon="lock")
      refute none =~ ~s(data-icon="lock")
      refute other =~ ~s(data-icon="lock")
      assert other =~ "text-muted"
    end
  end

  describe "otp_input" do
    test "size fill shares the row" do
      assigns = %{}
      html = r(~H|<.otp_input name="c" size="fill" />|)
      assert html =~ "h-14"
      assert html =~ "flex-1"
      assert html =~ "rounded-[12px]"
      assert html =~ "font-display"
      assert html =~ "text-2xl"
      assert html =~ "w-full"
    end

    test "lg is still 54x62" do
      assigns = %{}
      html = r(~H|<.otp_input name="c" size="lg" />|)
      assert html =~ "h-[62px] w-[54px] rounded-[12px] text-[26px]"
    end
  end

  describe "error_page" do
    test "footer_leading relaxed on the split footer" do
      assigns = %{}

      relaxed =
        r(~H|<.error_page code="404" layout="split" footer_leading="relaxed" request_id="r" />|)

      tight = r(~H|<.error_page code="404" layout="split" request_id="r" />|)
      assert relaxed =~ "leading-5"
      refute tight =~ "leading-5"
    end
  end

  describe "command_palette spotlight" do
    test "is the 640px card with 60px rows and no footer" do
      assigns = %{}

      html =
        r(~H"""
        <.command_palette
          id="p"
          variant="spotlight"
          items={[
            %{group: "Ir para", label: "Painel", sub: "Início", icon: "home", keys: ["G"], navigate: "/"}
          ]}
        />
        """)

      assert html =~ "w-[640px]"
      assert html =~ "rounded-[20px]"
      assert html =~ "pt-[110px]"
      assert html =~ "px-4 py-3.5"
      assert html =~ "text-[17px]"
      assert html =~ ">esc</kbd>"
      assert html =~ "h-[60px]"
      assert html =~ "[&>svg]:size-[30px]"
      assert html =~ "[&>svg]:bg-sunken"
      assert html =~ "font-mono text-[11px]"
      refute html =~ "palette-footer"
      refute html =~ "w-[560px]"
    end

    test "canvas stays as it was" do
      assigns = %{}

      html =
        r(~H"""
        <.command_palette id="p" items={[%{label: "Painel", navigate: "/"}]} />
        """)

      assert html =~ "w-[560px]"
      assert html =~ "pt-[12vh]"
      assert html =~ ">Esc</kbd>"
      assert html =~ "palette-footer"
    end

    test "defer_items carries the spotlight row classes" do
      assigns = %{}

      html =
        r(~H"""
        <.command_palette
          id="p"
          variant="spotlight"
          defer_items
          items={[%{label: "Painel", navigate: "/"}]}
        />
        """)

      assert html =~ ~s(data-lu-c-item="grid h-[60px])
    end
  end

  describe "shell" do
    test "surface page and phone topbar" do
      assigns = %{}
      default = r(~H|<.shell id="s">x</.shell>|)
      page = r(~H|<.shell id="s" surface="page" phone="topbar">x</.shell>|)
      assert default =~ "bg-shell"
      refute default =~ "max-md:[&>[data-part=sidebar]]:hidden"
      assert page =~ "bg-page"
      refute page =~ "overflow-clip bg-shell"
      # dark: the page is one step above the frame, and `surface="page"` follows it
      assert default =~ "bg-page p-0 dark:bg-panel"
      assert page =~ "overflow-clip bg-page dark:bg-panel"
      assert page =~ "max-md:flex-col"
      assert page =~ "max-md:[&>[data-part=sidebar]]:hidden"
    end

    test "tab_bar active_style ink and size lg" do
      assigns = %{}

      lg =
        r(~H"""
        <.tab_bar variant="canvas" active_style="ink" size="lg" current="/a">
          <:tab navigate="/a" label="A">i</:tab>
        </.tab_bar>
        """)

      base =
        r(~H"""
        <.tab_bar variant="canvas" current="/a">
          <:tab navigate="/a" label="A">i</:tab>
        </.tab_bar>
        """)

      assert lg =~ "text-ink font-semibold"
      assert lg =~ "pb-5"
      assert lg =~ "py-2"
      assert base =~ "text-accent-content"
      assert base =~ "py-1.5"
    end

    test "sidebar and shell brand_radius lg" do
      assigns = %{}

      html =
        r(
          ~H|<.sidebar id="sb" brand={%{name: "X"}} nav={[%{label: "A", href: "/"}]} brand_radius="lg" />|
        )

      base =
        r(~H|<.sidebar id="sb" brand={%{name: "X"}} nav={[%{label: "A", href: "/"}]} />|)

      assert html =~ "[&_[data-part=brand]]:rounded-[14px]"
      refute base =~ "rounded-[14px]"
    end
  end

  describe "drawer" do
    test "radius lg is 18px" do
      assigns = %{}
      lg = r(~H|<.drawer id="d" radius="lg" title="T">x</.drawer>|)
      base = r(~H|<.drawer id="d" title="T">x</.drawer>|)
      page = r(~H|<.drawer id="d" layout="page" open radius="lg">x</.drawer>|)
      assert lg =~ "rounded-[18px]"
      refute lg =~ "rounded-lg border"
      assert page =~ "rounded-[18px]"
      assert base =~ "rounded-lg"
      refute base =~ "rounded-2xl"
    end
  end

  describe "segmented" do
    test "count_style plain" do
      assigns = %{opts: [%{label: "A", value: "a", count: 3}]}
      plain = r(~H|<.segmented id="s" options={@opts} count_style="plain" />|)
      base = r(~H|<.segmented id="s" options={@opts} />|)
      assert plain =~ "text-xs tracking-normal tabular-nums opacity-70"
      refute plain =~ "bg-line-strong"
      assert base =~ "rounded-full bg-line-strong"
    end
  end

  describe "theme_switch" do
    test "labels: full width with the text of each choice" do
      assigns = %{}

      html =
        r(
          ~H|<.theme_switch id="t" labels light_label="Claro" dark_label="Escuro" system_label="Sistema" />|
        )

      base = r(~H|<.theme_switch id="t" light_label="Claro" />|)
      assert html =~ "w-full"
      assert html =~ "<span>Claro</span>"
      assert html =~ "<span>Escuro</span>"
      assert html =~ "<span>Sistema</span>"
      refute base =~ "<span>Claro</span>"
      refute base =~ "w-full"
    end
  end
end
