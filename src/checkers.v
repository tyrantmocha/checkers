/*
 * Copyright (c) 2026 Tyrant Mocha
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module render_board(
  input wire clk,
  input wire video_active,
  input reg turn,
  input wire [7:0] grid_x,
  input wire [7:0] grid_y,
  input wire [2:0] tile,
  input wire [7:0] pos_x,
  input wire [7:0] pos_y,
  input wire [3:0] selection_x,
  input wire [3:0] selection_y,
  input reg [3:0] last_selection_x,
  input reg [3:0] last_selection_y,
  input reg [7:0] legal,
  output wire [1:0] R,
  output wire [1:0] G,
  output wire [1:0] B
);

reg [1:0] TR;
reg [1:0] TG;
reg [1:0] TB;

always @(posedge clk) begin
  if (video_active) begin
    if (grid_x < 8 && grid_y < 8) begin
      if (tile[2] == 1 || pos_x < 6 || pos_x >= 26 || pos_y < 6 || pos_y >= 26) begin
        if (grid_x == selection_x && grid_y == selection_y) begin
          TR <= 0;
          TG <= 0;
          TB <= 3;
        end else if ((grid_x == last_selection_x && grid_y == last_selection_y) ||
                     (grid_x == (last_selection_x - 2) && grid_y == (last_selection_y - 2) && legal[0]) ||
                     (grid_x == (last_selection_x - 1) && grid_y == (last_selection_y - 1) && legal[1]) ||
                     (grid_x == (last_selection_x + 2) && grid_y == (last_selection_y - 2) && legal[2]) ||
                     (grid_x == (last_selection_x + 1) && grid_y == (last_selection_y - 1) && legal[3]) ||
                     (grid_x == (last_selection_x - 2) && grid_y == (last_selection_y + 2) && legal[4]) ||
                     (grid_x == (last_selection_x - 1) && grid_y == (last_selection_y + 1) && legal[5]) ||
                     (grid_x == (last_selection_x + 2) && grid_y == (last_selection_y + 2) && legal[6]) ||
                     (grid_x == (last_selection_x + 1) && grid_y == (last_selection_y + 1) && legal[7])) begin
          TR <= 2;
          TG <= 2;
          TB <= 3;
        end else if ((grid_x + grid_y) % 2 == 0) begin
          TR <= 3;
          TG <= 3;
          TB <= 3;
        end else begin
          TR <= 0;
          TG <= 2;
          TB <= 1;
        end
      end else if (tile[1] == 0 || pos_x < 12 || pos_x >= 20 || pos_y < 12 || pos_y >= 20) begin
        if (tile[0] == 0) begin
          TR <= 2;
          TG <= 0;
          TB <= 0;
        end else begin
          TR <= 3;
          TG <= 3;
          TB <= 2;
        end
      end else begin
        if (tile[0] == 0) begin
          TR <= 3;
          TG <= 3;
          TB <= 2;
        end else begin
          TR <= 2;
          TG <= 0;
          TB <= 0;
        end
      end
    end else if (grid_x == 0 && grid_y == 9) begin
      if (pos_x < 6 || pos_x >= 26 || pos_y < 6 || pos_y >= 26) begin
        TR <= 0;
        TG <= 2;
        TB <= 1;
      end else if (turn == 0) begin
        TR <= 2;
        TG <= 0;
        TB <= 0;
      end else begin
        TR <= 3;
        TG <= 3;
        TB <= 2;
      end
    end else begin
      TR <= 0;
      TG <= 0;
      TB <= 0;
    end
  end else begin
    TR <= 0;
    TG <= 0;
    TB <= 0;
  end
end

assign R = TR;
assign G = TG;
assign B = TB;

endmodule

module tt_um_checkers(
  input  wire [7:0] ui_in,    // Dedicated inputs
  output wire [7:0] uo_out,   // Dedicated outputs
  input  wire [7:0] uio_in,   // IOs: Input path
  output wire [7:0] uio_out,  // IOs: Output path
  output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
  input  wire       ena,      // always 1 when the design is powered, so you can ignore it
  input  wire       clk,      // clock
  input  wire       rst_n     // reset_n - low to reset
);

// Unused outputs assigned to 0
assign uio_out = 0;
assign uio_oe = 0;

// Suppress unused signals warning
wire _unused_ok = &{ena, ui_in[7], ui_in[4:0], uio_in};

// VGA signals
wire hsync;
wire vsync;
wire [1:0] R;
wire [1:0] G;
wire [1:0] B;
wire video_active;
wire [9:0] pix_x;
wire [9:0] pix_y;

reg turn;
reg jumped;
reg [2:0] board [7:0][7:0];

wire [7:0] grid_x = pix_x / 32;
wire [7:0] grid_y = pix_y / 32;
wire [2:0] tile = board[grid_y][grid_x];
wire [7:0] pos_x = pix_x % 32;
wire [7:0] pos_y = pix_y % 32;

reg [3:0] selection_x;
reg [3:0] selection_y;
wire [2:0] selected_tile = board[selection_y][selection_x];

reg [3:0] last_selection_x;
reg [3:0] last_selection_y;
reg [7:0] legal;

render_board rb(
  clk,
  video_active,
  turn,
  grid_x,
  grid_y,
  tile,
  pos_x,
  pos_y,
  selection_x,
  selection_y,
  last_selection_x,
  last_selection_y,
  legal,
  R,
  G,
  B
);

// TinyVGA PMOD
assign uo_out = {hsync, B[0], G[0], R[0], vsync, B[1], G[1], R[1]};

hvsync_generator hvsync_gen(
  .clk(clk),
  .reset(~rst_n),
  .hsync(hsync),
  .vsync(vsync),
  .display_on(video_active),
  .hpos(pix_x),
  .vpos(pix_y)
);

// Gamepad PMOD
wire inp_b, inp_y, inp_select, inp_start, inp_up, inp_down, inp_left, inp_right, inp_a, inp_x, inp_l, inp_r;

gamepad_pmod_single driver (
  // Inputs:
  .rst_n(rst_n),
  .clk(clk),
  .pmod_data(ui_in[6]),
  .pmod_clk(ui_in[5]),
  .pmod_latch(ui_in[4]),
  // Outputs:
  .b(inp_b),
  .y(inp_y),
  .select(inp_select),
  .start(inp_start),
  .up(inp_up),
  .down(inp_down),
  .left(inp_left),
  .right(inp_right),
  .a(inp_a),
  .x(inp_x),
  .l(inp_l),
  .r(inp_r)
);

reg last_inp_left;
reg last_inp_right;
reg last_inp_up;
reg last_inp_down;
reg last_inp_select;
reg last_inp_a;

always @(posedge clk) begin
  if (inp_left && !last_inp_left && selection_x > 0) begin
    selection_x <= selection_x - 1;
  end
  if (inp_right && !last_inp_right && selection_x < 7) begin
    selection_x <= selection_x + 1;
  end
  if (inp_up && !last_inp_up && selection_y > 0) begin
    selection_y <= selection_y - 1;
  end
  if (inp_down && !last_inp_down && selection_y < 7) begin
    selection_y <= selection_y + 1;
  end
  if (inp_select && !last_inp_select) begin
    if (last_selection_x < 8 && last_selection_y < 8) begin
      if ((selection_x == (last_selection_x - 1) && selection_y == (last_selection_y - 1) && legal[1]) ||
          (selection_x == (last_selection_x + 1) && selection_y == (last_selection_y - 1) && legal[3]) ||
          (selection_x == (last_selection_x - 1) && selection_y == (last_selection_y + 1) && legal[5]) ||
          (selection_x == (last_selection_x + 1) && selection_y == (last_selection_y + 1) && legal[7])) begin
        if (selection_y == 0 || selection_y == 7) begin
          board[selection_y][selection_x] <= {1'b1, turn};
        end
        else begin
          board[selection_y][selection_x] <= board[last_selection_y][last_selection_x];
        end
        board[last_selection_y][last_selection_x] <= 4;
        last_selection_x <= 8;
        last_selection_y <= 8;
        turn <= !turn;
      end else if ((selection_x == (last_selection_x - 2) && selection_y == (last_selection_y - 2) && legal[0]) ||
                   (selection_x == (last_selection_x + 2) && selection_y == (last_selection_y - 2) && legal[2]) ||
                   (selection_x == (last_selection_x - 2) && selection_y == (last_selection_y + 2) && legal[4]) ||
                   (selection_x == (last_selection_x + 2) && selection_y == (last_selection_y + 2) && legal[6])) begin
        if (selection_y == 0 || selection_y == 7) begin
          board[selection_y][selection_x] <= {1'b1, turn};
        end
        else begin
          board[selection_y][selection_x] <= board[last_selection_y][last_selection_x];
        end
        board[(selection_y + last_selection_y) / 2][(selection_x + last_selection_x) / 2] <= 4;
        board[last_selection_y][last_selection_x] <= 4;
        last_selection_x <= selection_x;
        last_selection_y <= selection_y;
        jumped <= 1;
      end else if (!jumped) begin
        last_selection_x <= 8;
        last_selection_y <= 8;
      end
    end
    if ((selected_tile == turn || selected_tile == {1'b1, turn}) && !jumped) begin
      last_selection_x <= selection_x;
      last_selection_y <= selection_y;
    end
  end
  if (inp_a && !last_inp_a && jumped) begin
    last_selection_x <= 8;
    last_selection_y <= 8;
    turn <= !turn;
    jumped <= 0;
  end
  last_inp_left <= inp_left;
  last_inp_right <= inp_right;
  last_inp_up <= inp_up;
  last_inp_down <= inp_down;
  last_inp_select <= inp_select;
  last_inp_a <= inp_a;
  if (last_selection_x >= 8 || last_selection_y >= 8) begin
    legal <= 0;
  end else begin
    legal[0] <= ((turn == 0 || board[last_selection_y][last_selection_x][1] == 1) && last_selection_x >= 2 && last_selection_y >= 2 && board[last_selection_y - 2][last_selection_x - 2][2] == 1 && (board[last_selection_y - 1][last_selection_x - 1] == !turn || board[last_selection_y - 1][last_selection_x - 1] == {1'b1, !turn}));
    legal[1] <= ((turn == 0 || board[last_selection_y][last_selection_x][1] == 1) && !jumped && last_selection_x >= 1 && last_selection_y >= 1 && board[last_selection_y - 1][last_selection_x - 1][2] == 1);
    legal[2] <= ((turn == 0 || board[last_selection_y][last_selection_x][1] == 1) && last_selection_x < 6 && last_selection_y >= 2 && board[last_selection_y - 2][last_selection_x + 2][2] == 1 && (board[last_selection_y - 1][last_selection_x + 1] == !turn || board[last_selection_y - 1][last_selection_x + 1] == {1'b1, !turn}));
    legal[3] <= ((turn == 0 || board[last_selection_y][last_selection_x][1] == 1) && !jumped && last_selection_x < 7 && last_selection_y >= 1 && board[last_selection_y - 1][last_selection_x + 1][2] == 1);
    legal[4] <= ((turn == 1 || board[last_selection_y][last_selection_x][1] == 1) && last_selection_x >= 2 && last_selection_y < 6 && board[last_selection_y + 2][last_selection_x - 2][2] == 1 && (board[last_selection_y + 1][last_selection_x - 1] == !turn || board[last_selection_y + 1][last_selection_x - 1] == {1'b1, !turn}));
    legal[5] <= ((turn == 1 || board[last_selection_y][last_selection_x][1] == 1) && !jumped && last_selection_x >= 1 && last_selection_y < 7 && board[last_selection_y + 1][last_selection_x - 1][2] == 1);
    legal[6] <= ((turn == 1 || board[last_selection_y][last_selection_x][1] == 1) && last_selection_x < 6 && last_selection_y < 6 && board[last_selection_y + 2][last_selection_x + 2][2] == 1 && (board[last_selection_y + 1][last_selection_x + 1] == !turn || board[last_selection_y + 1][last_selection_x + 1] == {1'b1, !turn}));
    legal[7] <= ((turn == 1 || board[last_selection_y][last_selection_x][1] == 1) && !jumped && last_selection_x < 7 && last_selection_y < 7 && board[last_selection_y + 1][last_selection_x + 1][2] == 1);
  end
  if (~rst_n) begin
    turn <= 0;
    jumped <= 0;
    for (integer i = 0; i < 8; i = i + 1) begin
      for (integer j = 0; j < 8; j = j + 1) begin
        if ((i + j) % 2 == 1) begin
          if (i <= 2)
            board[i][j] <= 1;
          else if (i >= 5)
            board[i][j] <= 0;
          else
            board[i][j] <= 4;
        end else
          board[i][j] <= 4;
      end
    end
    selection_x <= 0;
    selection_y <= 7;
    last_selection_x <= 8;
    last_selection_y <= 8;
  end
end

endmodule
