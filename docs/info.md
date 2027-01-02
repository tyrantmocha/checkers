<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

| Variable Name | Type | Function |
| --- | --- | --- |
| `hsync`, `vsync` | `wire` | VGA Sync |
| `R`, `G`, `B` | `wire [1:0]` | Red / Green / Blue VGA Output |
| `video_active` | `wire` | Whether the VGA is active |
| `pix_x`, `pix_y` | `wire [9:0]` | Current x / y position in the VGA Output |
| `inp_b`, `inp_y`, `inp_select`, `inp_start`, `inp_up`, `inp_down`, `inp_left`, `inp_right`, `inp_a`, `inp_x`, `inp_l`, `inp_r` | `wire` | Gamepad PMOD Input |
| `last_inp_left`, `last_inp_right`, `last_inp_up`, `last_inp_down`, `last_inp_select`, `last_inp_a` | `reg` | Last Gamepad PMOD Input (so that one press doesn't result in the same action being repeated every clock cycle) |
| `turn` | `reg` | Whose turn it is |
| `jumped` | `reg` | Whether the player whose turn it is has performed a jump (if so, they can only perform further jumps with the same checker) |
| `board` | An 8x8 2D array of `reg [2:0]` | The checkerboard state; `0` represents a dark red checker, `1` a cream checker, `2` a dark red king, `3` a cream king, and `4` a blank square |
| `grid_x`, `grid_y` | `wire [7:0]` | The coordinates of the current square in the VGA Output, calculated from `pix_x` and `pix_y` |
| `tile` | `wire [2:0]` | The value of the current square in the VGA Output in `board` |
| `pos_x`, `pos_y` | `wire [7:0]` | The current position of `pix_x` and `pix_y` relative to the upper-left corner of the current square in the VGA Output |
| `selection_x`, `selection_y` | `reg [3:0]` | The coordinates of the square the selection cursor is currently on |
| `selected_tile` | `wire [2:0]` | The value of the square the selection cursor is currently on in `board` |
| `last_selection_x`, `last_selection_y` | `reg [3:0]` | The coordinates of the last selected checker (default `8`, `8` if the last selected square was not a checker belonging to the player whose turn it is) |
| `legal` | `reg [7:0]` | Whether each of the eight possible moves with the last selected checker is legal (legal moves for the last selected checker are also highlighted in light blue in the VGA output) |

The tt_um_checkers module in `checkers.v` handles all of the game logic: it initializes and updates `turn`, `jumped`, `board`, `selection_x`, `selection_y`, `last_selection_x`, `last_selection_y`, and `legal` based on gamepad input.

The render_board module in `checkers.v` calculates the correct RGB values for the current `pix_x` and `pix_y`.

The hvsync_generator module in `hvsync_generator.v` (from [VGA Playground](https://vga-playground.com/?preset=gamepad)) generates the video sync.

The gamepad_pmod_single module in `gamepad_pmod.v` (also from [VGA Playground](https://vga-playground.com/?preset=gamepad)) processes the gamepad input.

## How to test

Connect a Tiny VGA Pmod, a Gamepad Pmod, and a single controller, then use the arrows and select / a to play checkers with yourself (or a friend who's willing to share the same gamepad)!

| Control | Function |
| --- | --- |
| `inp_left` | Tap to move the selection cursor left 1 square |
| `inp_right` | Tap to move the selection cursor right 1 square |
| `inp_up` | Tap to move the selection cursor up 1 square |
| `inp_down` | Tap to move the selection cursor down 1 square |
| `inp_select` | Select / move a checker |
| `inp_a` | End your turn (if it involved a jump) |

Once you select a checker, its legal moves will be highlighted in light blue. Move the selection cursor to one of these destination squares and press select again to confirm!

If you performed ordinary movement with your selected checker, it will automatically become the other player's turn. If you performed a jump, then you can either perform further jumps with the same checker or end your turn by pressing a.

The player whose turn it is will be displayed in a little cell beneath the checkerboard. The dark red checkers move first, then the cream ones. Kings are represented as ordinary checkers with a small indentation in the other player's checker color.

If you are unable to make a move on your turn, either because you ran out of checkers or because your remaining checkers have no legal moves, you lose and the other player wins!

## External hardware

1x [Tiny VGA Pmod](https://store.tinytapeout.com/products/Tiny-VGA-Pmod-p678647356)

1x [Gamepad Pmod](https://store.tinytapeout.com/products/Gamepad-Pmod-p741891425)

1x Super NES Gamepad (any)
