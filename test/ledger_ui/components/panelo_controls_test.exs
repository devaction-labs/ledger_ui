defmodule LedgerUI.Components.PaneloControlsTest do
  # The controls refined for the Panelo direction (board "Direção Panelo", page 20).
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest
  import LedgerUI.Components.{Avatar, Badge, Checkbox, Input, Radio, Segmented, Switch, Tabs, Tag}
  import LedgerUI.Components.Textarea
  import LedgerUI.Components.Select

  alias LedgerUI.Tones

  describe "LedgerUI.Tones" do
    test "the eight tones have soft, outline, solid, face and dot classes" do
      assert Tones.names() == ~w(blue green yellow orange violet cyan red gray)

      for t <- Tones.names() do
        assert Tones.soft(t) == "border-transparent bg-tone-#{t}-bg text-tone-#{t}-fg"
        assert Tones.outline(t) == "border-line-strong bg-panel text-tone-#{t}-fg"
        assert Tones.solid(t) =~ "bg-tone-#{t}-solid"
        assert Tones.face(t) == "bg-tone-#{t}-bg text-tone-#{t}-fg"
        assert Tones.dot(t) == "bg-tone-#{t}-solid"
      end
    end

    test "legacy names map to the nearest tone" do
      assert Tones.legacy("pos") == "green"
      assert Tones.legacy("neg") == "red"
      assert Tones.legacy("warn") == "yellow"
      assert Tones.legacy("info") == "blue"
      assert Tones.legacy("neutral") == "gray"
      assert Tones.legacy("violet") == "violet"
      assert Tones.legacy("nope") == nil
    end

    test "auto is deterministic by name and gray without one" do
      assert Tones.auto("Ana Nogueira") == Tones.auto("Ana Nogueira")
      assert Tones.auto("Ana Nogueira") in Tones.names()
      assert Tones.auto(nil) == "gray"
    end
  end

  describe "badge" do
    test "tone: 24px, 8px corners, the tone's background and text" do
      assigns = %{}
      html = rendered_to_string(~H|<.badge tone="blue">Em revisão</.badge>|)
      assert html =~ "h-6 px-1.5 text-[12.5px] rounded-sm"
      assert html =~ "border-transparent bg-tone-blue-bg text-tone-blue-fg"
      refute html =~ "--c"
    end

    test "variants outline and solid, dot in the solid colour, pill only on request" do
      assigns = %{}
      outline = rendered_to_string(~H|<.badge tone="green" variant="outline">Novo</.badge>|)
      assert outline =~ "border-line-strong bg-panel text-tone-green-fg"

      solid = rendered_to_string(~H|<.badge tone="red" variant="solid">Beta</.badge>|)
      assert solid =~ "bg-tone-red-solid"

      dot = rendered_to_string(~H|<.badge tone="violet" dot>Renovação</.badge>|)
      assert dot =~ ~s(data-part="badge-dot")
      assert dot =~ "size-1.5"
      assert dot =~ "bg-tone-violet-solid"

      pill = rendered_to_string(~H|<.badge tone="gray" shape="pill">7 negócios</.badge>|)
      assert pill =~ "rounded-full"
    end

    test "color keeps working without a tone" do
      assigns = %{}
      html = rendered_to_string(~H|<.badge color="success">Pago</.badge>|)
      assert html =~ "bg-(--c-soft) text-(--c-ink)"
      refute html =~ "tone-"
    end
  end

  describe "tag" do
    test "default is the soft 24px tag with 8px corners" do
      assigns = %{}
      html = rendered_to_string(~H|<.tag as="span">Interno</.tag>|)
      assert html =~ "h-6"
      assert html =~ "text-[12.5px] font-normal"
      assert html =~ "rounded-sm"
      assert html =~ "bg-ink/[5.5%] text-ink/85"
    end

    test "tone with a dot, outline and solid" do
      assigns = %{}
      html = rendered_to_string(~H|<.tag as="span" tone="blue" dot>Pipeline</.tag>|)
      assert html =~ "border-transparent bg-tone-blue-bg text-tone-blue-fg"
      assert html =~ ~s(data-part="tag-dot")
      assert html =~ "bg-tone-blue-solid"

      outline =
        rendered_to_string(~H|<.tag as="span" tone="cyan" variant="outline">Indicação</.tag>|)

      assert outline =~ "border-line-strong bg-panel text-tone-cyan-fg"

      solid = rendered_to_string(~H|<.tag as="span" tone="gray" variant="solid">Beta</.tag>|)
      assert solid =~ "bg-tone-gray-solid"
      refute rendered_to_string(~H|<.tag as="span">x</.tag>|) =~ "tag-dot"
    end

    test "the canvas tag keeps its neutral and acc tones" do
      assigns = %{}
      html = rendered_to_string(~H|<.tag canvas tone="acc" label="Etapa" value="Proposta" />|)
      assert html =~ "text-accent-content"
    end
  end

  describe "avatar" do
    test "default is a rounded square, 28px, initials in 600 on a pastel tone picked by the name" do
      assigns = %{}
      html = rendered_to_string(~H|<.avatar name="Ana Nogueira" />|)
      assert html =~ "--s:28px"
      assert html =~ "rounded-[25%]"
      refute html =~ "rounded-full"
      assert html =~ "font-semibold"
      tone = Tones.auto("Ana Nogueira")
      assert html =~ "bg-tone-#{tone}-bg text-tone-#{tone}-fg"
      assert html =~ ~r/>\s*AN\s*</
    end

    test "tone chooses the face; sm 20, lg 32" do
      assigns = %{}
      html = rendered_to_string(~H|<.avatar name="Bruno Reis" tone="orange" size="sm" />|)
      assert html =~ "bg-tone-orange-bg text-tone-orange-fg"
      assert html =~ "--s:20px"
      assert rendered_to_string(~H|<.avatar name="Bruno Reis" size="lg" />|) =~ "--s:32px"
    end

    test "color still gives the filled look" do
      assigns = %{}
      html = rendered_to_string(~H|<.avatar name="Ana Nogueira" color="primary" />|)
      assert html =~ "bg-(--c) text-(--c-on)"
      refute html =~ "tone-"
    end

    test "group overlaps 5px, ring 2px and ends in a violet +N" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.avatar_group more={4}>
          <.avatar name="Ana Nogueira" />
          <.avatar name="Bruno Reis" tone="orange" />
        </.avatar_group>
        """)

      assert html =~ "-ml-[5px]"
      assert html =~ "shadow-[0_0_0_2px_var(--lu-bg-shell)]"
      assert html =~ "bg-tone-violet-bg text-tone-violet-fg"
      assert html =~ "+4"
    end

    test "people and max draw the first ones and the +N of the rest" do
      assigns = %{
        people: [
          %{name: "Ana Nogueira", tone: "blue"},
          %{name: "Bruno Reis", tone: "orange"},
          %{name: "Carla Alves", tone: "green"},
          %{name: "Felipe Prado", tone: "violet"},
          %{name: "Kátia Weber", tone: "cyan"}
        ]
      }

      html = rendered_to_string(~H|<.avatar_group people={@people} max={3} />|)
      assert html =~ ~r/>\s*AN\s*</
      assert html =~ ~r/>\s*CA\s*</
      refute html =~ ~r/>\s*FP\s*</
      assert html =~ "+2"
    end
  end

  describe "input and textarea" do
    test "md is 36px with 10px corners, focus is the border and a 3px halo, error a 3px neg-soft halo" do
      assigns = %{}
      html = rendered_to_string(~H|<.input name="q" placeholder="Buscar notas…" />|)
      assert html =~ "h-9 rounded-md"
      assert html =~ "border-line-strong"
      assert html =~ "focus-within:border-focus-ring"
      assert html =~ "focus-within:shadow-[0_0_0_3px_var(--lu-focus)]"

      err = rendered_to_string(~H|<.input name="tel" state="error" />|)
      assert err =~ "has-aria-invalid:focus-within:shadow-[0_0_0_3px_var(--lu-neg-soft)]"
      refute err =~ "0_0_0_4px"
    end

    test "size lg is 40px with 12px corners, sm 32px with 8px" do
      assigns = %{}
      lg = rendered_to_string(~H|<.input name="q" size="lg" />|)
      assert lg =~ "h-10 rounded-[12px]"
      sm = rendered_to_string(~H|<.input name="q" size="sm" />|)
      assert sm =~ "h-8 rounded-[8px]"
    end

    test "textarea: 10px corners, 12px on lg, the same halos" do
      assigns = %{}
      html = rendered_to_string(~H|<.textarea name="n" />|)
      assert html =~ "rounded-md"
      assert html =~ "focus-within:shadow-[0_0_0_3px_var(--lu-focus)]"
      assert html =~ "has-aria-invalid:focus-within:shadow-[0_0_0_3px_var(--lu-neg-soft)]"
      assert rendered_to_string(~H|<.textarea name="n" size="lg" />|) =~ "rounded-[12px]"
    end
  end

  describe "select" do
    test "sm trigger is 32px with 8px corners; the panel has 12px corners" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.select id="f" name="f" size="sm" native options={["Este mês", "Esta semana"]} />|
        )

      assert html =~ "h-8 rounded-[8px]"

      listbox =
        rendered_to_string(~H|<.select id="g" name="g" options={["Este mês", "Esta semana"]} />|)

      assert listbox =~ "rounded-[12px] border border-line"
    end
  end

  describe "checkbox, radio and switch" do
    test "checkbox: 16px, 4px corners, accent when on" do
      assigns = %{}
      html = rendered_to_string(~H|<.checkbox name="a" label="Introdução" checked />|)
      assert html =~ "size-4"
      assert html =~ "rounded-[4px]"
      assert html =~ "checked:bg-(--c)"
      assert html =~ "[--c:var(--color-accent)]"
    end

    test "radio: a ring with an 8px dot, in the accent" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.radio_group name="p" value="mensal" options={[{"Mensal", "mensal"}, {"Semanal", "semanal"}]} />|
        )

      assert html =~ "radial-gradient(circle_closest-side,var(--c)_0_61%"
      assert html =~ "rounded-full"
    end

    test "switch is 32x18 with a 14px knob 2px from the edge" do
      assigns = %{}
      html = rendered_to_string(~H|<.switch name="avisos" label="Avisos" checked />|)
      assert html =~ "[--tw:32px] [--th:18px]"
      assert html =~ "[--r:9px]"
      assert html =~ "[--in:2px]"
    end
  end

  describe "segmented" do
    test "track bg-tray with 3px, 28px items with 8px corners, the chosen one is the panel with shadow-xs" do
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<.segmented id="p" value="mes" options={[{"Esta semana", "sem"}, {"Este mês", "mes"}]} />|
        )

      assert html =~ "bg-tray p-[3px]"
      assert html =~ "rounded-md"
      assert html =~ "h-7"
      assert html =~ "rounded-sm"
      assert html =~ "aria-pressed:bg-panel aria-pressed:text-ink aria-pressed:shadow-xs"
      # dark: `bg-panel` is darker than the track
      assert html =~ "dark:aria-pressed:bg-ink/8 dark:aria-selected:bg-ink/8"
      refute html =~ "rounded-full"
    end
  end

  describe "tabs" do
    test "underline is the 40px line tab with a 2px ink mark, 15px icons and 18px gaps" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.tabs id="t" variant="underline" selected="vendas">
          <:tab name="vendas">Vendas</:tab>
          <:tab name="atividade">Atividade</:tab>
        </.tabs>
        """)

      assert html =~ "gap-[18px]"
      assert html =~ "h-10"
      assert html =~ "data-[state=on]:after:bg-ink"
      assert html =~ "data-[state=on]:after:h-0.5"
      assert html =~ "[&amp;_svg]:size-[15px]"
      refute html =~ "tabs-trailing"
    end

    test "the trailing slot sits at the end of the row, outside the tabs" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.tabs id="t" variant="underline" selected="vendas">
          <:tab name="vendas">Vendas</:tab>
          <:trailing>17 ago – 15 set</:trailing>
        </.tabs>
        """)

      assert html =~ ~s(data-part="tabs-trailing")
      assert html =~ "ml-auto"
      assert html =~ "17 ago – 15 set"
    end
  end
end
