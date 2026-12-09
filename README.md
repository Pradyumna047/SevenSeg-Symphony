<div align="center">

# ✨ SevenSeg Symphony ✨

### *Eight digits. One decoder. Zero flicker.*

A modular **VHDL** driver that multiplexes **8 seven-segment digits** on an **Artix-7 FPGA**.
It cycles through the digits fast enough that your eyes see all of them lit at once.

<br>

```text
 _         _    _         _    _    _
| |    |   _|   _|  |_|  |_   |_     |
|_|    |  |_    _|    |   _|  |_|    |
```

<br>

![VHDL](https://img.shields.io/badge/Language-VHDL-8A2BE2?style=for-the-badge)
![Vivado](https://img.shields.io/badge/Tool-Xilinx%20Vivado-E01F27?style=for-the-badge)
![FPGA](https://img.shields.io/badge/FPGA-Artix--7%20XC7A100T-0A66C2?style=for-the-badge)
![Simulation](https://img.shields.io/badge/Simulated-XSim-2EA44F?style=for-the-badge)
![Type](https://img.shields.io/badge/Curriculum-Project-F59E0B?style=for-the-badge)

</div>

---

## 📖 Table of Contents

- [How it works](#-how-it-works)
- [Architecture](#%EF%B8%8F-architecture)
- [Modules](#-modules)
- [Top-level interface](#-top-level-interface)
- [Segment encoding](#-segment-encoding)
- [Timing](#%EF%B8%8F-timing)
- [Simulation](#-simulation)
- [Getting started](#-getting-started)
- [Project structure](#-project-structure)

---

## 💡 How it works

A board with 8 seven-segment digits has **56 segment LEDs**. Wiring each one to its own pin would cost a lot of pins.
Instead, all 8 digits **share the same 7 segment lines**, and each digit has its own **anode** (enable) line.

The driver then repeats three steps very quickly:

> **1.** 🔦 Turn on **one** digit's anode<br>
> **2.** 🔢 Put **that** digit's segment pattern on the shared lines<br>
> **3.** ➡️ Move to the next digit, and wrap around after the 8th

Each digit is refreshed more than **1,000 times per second**. That is far faster than the eye can follow, so all 8 digits appear lit at the same time. This effect is called **persistence of vision** 👀.

---

## 🏗️ Architecture

```mermaid
flowchart LR
    CLK(["⏱️ clk_in<br/>100 MHz"]) --> DIV["<b>Clk_Div</b><br/>÷ 10,000"]
    RST(["🔄 reset<br/>(active-low)"]) -.-> DIV
    RST -.-> RING
    DIV -- "10 kHz" --> RING["<b>Ring_Cnt</b><br/>8-bit one-cold<br/>rotator"]
    RING -- "digit_select" --> MUX["<b>Digit_mux</b><br/>8 → 1"]
    DIGITS(["🔢 digits<br/>8 × 4-bit"]) --> MUX
    MUX -- "4-bit digit" --> DEC["<b>dec_to_7seg</b><br/>decoder"]
    DEC --> SEG(["💡 seg_out<br/>7 bits"])
    RING --> AN(["🎯 an_out<br/>8 bits"])

    classDef io fill:#1f2937,stroke:#60a5fa,color:#f9fafb
    classDef block fill:#312e81,stroke:#a78bfa,color:#f9fafb
    class CLK,RST,DIGITS,SEG,AN io
    class DIV,RING,MUX,DEC block
```

The **ring counter** does two jobs at once. Its output drives the display's **anodes** directly, and it also tells the **multiplexer** which digit to send to the decoder. Because one signal controls both, the anode that is on and the pattern on the segment lines always belong to the same digit.

---

## 🧩 Modules

| | Module | What it does |
|:-:|---|---|
| 🎛️ | **`LED_driver`** | Top level. Connects the four building blocks below. |
| ⏱️ | **`Clk_Div`** | Clock divider. Toggles its output every `count_width` input cycles (set to **5000** here). |
| 🔁 | **`Ring_Cnt`** | Ring counter. Rotates a single `0` through an 8-bit vector (`11111110 → 11111101 → …`). |
| 🔀 | **`Digit_mux`** | 8-to-1 multiplexer. Picks the 4-bit digit whose select bit is low. |
| 🔢 | **`dec_to_7seg`** | Decoder. Turns a digit from **0 to 9** into an active-low segment pattern. Any other value blanks the digit. |
| 📦 | **`my_package`** | Defines the `digit_vector` array type and a `bin2_bcd` procedure (*double-dabble* binary-to-BCD conversion). |

---

## 🔌 Top-level interface

```vhdl
entity LED_driver is
    Port ( digits  : in  digit_vector(7 downto 0);         -- eight 4-bit digits
           clk_in  : in  STD_LOGIC;                        -- 100 MHz system clock
           reset   : in  STD_LOGIC;                        -- active-low reset
           an_out  : out STD_LOGIC_VECTOR (7 downto 0);    -- digit anodes (active-low)
           seg_out : out STD_LOGIC_VECTOR (6 downto 0));   -- segments g..a (active-low)
end LED_driver;
```

| Port | Dir | Width | Active | Description |
|---|:-:|:-:|:-:|---|
| `digits` | ⬅️ in | 8 × 4 | – | The digit values to show, one per position |
| `clk_in` | ⬅️ in | 1 | ↑ edge | System clock |
| `reset` | ⬅️ in | 1 | **low** | Restarts the divider and the ring counter |
| `an_out` | ➡️ out | 8 | **low** | Enables one digit at a time |
| `seg_out` | ➡️ out | 7 | **low** | Segment pattern for the enabled digit |

---

## 🔆 Segment encoding

`seg_out(6 downto 0)` maps to segments **g f e d c b a**. A `0` turns a segment **on** (common-anode display).

<table>
<tr>
<td>

```text
      ━━━ a ━━━
     ┃         ┃
     f         b
     ┃         ┃
      ━━━ g ━━━
     ┃         ┃
     e         c
     ┃         ┃
      ━━━ d ━━━
```

</td>
<td>

| Digit | `gfedcba` | Digit | `gfedcba` |
|:-:|:-:|:-:|:-:|
| **0** | `1000000` | **5** | `0010010` |
| **1** | `1111001` | **6** | `0000010` |
| **2** | `0100100` | **7** | `1111000` |
| **3** | `0110000` | **8** | `0000000` |
| **4** | `0011001` | **9** | `0010000` |
| | | *other* | `1111111` *(blank)* |

</td>
</tr>
</table>

---

## ⏲️ Timing

| Stage | Frequency | Period |
|---|--:|--:|
| 🟦 System clock (`clk_in`) | 100 MHz | 10 ns |
| 🟪 Divided clock (one digit step) | 10 kHz | 100 µs |
| 🟩 Full 8-digit frame | **1.25 kHz** | 800 µs |

`Clk_Div` toggles after 5,000 cycles, so one full output period takes 2 × 5,000 = **10,000** input cycles.
The whole display is redrawn about **1,250 times per second**, which is well above the roughly 60 Hz at which flicker becomes visible. ✅

---

## 🧪 Simulation

The testbench **`LED_Driver_TBW`** does three things:

- ⏱️ generates a **100 MHz** clock (10 ns period)
- 🔄 holds `reset` low for **50 ns**, then releases it
- 🔢 loads the digits **0 to 7** into positions 0 to 7, so the display should read **`76543210`**

**To run it in Vivado:** open the project, then click **Flow Navigator → Simulation → Run Behavioral Simulation**.

> [!TIP]
> One digit step lasts 100 µs, so to see the anodes cycle through all 8 digits, run the simulation for at least **1 ms**:
> ```tcl
> run 1 ms
> ```

---

## 🚀 Getting started

```bash
# 1️⃣  Clone the repository
git clone https://github.com/Pradyumna047/SevenSeg-Symphony.git

# 2️⃣  Open LED_Driver.xpr in Xilinx Vivado

# 3️⃣  Simulate, synthesize, and implement
```

> [!NOTE]
> `Clk_Div` and `Ring_Cnt` are reused from a companion **LED_Chaser** project. The Vivado project loads them from `../LED_Chaser/LED_Chaser.srcs/`, so that folder must sit next to this one.

> [!IMPORTANT]
> The target part is **XC7A100T-CSG324-1** (as used on the Nexys A7-100T). Before generating a bitstream, add an **XDC constraints file** that maps `clk_in`, `reset`, `an_out` and `seg_out` to your board's pins.

---

## 📁 Project structure

```text
📦 SevenSeg-Symphony
 ┣ 📂 LED_Driver.srcs
 ┃ ┣ 📂 sources_1/new
 ┃ ┃ ┣ 📜 LED_driver.vhd      ← top level
 ┃ ┃ ┣ 📜 Digit_mux.vhd       ← 8:1 digit multiplexer
 ┃ ┃ ┣ 📜 dec_to_7seg.vhd     ← 7-segment decoder
 ┃ ┃ ┗ 📜 my_package.vhd      ← types and BCD procedure
 ┃ ┗ 📂 sim_1/new
 ┃   ┗ 🧪 LED_Driver_TBW.vhd  ← testbench
 ┣ ⚙️ LED_Driver.xpr          ← Vivado project file
 ┗ 📝 README.md
```

---

## 🎓 What this project covers

- 🧱 **Modular RTL design**: small blocks that each do one job, connected in a top-level entity
- 📦 **VHDL packages**: custom array types and reusable procedures
- ⚙️ **Generics**: the same divider and counter work with different sizes and speeds
- 🔀 **Concurrent and sequential VHDL**: `with … select` alongside clocked `process` blocks
- 🧪 **Testbench-driven verification** in Vivado XSim

---

<div align="center">

**Built with ☕ and VHDL as part of a digital design curriculum**

⭐ *If you found this useful, consider starring the repo!* ⭐

</div>
