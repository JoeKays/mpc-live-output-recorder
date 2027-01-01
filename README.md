# Live Output Recorder

An add-in for Akai MPCs that records the outputs **live, whether the MPC plays or is stopped**: one FLAC file (24 bit) per stereo pair, after the faders.

Out 1/2 always gets a file. Every other output gets one as soon as something plays on it, with silence in front, so all files start
together and have the same length. An output that stays silent gets none. The files are named like the outputs on the
MPC: `out1-2`, `out3-4` and so on for the jacks, `usb1-2` to `usb23-24` for the USB outputs. Single outputs like `Out 3` are one side of their pair.

## How to use it

**Hold Shift and press Rec to Arrange** to start, the same again to stop.
While it records the light of the button blinks, bright while Rec to Arrange is on and dimmed while it is off. If it cannot start, the
light flickers for a second. Without Shift the button does what it always did. The files are in `MPC Documents/Recordings` on the internal drive.

The Live Web Mixer and the OXI E16 script of [mpc-oxi-e16](https://github.com/JoeKays/mpc-oxi-e16) can start it too and show the levels of the
outputs from it. To record single tracks, see [Live Track Recorder](https://github.com/JoeKays/mpc-live-track-recorder).

## Works together with

This is one of seven projects for the MPC. Take only what you need, they find each other. All are in the [Open MPC catalog](https://open-mpc.github.io/).

| Project | What it does | Needs |
| --- | --- | --- |
| [Live Track Recorder](https://github.com/JoeKays/mpc-live-track-recorder) | an insert that records tracks live, one file each | - |
| **Live Output Recorder** (this one) | records the outputs live, and gives mixer and E16 their meters | - |
| [Live Web Mixer](https://github.com/JoeKays/mpc-live-web-mixer) | mixer and clips of the MPC in a browser | Live Library, Live Web Server |
| [OXI E16 for MPC](https://github.com/JoeKays/mpc-oxi-e16) | the OXI E16 as a controller for mixer and Q-Links | Live Library |
| [Live Web E16](https://github.com/JoeKays/mpc-live-web-e16) | the layout editor for the OXI E16, in a browser | Live Web Server |
| [Live Library](https://github.com/JoeKays/mpc-live-library) | what the script API of the MPC does not offer, for scripts | - |
| [Live Web Server](https://github.com/JoeKays/mpc-live-web-server) | one web server for the pages of all of them | - |

## What you need

- An MPC with 64-bit software (Gen2). It is tested on the **MPC Live III with MPC OS 3.11** only.
- The button is known on the Live III, and on the XL, where nobody has tried it yet. For another model or another button, write its note
  number, for example `0x20`, into the file `/data/mpc-addins/live-output-recorder/button` and restart the MPC. `off` in that file
  leaves all buttons alone.
- The function that Shift + Rec to Arrange has in a remap add-in is not reached while the recorder uses it.

## Install

With [OpenMPC](https://open-mpc.github.io), or by hand with the `INSTALL.md` in the zip. **It runs as root inside the MPC app, like every add-in, and installing
it restarts the MPC: save your project first.**
On the Live III add-ins are gone after a reboot. To have them loaded at every start, open **PATCHES** in the Plugin Manager once and apply
**MPC Add-Ins patch: restore addins after a reboot**. The MPC then restarts itself one time after switching on. The patch comes from OpenMPC,
which lists it for MPC OS 3.10.

Up to v1.9.3 of mpc-oxi-e16 it was called OXIE16 Meter. Remove that first: `sh /data/mpc-addins/oxie16-meter/uninstall.sh`.

## How it works

The library sits between the MPC app and the system: it sees every block of audio on its way to the sound card, and the buttons on their
way to the MPC. Everything is passed on, so other add-ins keep working. The audio thread only copies samples, files are written by a thread of
its own. It uses no network. The levels for scripts: see the comment at the top of `meter.c`.

## Build

`make host-test` for the tests, `sh package.sh <version>` for the zip (needs docker). The zips of the releases are built by GitHub Actions, and
`gh attestation verify <zip> --repo JoeKays/mpc-live-output-recorder` shows from which source.

MIT license.

## Not from Akai

No software or firmware of Akai Professional or inMusic is in this repository. This project is not connected with Akai Professional or inMusic and not
endorsed by them. Akai Professional and MPC are trademarks of inMusic Brands, Inc.
