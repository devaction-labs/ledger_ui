defmodule LedgerUI.VehicleArt do
  @moduledoc false
  # The drawings of `<.vehicle>`: `{width, height, shapes}` by view and type. Side views face left and share
  # one scale (40 units to the metre), top views face up (north). The colours come from variables
  # set by the component: `--vc` body, `--vb` cargo box, `--vk` tyres and trim, `--vg` glass, `--vm` metal.

  @art %{
    "side" => %{
      "semi" =>
        {690, 174,
         ~S"""
         <path d="M112 128H262V140H112Z" fill="var(--vk)"/>
         <path d="M184 34H190V124H184Z" fill="var(--vk)" fill-opacity=".85"/>
         <path d="M190 126H676V133H190Z" fill="var(--vm)"/>
         <path d="M190 130H676V133H190Z" fill="black" fill-opacity=".25"/>
         <path d="M312 133H320V158H312ZM326 133H334V158H326ZM306 157H340V161H306Z" fill="var(--vk)" fill-opacity=".7"/>
         <path d="M356 133H532L522 154Q520 157 516 157H370Q366 157 364 154Z" fill="var(--vb)"/>
         <path d="M356 133H532L530 138H358Z" fill="black" fill-opacity=".12"/>
         <path d="M664 133H672V152H650V147H664Z" fill="var(--vk)" fill-opacity=".8"/>
         <path d="M194 12H674Q678 12 678 16V126H190V16Q190 12 194 12Z" fill="var(--vb)"/>
         <path d="M190 16Q190 12 194 12H674Q678 12 678 16V18H190ZM190 120H678V126H190Z" fill="black" fill-opacity=".14"/>
         <path d="M190 18H194V120H190ZM674 18H678V120H674Z" fill="black" fill-opacity=".1"/>
         <path d="M214 18V120M234 18V120M254 18V120M274 18V120M294 18V120M314 18V120M334 18V120M354 18V120M374 18V120M394 18V120M414 18V120M434 18V120M454 18V120M474 18V120M494 18V120M514 18V120M534 18V120M554 18V120M574 18V120M594 18V120M614 18V120M634 18V120M654 18V120" stroke="black" stroke-opacity=".06" stroke-width="1.5"/>
         <path d="M12 154V122Q12 106 27 102L82 91L99 62Q102 56 110 55C113 36 130 18 160 14Q178 12 178 20V142H94A32 32 0 0 0 31 146V154Z" fill="var(--vc)"/>
         <path d="M110 55C113 36 130 18 160 14Q178 12 178 20V55Z" fill="white" fill-opacity=".16"/>
         <path d="M12 128V122Q12 106 27 102L82 91L78 98L30 108Q20 111 19 128Z" fill="white" fill-opacity=".28"/>
         <path d="M94 130H178V142H94A32 32 0 0 0 89 131Z" fill="black" fill-opacity=".16"/>
         <path d="M89 92L103 66Q105 62 110 62H113V92Z" fill="var(--vg)"/>
         <path d="M118 62H138Q141 62 141 65V92H118Z" fill="var(--vg)"/>
         <path d="M118 62H126L120 92H118ZM103 66Q105 62 110 62H111L97 92H89Z" fill="white" fill-opacity=".16"/>
         <path d="M115.5 58V130M143 58V130" stroke="black" stroke-opacity=".22" stroke-width="1.2"/>
         <path d="M130 101H139V104H130Z" fill="black" fill-opacity=".5"/>
         <path d="M149 66H172V84H149Z" fill="black" fill-opacity=".1"/>
         <rect x="104" y="72" width="7" height="19" rx="3" fill="var(--vk)"/>
         <path d="M12 112L22 110Q26 110 25 115L23 122H12Z" fill="white" fill-opacity=".85"/>
         <path d="M12 119H24L23 122H12Z" fill="var(--lu-warn-2)" fill-opacity=".9"/>
         <path d="M8 142H31V158H14Q8 158 8 152Z" fill="var(--vm)"/>
         <path d="M8 150H31V158H14Q8 158 8 152Z" fill="black" fill-opacity=".2"/>
         <rect x="98" y="131" width="50" height="22" rx="8" fill="var(--vm)"/>
         <path d="M98 139Q98 131 106 131H140Q148 131 148 139Z" fill="white" fill-opacity=".45"/>
         <path d="M110 131V153M136 131V153" stroke="black" stroke-opacity=".3" stroke-width="2"/>
         <rect x="673" y="112" width="4" height="8" fill="var(--lu-neg)"/>
         <circle cx="62" cy="147" r="21" fill="var(--vk)"/>
         <circle cx="62" cy="147" r="13" fill="var(--vm)"/>
         <circle cx="62" cy="147" r="9.2" fill="none" stroke="var(--vk)" stroke-opacity=".45" stroke-width="3.6" stroke-dasharray="3.36 6.3"/>
         <circle cx="62" cy="147" r="3.6" fill="var(--vk)" fill-opacity=".55"/>
         <circle cx="184" cy="147" r="21" fill="var(--vk)"/>
         <circle cx="184" cy="147" r="13" fill="var(--vm)"/>
         <circle cx="184" cy="147" r="9.2" fill="none" stroke="var(--vk)" stroke-opacity=".45" stroke-width="3.6" stroke-dasharray="3.36 6.3"/>
         <circle cx="184" cy="147" r="3.6" fill="var(--vk)" fill-opacity=".55"/>
         <circle cx="230" cy="147" r="21" fill="var(--vk)"/>
         <circle cx="230" cy="147" r="13" fill="var(--vm)"/>
         <circle cx="230" cy="147" r="9.2" fill="none" stroke="var(--vk)" stroke-opacity=".45" stroke-width="3.6" stroke-dasharray="3.36 6.3"/>
         <circle cx="230" cy="147" r="3.6" fill="var(--vk)" fill-opacity=".55"/>
         <circle cx="578" cy="147" r="21" fill="var(--vk)"/>
         <circle cx="578" cy="147" r="13" fill="var(--vm)"/>
         <circle cx="578" cy="147" r="9.2" fill="none" stroke="var(--vk)" stroke-opacity=".45" stroke-width="3.6" stroke-dasharray="3.36 6.3"/>
         <circle cx="578" cy="147" r="3.6" fill="var(--vk)" fill-opacity=".55"/>
         <circle cx="624" cy="147" r="21" fill="var(--vk)"/>
         <circle cx="624" cy="147" r="13" fill="var(--vm)"/>
         <circle cx="624" cy="147" r="9.2" fill="none" stroke="var(--vk)" stroke-opacity=".45" stroke-width="3.6" stroke-dasharray="3.36 6.3"/>
         <circle cx="624" cy="147" r="3.6" fill="var(--vk)" fill-opacity=".55"/>
         """},
      "truck" =>
        {372, 152,
         ~S"""
         <path d="M70 116H358V126H70Z" fill="var(--vk)"/>
         <path d="M130 126H226V138Q226 141 222 141H134Q130 141 130 138Z" fill="var(--vb)"/>
         <path d="M130 126H226V130H130Z" fill="black" fill-opacity=".14"/>
         <path d="M104 8H358Q362 8 362 12V118H100V12Q100 8 104 8Z" fill="var(--vb)"/>
         <path d="M100 14V12Q100 8 104 8H358Q362 8 362 12V14ZM100 112H362V118H100Z" fill="black" fill-opacity=".14"/>
         <path d="M100 14H104V112H100ZM358 14H362V112H358Z" fill="black" fill-opacity=".1"/>
         <path d="M126 14V112M148 14V112M170 14V112M192 14V112M214 14V112M236 14V112M258 14V112M280 14V112M302 14V112M324 14V112M344 14V112" stroke="black" stroke-opacity=".06" stroke-width="1.5"/>
         <path d="M10 130V88Q10 82 12 77L24 43Q27 34 37 34H50Q62 14 84 12Q92 12 92 18V122H79A25 25 0 0 0 30 130Z" fill="var(--vc)"/>
         <path d="M50 34Q62 14 84 12Q92 12 92 18V34Z" fill="white" fill-opacity=".18"/>
         <path d="M18 78L29 46Q31 41 37 41H40V78Z" fill="var(--vg)"/>
         <path d="M45 41H70Q73 41 73 44V78H45Z" fill="var(--vg)"/>
         <path d="M45 41H55L47 78H45ZM29 46Q31 41 37 41L26 78H18Z" fill="white" fill-opacity=".16"/>
         <path d="M42.5 38V104M76 38V108" stroke="black" stroke-opacity=".22" stroke-width="1.2"/>
         <path d="M62 86H71V89H62Z" fill="black" fill-opacity=".5"/>
         <path d="M10 104H30V108H10Z" fill="black" fill-opacity=".2"/>
         <path d="M10 92H20Q23 92 22 96L21 102H10Z" fill="white" fill-opacity=".85"/>
         <path d="M10 99H22L21 102H10Z" fill="var(--lu-warn-2)" fill-opacity=".9"/>
         <rect x="33" y="52" width="6" height="18" rx="2.5" fill="var(--vk)"/>
         <path d="M6 118H30V134H12Q6 134 6 128Z" fill="var(--vk)" fill-opacity=".85"/>
         <rect x="357" y="104" width="4" height="8" fill="var(--lu-neg)"/>
         <circle cx="54" cy="128" r="18" fill="var(--vk)"/>
         <circle cx="54" cy="128" r="11.2" fill="var(--vm)"/>
         <circle cx="54" cy="128" r="7.9" fill="none" stroke="var(--vk)" stroke-opacity=".45" stroke-width="3.1" stroke-dasharray="2.88 5.4"/>
         <circle cx="54" cy="128" r="3.1" fill="var(--vk)" fill-opacity=".55"/>
         <circle cx="288" cy="128" r="18" fill="var(--vk)"/>
         <circle cx="288" cy="128" r="11.2" fill="var(--vm)"/>
         <circle cx="288" cy="128" r="7.9" fill="none" stroke="var(--vk)" stroke-opacity=".45" stroke-width="3.1" stroke-dasharray="2.88 5.4"/>
         <circle cx="288" cy="128" r="3.1" fill="var(--vk)" fill-opacity=".55"/>
         """},
      "van" =>
        {256, 118,
         ~S"""
         <path d="M10 96V76Q10 66 21 63L48 56L74 26Q81 17 93 16L228 13Q242 13 243 26L246 90Q246 98 240 98H12Q10 98 10 96Z" fill="var(--vc)"/>
         <path d="M74 26Q81 17 93 16L228 13Q242 13 243 26L243.3 30L72 29Z" fill="white" fill-opacity=".2"/>
         <path d="M10 86H246V90Q246 98 240 98H12Q10 98 10 96Z" fill="black" fill-opacity=".18"/>
         <path d="M56 56L79 30Q83 26 89 26H91V56Z" fill="var(--vg)"/>
         <path d="M96 26H118Q121 26 121 29V56H96Z" fill="var(--vg)"/>
         <path d="M96 26H106L99 56H96ZM79 30Q83 26 89 26L66 56H56Z" fill="white" fill-opacity=".16"/>
         <path d="M93.5 22V86M125 22V86M184 20V86" stroke="black" stroke-opacity=".2" stroke-width="1.2"/>
         <path d="M125 62H240" stroke="black" stroke-opacity=".12" stroke-width="1.5"/>
         <path d="M111 64H120V66.5H111ZM129 66H138V68.5H129Z" fill="black" fill-opacity=".5"/>
         <path d="M11 72Q14 66 23 64L31 62L27 71Q26 74 22 74H10.5Z" fill="white" fill-opacity=".85"/>
         <path d="M241 42H244.2L245 62H241Z" fill="var(--lu-neg)"/>
         <rect x="84" y="46" width="7" height="12" rx="3" fill="var(--vk)"/>
         <path d="M29 98A22 22 0 0 1 73 98ZM174 98A22 22 0 0 1 218 98Z" fill="black" fill-opacity=".6"/>
         <circle cx="51" cy="95" r="17" fill="var(--vk)"/>
         <circle cx="51" cy="95" r="10.5" fill="var(--vm)"/>
         <circle cx="51" cy="95" r="7.5" fill="none" stroke="var(--vk)" stroke-opacity=".45" stroke-width="2.9" stroke-dasharray="2.72 5.1"/>
         <circle cx="51" cy="95" r="2.9" fill="var(--vk)" fill-opacity=".55"/>
         <circle cx="196" cy="95" r="17" fill="var(--vk)"/>
         <circle cx="196" cy="95" r="10.5" fill="var(--vm)"/>
         <circle cx="196" cy="95" r="7.5" fill="none" stroke="var(--vk)" stroke-opacity=".45" stroke-width="2.9" stroke-dasharray="2.72 5.1"/>
         <circle cx="196" cy="95" r="2.9" fill="var(--vk)" fill-opacity=".55"/>
         """},
      "pickup" =>
        {236, 90,
         ~S"""
         <path d="M8 68V52Q9 45 19 43L64 37L86 15Q91 10 99 10H141Q148 10 150 16L156 36H222Q227 36 227 41V66Q227 72 222 72H12Q8 72 8 68Z" fill="var(--vc)"/>
         <path d="M8 62H227V66Q227 72 222 72H12Q8 72 8 68Z" fill="black" fill-opacity=".2"/>
         <path d="M8 54V52Q9 45 19 43L64 37H156H222Q227 36 227 41V42H64L22 48Q12 50 8 54Z" fill="white" fill-opacity=".22"/>
         <path d="M71 37L90 18Q93 15 99 15H106V37Z" fill="var(--vg)"/>
         <path d="M110 15H138Q144 15 145 19L149 37H110Z" fill="var(--vg)"/>
         <path d="M110 15H118L113 37H110ZM90 18Q93 15 99 15L80 37H71Z" fill="white" fill-opacity=".16"/>
         <path d="M108 13V64M153 38V64M74 38V56" stroke="black" stroke-opacity=".2" stroke-width="1.2"/>
         <path d="M97 44H105V46.5H97ZM140 44H148V46.5H140Z" fill="black" fill-opacity=".5"/>
         <path d="M9 50Q11 46 19 45L28 44L25 50Q24 52 21 52H8.5Z" fill="white" fill-opacity=".9"/>
         <path d="M222.5 40H227V54H222.5Z" fill="var(--lu-neg)"/>
         <rect x="82" y="31" width="9" height="7" rx="2.5" fill="var(--vk)"/>
         <path d="M26 72A21 21 0 0 1 68 72ZM162 72A21 21 0 0 1 204 72Z" fill="black" fill-opacity=".6"/>
         <circle cx="47" cy="69" r="16" fill="var(--vk)"/>
         <circle cx="47" cy="69" r="9.9" fill="var(--vm)"/>
         <circle cx="47" cy="69" r="7" fill="none" stroke="var(--vk)" stroke-opacity=".45" stroke-width="2.7" stroke-dasharray="2.56 4.8"/>
         <circle cx="47" cy="69" r="2.7" fill="var(--vk)" fill-opacity=".55"/>
         <circle cx="183" cy="69" r="16" fill="var(--vk)"/>
         <circle cx="183" cy="69" r="9.9" fill="var(--vm)"/>
         <circle cx="183" cy="69" r="7" fill="none" stroke="var(--vk)" stroke-opacity=".45" stroke-width="2.7" stroke-dasharray="2.56 4.8"/>
         <circle cx="183" cy="69" r="2.7" fill="var(--vk)" fill-opacity=".55"/>
         """},
      "car" =>
        {196, 74,
         ~S"""
         <path d="M8 54V46Q9 37 22 34L55 28L80 12Q88 7 100 7H122Q135 7 145 14L163 27L178 30Q188 32 188 42V54Q188 58 184 58H12Q8 58 8 54Z" fill="var(--vc)"/>
         <path d="M8 49H188V54Q188 58 184 58H12Q8 58 8 54Z" fill="black" fill-opacity=".2"/>
         <path d="M9 42Q12 36 22 34L55 28H163L178 30Q185 31 187 37L170 34H58L24 39Q14 40 9 42Z" fill="white" fill-opacity=".22"/>
         <path d="M63 28L84 14.5Q90 11.5 98 11.5H106V28Z" fill="var(--vg)"/>
         <path d="M110 11.5H121Q132 11.5 140 17L154 28H110Z" fill="var(--vg)"/>
         <path d="M110 11.5H117L112 28H110ZM84 14.5Q90 11.5 97 11.5L75 28H63Z" fill="white" fill-opacity=".16"/>
         <path d="M108 10V52M68 30Q66 40 68 50M148 30Q146 36 138 40" fill="none" stroke="black" stroke-opacity=".2" stroke-width="1.2"/>
         <path d="M96 34H104V36H96ZM136 33H144V35H136Z" fill="black" fill-opacity=".5"/>
         <path d="M10.5 41Q13 37 21 35.5L30 34L27 39Q26 41 22 41.5Z" fill="white" fill-opacity=".9"/>
         <path d="M178 32Q186 34 187.5 40H180Q177 40 177 37Z" fill="var(--lu-neg)"/>
         <rect x="72" y="23" width="8" height="6" rx="2.5" fill="var(--vk)"/>
         <path d="M27 58A18 18 0 0 1 63 58ZM131 58A18 18 0 0 1 167 58Z" fill="black" fill-opacity=".6"/>
         <circle cx="45" cy="56" r="14" fill="var(--vk)"/>
         <circle cx="45" cy="56" r="8.7" fill="var(--vm)"/>
         <circle cx="45" cy="56" r="6.2" fill="none" stroke="var(--vk)" stroke-opacity=".45" stroke-width="2.4" stroke-dasharray="2.24 4.2"/>
         <circle cx="45" cy="56" r="2.4" fill="var(--vk)" fill-opacity=".55"/>
         <circle cx="149" cy="56" r="14" fill="var(--vk)"/>
         <circle cx="149" cy="56" r="8.7" fill="var(--vm)"/>
         <circle cx="149" cy="56" r="6.2" fill="none" stroke="var(--vk)" stroke-opacity=".45" stroke-width="2.4" stroke-dasharray="2.24 4.2"/>
         <circle cx="149" cy="56" r="2.4" fill="var(--vk)" fill-opacity=".55"/>
         """},
      "motorcycle" =>
        {112, 84,
         ~S"""
         <path d="M22 64L36 26" stroke="var(--vm)" stroke-width="4" stroke-linecap="round"/>
         <path d="M34 20L46 24" stroke="var(--vk)" stroke-width="3.5" stroke-linecap="round"/>
         <path d="M50 62H88" stroke="var(--vm)" stroke-width="4" stroke-linecap="round"/>
         <path d="M44 44H64V62Q64 66 60 66H50Q44 66 44 60Z" fill="var(--vk)"/>
         <path d="M47 49H61M47 54H61M47 59H61" stroke="white" stroke-opacity=".25" stroke-width="1.5"/>
         <path d="M34 30Q42 24 54 28L64 38H92Q96 38 94 42L86 50H66L46 48Q36 44 34 30Z" fill="var(--vc)"/>
         <path d="M36 30Q43 26 54 29L60 36Q48 34 37 36Z" fill="white" fill-opacity=".3"/>
         <path d="M58 34Q64 31 74 34H92Q95 34 95 38H62Z" fill="var(--vk)"/>
         <path d="M26 28Q28 22 35 23L37 32L29 34Z" fill="var(--vc)"/>
         <path d="M25 28Q26 24 30 23.5L31 32L27 32Z" fill="white" fill-opacity=".9"/>
         <path d="M10 52Q14 46 24 46Q32 47 36 54" fill="none" stroke="var(--vc)" stroke-width="4" stroke-linecap="round"/>
         <rect x="68" y="4" width="32" height="28" rx="4" fill="var(--vb)"/>
         <path d="M68 12V8Q68 4 72 4H96Q100 4 100 8V12Z" fill="black" fill-opacity=".14"/>
         <path d="M80 16H88V19H80Z" fill="black" fill-opacity=".3"/>
         <path d="M94 40H100V44H94Z" fill="var(--lu-neg)"/>
         <circle cx="22" cy="64" r="15" fill="var(--vk)"/>
         <circle cx="22" cy="64" r="9.3" fill="var(--vm)"/>
         <circle cx="22" cy="64" r="6.6" fill="none" stroke="var(--vk)" stroke-opacity=".45" stroke-width="2.6" stroke-dasharray="2.4 4.5"/>
         <circle cx="22" cy="64" r="2.6" fill="var(--vk)" fill-opacity=".55"/>
         <circle cx="88" cy="64" r="15" fill="var(--vk)"/>
         <circle cx="88" cy="64" r="9.3" fill="var(--vm)"/>
         <circle cx="88" cy="64" r="6.6" fill="none" stroke="var(--vk)" stroke-opacity=".45" stroke-width="2.6" stroke-dasharray="2.4 4.5"/>
         <circle cx="88" cy="64" r="2.6" fill="var(--vk)" fill-opacity=".55"/>
         """},
      "bus" =>
        {500, 140,
         ~S"""
         <path d="M8 112V52Q8 20 28 14Q34 11 46 11H476Q490 11 491 24L492 112Q492 118 486 118H14Q8 118 8 112Z" fill="var(--vc)"/>
         <path d="M22 17Q30 11 46 11H476Q488 11 490 20H20Z" fill="white" fill-opacity=".22"/>
         <path d="M8 102H492V112Q492 118 486 118H14Q8 118 8 112Z" fill="black" fill-opacity=".2"/>
         <path d="M10 72V52Q11 34 19 27H40V72Z" fill="var(--vg)"/>
         <path d="M48 27H78Q80 27 80 29V108H46V29Q46 27 48 27Z" fill="var(--vg)"/>
         <path d="M63 27V108" stroke="var(--vc)" stroke-width="2"/>
         <path d="M90 27H476Q482 27 482 33V66Q482 68 480 68H92Q88 68 88 64V29Q88 27 90 27Z" fill="var(--vg)"/>
         <path d="M144 27V68M200 27V68M256 27V68M312 27V68M368 27V68M424 27V68" stroke="var(--vc)" stroke-width="3"/>
         <path d="M92 27H108L94 68H92ZM204 27H220L206 68H202ZM316 27H332L318 68H314ZM19 27H30L16 72H10V52Q11 34 19 27Z" fill="white" fill-opacity=".14"/>
         <path d="M150 90H340M392 90H484" stroke="black" stroke-opacity=".12" stroke-width="1.5"/>
         <path d="M8 84H18Q21 84 20 88L19 94H8Z" fill="white" fill-opacity=".9"/>
         <path d="M487.5 76H492V94H487.5Z" fill="var(--lu-neg)"/>
         <path d="M88 118A24 24 0 0 1 136 118ZM346 118A24 24 0 0 1 394 118Z" fill="black" fill-opacity=".6"/>
         <circle cx="112" cy="115" r="19" fill="var(--vk)"/>
         <circle cx="112" cy="115" r="11.8" fill="var(--vm)"/>
         <circle cx="112" cy="115" r="8.4" fill="none" stroke="var(--vk)" stroke-opacity=".45" stroke-width="3.2" stroke-dasharray="3.04 5.7"/>
         <circle cx="112" cy="115" r="3.2" fill="var(--vk)" fill-opacity=".55"/>
         <circle cx="370" cy="115" r="19" fill="var(--vk)"/>
         <circle cx="370" cy="115" r="11.8" fill="var(--vm)"/>
         <circle cx="370" cy="115" r="8.4" fill="none" stroke="var(--vk)" stroke-opacity=".45" stroke-width="3.2" stroke-dasharray="3.04 5.7"/>
         <circle cx="370" cy="115" r="3.2" fill="var(--vk)" fill-opacity=".55"/>
         """}
    },
    "top" => %{
      "semi" =>
        {20, 70,
         ~S"""
         <path d="M7 14H13V24H7Z" fill="var(--vk)"/>
         <rect x="2" y="20" width="16" height="49" rx="1.5" fill="var(--vb)" stroke="black" stroke-opacity=".3" stroke-width=".75"/>
         <path d="M10 23V66" stroke="black" stroke-opacity=".12"/>
         <path d="M4 23H16M4 66H16" stroke="black" stroke-opacity=".12"/>
         <path d="M3.5 6Q3.5 1 10 1Q16.5 1 16.5 6V16Q16.5 17.5 15 17.5H5Q3.5 17.5 3.5 16Z" fill="var(--vc)" stroke="black" stroke-opacity=".3" stroke-width=".75"/>
         <path d="M4.8 9Q10 6 15.2 9L14.6 12H5.4Z" fill="var(--vg)"/>
         <path d="M1.5 9H3.5V11H1.5ZM16.5 9H18.5V11H16.5Z" fill="var(--vk)"/>
         """},
      "truck" =>
        {20, 48,
         ~S"""
         <rect x="2" y="13" width="16" height="34" rx="1.5" fill="var(--vb)" stroke="black" stroke-opacity=".3" stroke-width=".75"/>
         <path d="M10 16V44M4 16H16M4 44H16" stroke="black" stroke-opacity=".12"/>
         <path d="M3 4Q3 1 10 1Q17 1 17 4V11Q17 12.5 15.5 12.5H4.5Q3 12.5 3 11Z" fill="var(--vc)" stroke="black" stroke-opacity=".3" stroke-width=".75"/>
         <path d="M4.2 4.5Q10 2 15.8 4.5L15 7.5H5Z" fill="var(--vg)"/>
         <path d="M1 4.5H3V6.5H1ZM17 4.5H19V6.5H17Z" fill="var(--vk)"/>
         """},
      "van" =>
        {20, 42,
         ~S"""
         <path d="M3 8Q3 1 10 1Q17 1 17 8V38Q17 41 14 41H6Q3 41 3 38Z" fill="var(--vc)" stroke="black" stroke-opacity=".3" stroke-width=".75"/>
         <path d="M4.3 10.5Q10 6.5 15.7 10.5L14.6 14H5.4Z" fill="var(--vg)"/>
         <path d="M5 17H15V38H5Z" fill="white" fill-opacity=".22"/>
         <path d="M5 24H15M5 31H15" stroke="black" stroke-opacity=".14"/>
         <path d="M1.2 10H3V12.5H1.2ZM17 10H18.8V12.5H17Z" fill="var(--vk)"/>
         """},
      "pickup" =>
        {20, 40,
         ~S"""
         <path d="M3 7Q3 1 10 1Q17 1 17 7V37Q17 39 15 39H5Q3 39 3 37Z" fill="var(--vc)" stroke="black" stroke-opacity=".3" stroke-width=".75"/>
         <path d="M4.5 12.5Q10 9 15.5 12.5L14.5 16H5.5Z" fill="var(--vg)"/>
         <path d="M5.5 20.5H14.5V22.5H5.5Z" fill="var(--vg)"/>
         <path d="M5 25H15V37H5Z" fill="black" fill-opacity=".45"/>
         <path d="M1.3 12.5H3V15H1.3ZM17 12.5H18.7V15H17Z" fill="var(--vk)"/>
         """},
      "car" =>
        {20, 36,
         ~S"""
         <path d="M3 8Q3 1 10 1Q17 1 17 8V29Q17 35 10 35Q3 35 3 29Z" fill="var(--vc)" stroke="black" stroke-opacity=".3" stroke-width=".75"/>
         <path d="M4.5 12Q10 8 15.5 12L14.3 16H5.7Z" fill="var(--vg)"/>
         <path d="M5.7 26H14.3L15 29Q10 31.5 5 29Z" fill="var(--vg)"/>
         <path d="M5.7 17H14.3V25H5.7Z" fill="white" fill-opacity=".22"/>
         <path d="M1.5 12H3V14H1.5ZM17 12H18.5V14H17Z" fill="var(--vk)"/>
         """},
      "motorcycle" =>
        {20, 30,
         ~S"""
         <rect x="8.3" y="1" width="3.4" height="9" rx="1.7" fill="var(--vk)"/>
         <rect x="8.3" y="20" width="3.4" height="9" rx="1.7" fill="var(--vk)"/>
         <path d="M3 8.5Q10 5.5 17 8.5" fill="none" stroke="var(--vk)" stroke-width="1.8" stroke-linecap="round"/>
         <path d="M10 6Q14 8 13.5 14L12.5 20H7.5L6.5 14Q6 8 10 6Z" fill="var(--vc)" stroke="black" stroke-opacity=".3" stroke-width=".75"/>
         <rect x="5" y="17.5" width="10" height="8.5" rx="1.5" fill="var(--vb)" stroke="black" stroke-opacity=".3" stroke-width=".75"/>
         """},
      "bus" =>
        {20, 64,
         ~S"""
         <path d="M2.5 5Q2.5 1 10 1Q17.5 1 17.5 5V60Q17.5 63 14.5 63H5.5Q2.5 63 2.5 60Z" fill="var(--vc)" stroke="black" stroke-opacity=".3" stroke-width=".75"/>
         <path d="M3.8 4.5Q10 2 16.2 4.5L15.5 7.5H4.5Z" fill="var(--vg)"/>
         <path d="M6 14H14V22H6ZM6 42H14V50H6Z" fill="white" fill-opacity=".3" stroke="black" stroke-opacity=".15" stroke-width=".5"/>
         <path d="M4.5 28H15.5M4.5 36H15.5M4.5 56H15.5" stroke="black" stroke-opacity=".14"/>
         <path d="M.8 5H2.5V8H.8ZM17.5 5H19.2V8H17.5Z" fill="var(--vk)"/>
         """}
    }
  }
  @min Map.new(@art, fn {view, types} ->
         {view,
          Map.new(types, fn {type, {w, h, shapes}} ->
            {type, {w, h, String.replace(shapes, ~r/\s*\n\s*/, "")}}
          end)}
       end)

  @types ~w(semi truck van pickup car motorcycle bus)

  def types, do: @types

  def get(view, type), do: @min |> Map.fetch!(view) |> Map.fetch!(type)
end
