# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

from pathlib import Path
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles
from PIL import Image

frame = 1

def Hsync(dut):
  return dut.uo_out.value[7]

def Vsync(dut):
  return dut.uo_out.value[3]

def Color(dut):
  r1 = int(dut.uo_out.value[0])
  g1 = int(dut.uo_out.value[1])
  b1 = int(dut.uo_out.value[2])
  r0 = int(dut.uo_out.value[4])
  g0 = int(dut.uo_out.value[5])
  b0 = int(dut.uo_out.value[6])
  r = (r1 * 2 + r0) * 85
  g = (g1 * 2 + g0) * 85
  b = (b1 * 2 + b0) * 85
  return (r, g, b)

def AssertVideoOff(dut):
  col = Color(dut)
  assert col == (0, 0, 0), col

async def ReadFrame(dut):
  while Vsync(dut):
    if not Hsync(dut):
      AssertVideoOff(dut)
    await ClockCycles(dut.clk, 1)
  while not Vsync(dut):
    AssertVideoOff(dut)
    await ClockCycles(dut.clk, 1)
  await ClockCycles(dut.clk, 800 * 32)
  image = Image.new("RGB", (640, 480), color="black")
  for y in range(480):
    while Hsync(dut):
      await ClockCycles(dut.clk, 1)
    while not Hsync(dut):
      AssertVideoOff(dut)
      await ClockCycles(dut.clk, 1)
    for _ in range(48):
      AssertVideoOff(dut)
      await ClockCycles(dut.clk, 1)
    for x in range(640):
      image.putpixel((x, y), Color(dut))
      await ClockCycles(dut.clk, 1)
  return image

def DecodeBoard(image):
  result = ["--------"]
  for j in range(8):
    row = []
    for i in range(8):
      col1 = image.getpixel((i * 32, j * 32))
      col2 = image.getpixel((i * 32 + 16, j * 32 + 11))
      col3 = image.getpixel((i * 32 + 16, j * 32 + 12))
      ccc = (col1, col2, col3)
      WBOARD = (255, 255, 255)
      GBOARD = (0, 170, 85)
      SELECT = (0, 0, 255)
      TARGET = (170, 170, 255)
      RCHECK = (170, 0, 0)
      CCHECK = (255, 255, 170)
      if ccc == (WBOARD, WBOARD, WBOARD):
        row.append(".")
      elif ccc == (GBOARD, GBOARD, GBOARD):
        row.append(" ")
      elif ccc == (SELECT, SELECT, SELECT):
        row.append("x")
      elif ccc == (TARGET, TARGET, TARGET):
        row.append("@")
      elif ccc == (GBOARD, CCHECK, CCHECK):
        row.append("c")
      elif ccc == (GBOARD, CCHECK, RCHECK):
        row.append("C")
      elif ccc == (GBOARD, RCHECK, RCHECK):
        row.append("r")
      elif ccc == (GBOARD, RCHECK, CCHECK):
        row.append("R")
      elif ccc == (SELECT, CCHECK, CCHECK) or ccc == (TARGET, CCHECK, CCHECK):
        row.append("x")
      elif ccc == (SELECT, CCHECK, RCHECK) or ccc == (TARGET, CCHECK, RCHECK):
        row.append("X")
      elif ccc == (SELECT, RCHECK, RCHECK) or ccc == (TARGET, RCHECK, RCHECK):
        row.append("e")
      elif ccc == (SELECT, RCHECK, CCHECK) or ccc == (TARGET, RCHECK, CCHECK):
        row.append("E")
      else:
        assert False, ccc
    result.append("".join(row))
  result.append("--------")
  return "\n".join(result)

async def Keys(dut, control1, control2=""):
  keys = ["b", "y", "s", "S", "u", "d", "l", "r", "a", "x", "L", "R"]
  dut.ui_in.value = 0 # latch off
  for c in [control2, control1]:
    for key in keys:
      v = int(key in c) & 1
      dut.ui_in.value = (v << 6) # set data, clock low
      await ClockCycles(dut.clk, 4)
      dut.ui_in.value = (v << 6) | (1 << 5) # set data, clock high
      await ClockCycles(dut.clk, 4)
      dut.ui_in.value = (v << 6) # set data, clock low
      await ClockCycles(dut.clk, 4)
  dut.ui_in.value = (1 << 4) # latch on
  await ClockCycles(dut.clk, 4)
  dut.ui_in.value = 0 # latch off
  await ClockCycles(dut.clk, 4)

async def CheckBoard(dut, keys, expected):
  global frame
  await Keys(dut, keys)
  await Keys(dut, "")
  img = await ReadFrame(dut)
  Path("screenshots").mkdir(exist_ok=True)
  img.save("screenshots/board" + str(frame) + ".png")
  frame += 1
  board = DecodeBoard(img)
  print("MOVE: " + keys)
  print(board)
  assert board == expected, board

@cocotb.test()
async def test_project(dut):
  dut._log.info("Start")

  # Set the clock period to 25.175 MHz
  clock = Clock(dut.clk, 39722, unit="ps")
  cocotb.start_soon(clock.start())

  dut._log.info("Reset")
  dut.ena.value = 1
  dut.ui_in.value = 0
  dut.uio_in.value = 0
  dut.rst_n.value = 0
  await ClockCycles(dut.clk, 10)
  dut.rst_n.value = 1

  dut._log.info("Testing Checkers...")

  await CheckBoard(dut, "", """\
--------
.c.c.c.c
c.c.c.c.
.c.c.c.c
 . . . .
. . . . 
r.r.r.r.
.r.r.r.r
e.r.r.r.
--------""")
  await CheckBoard(dut, "r", """\
--------
.c.c.c.c
c.c.c.c.
.c.c.c.c
 . . . .
. . . . 
r.r.r.r.
.r.r.r.r
rxr.r.r.
--------""")
  await CheckBoard(dut, "u", """\
--------
.c.c.c.c
c.c.c.c.
.c.c.c.c
 . . . .
. . . . 
r.r.r.r.
.e.r.r.r
r.r.r.r.
--------""")
  await CheckBoard(dut, "u", """\
--------
.c.c.c.c
c.c.c.c.
.c.c.c.c
 . . . .
. . . . 
rxr.r.r.
.r.r.r.r
r.r.r.r.
--------""")
  await CheckBoard(dut, "r", """\
--------
.c.c.c.c
c.c.c.c.
.c.c.c.c
 . . . .
. . . . 
r.e.r.r.
.r.r.r.r
r.r.r.r.
--------""")
  await CheckBoard(dut, "s", """\
--------
.c.c.c.c
c.c.c.c.
.c.c.c.c
 . . . .
.@.@. . 
r.e.r.r.
.r.r.r.r
r.r.r.r.
--------""")
  await CheckBoard(dut, "u", """\
--------
.c.c.c.c
c.c.c.c.
.c.c.c.c
 . . . .
.@x@. . 
r.e.r.r.
.r.r.r.r
r.r.r.r.
--------""")
  await CheckBoard(dut, "l", """\
--------
.c.c.c.c
c.c.c.c.
.c.c.c.c
 . . . .
.x.@. . 
r.e.r.r.
.r.r.r.r
r.r.r.r.
--------""")
  await CheckBoard(dut, "s", """\
--------
.c.c.c.c
c.c.c.c.
.c.c.c.c
 . . . .
.e. . . 
r. .r.r.
.r.r.r.r
r.r.r.r.
--------""")

  dut._log.info("Testing Complete")
