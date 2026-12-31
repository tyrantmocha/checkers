![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg) ![](../../workflows/fpga/badge.svg)

# Checkers!

A Verilog implementation of two-player checkers with single-controller gamepad input and VGA output!
You'll have to connect the chip to a [Tiny VGA Pmod](https://store.tinytapeout.com/products/Tiny-VGA-Pmod-p678647356) and a [Gamepad Pmod](https://store.tinytapeout.com/products/Gamepad-Pmod-p741891425) to play.

- [Read the documentation](docs/info.md)

## Gameplay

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

## What is Tiny Tapeout?

Tiny Tapeout is an educational project that aims to make it easier and cheaper than ever to get your digital and analog designs manufactured on a real chip.

To learn more and get started, visit https://tinytapeout.com.

## Set up your Verilog project

1. Add your Verilog files to the `src` folder.
2. Edit the [info.yaml](info.yaml) and update information about your project, paying special attention to the `source_files` and `top_module` properties. If you are upgrading an existing Tiny Tapeout project, check out our [online info.yaml migration tool](https://tinytapeout.github.io/tt-yaml-upgrade-tool/).
3. Edit [docs/info.md](docs/info.md) and add a description of your project.
4. Adapt the testbench to your design. See [test/README.md](test/README.md) for more information.

The GitHub action will automatically build the ASIC files using [LibreLane](https://www.zerotoasiccourse.com/terminology/librelane/).

## Enable GitHub actions to build the results page

- [Enabling GitHub Pages](https://tinytapeout.com/faq/#my-github-action-is-failing-on-the-pages-part)

## Resources

- [FAQ](https://tinytapeout.com/faq/)
- [Digital design lessons](https://tinytapeout.com/digital_design/)
- [Learn how semiconductors work](https://tinytapeout.com/siliwiz/)
- [Join the community](https://tinytapeout.com/discord)
- [Build your design locally](https://www.tinytapeout.com/guides/local-hardening/)

## What next?

- [Submit your design to the next shuttle](https://app.tinytapeout.com/).
- Edit [this README](README.md) and explain your design, how it works, and how to test it.
- Share your project on your social network of choice:
  - LinkedIn [#tinytapeout](https://www.linkedin.com/search/results/content/?keywords=%23tinytapeout) [@TinyTapeout](https://www.linkedin.com/company/100708654/)
  - Mastodon [#tinytapeout](https://chaos.social/tags/tinytapeout) [@matthewvenn](https://chaos.social/@matthewvenn)
  - X (formerly Twitter) [#tinytapeout](https://twitter.com/hashtag/tinytapeout) [@tinytapeout](https://twitter.com/tinytapeout)
  - Bluesky [@tinytapeout.com](https://bsky.app/profile/tinytapeout.com)
