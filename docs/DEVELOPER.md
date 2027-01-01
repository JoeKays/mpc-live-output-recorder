# For developers

How the add-in sees the sound, and how a controller script reads the levels from it.

## How it works

The MPC owns its ALSA PCM device exclusively, so no outside process can see the
samples. This library runs inside the MPC app and wraps `open*/close/ioctl`:
it recognizes the `/dev/snd/pcm*` playback fd, reads the negotiated
`SNDRV_PCM_IOCTL_HW_PARAMS` (channels, rate, format) and computes per-channel
peak/RMS for every `SNDRV_PCM_IOCTL_WRITEI_FRAMES` audio block, in C, on the
audio thread. Whatever the app uses (libasound dynamic or static, or tinyALSA),
playback funnels through that one kernel ioctl. Zero Lua calls per audio block;
the script polls once per tick.

From a device script (the MPC does not export the Lua C API, so the
arguments come back through their own slots, the same way as in the
[Live Library](https://github.com/JoeKays/mpc-live-library); wrap the loadlib in `pcall`):

```lua
local get = package.loadlib("/data/mpc-addins/live-output-recorder/live-output-recorder.so", "oxie16_getLevels")
local info = package.loadlib("/data/mpc-addins/live-output-recorder/live-output-recorder.so", "oxie16_meter_info")

local pl, pr, rl, rr, blocks = get(0, 0, 0, 0, 0)   -- floats; 0 int literals are fine too
local ch, fmt, rate, iblocks = info(0, 0, 0, 0)
```

`pl == 1.0` means 0 dBFS (may exceed 1.0). Ballistics (attack/hold/release)
belong in the script; this returns raw per-block values. If `blocks` stays 0
while audio plays, the app transfers via mmap and this tap needs a follow-up
version.

For all outputs at once:

```lua
local getpairs = package.loadlib("/data/mpc-addins/live-output-recorder/live-output-recorder.so", "oxie16_getPairs")
local t = { getpairs(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0) }   -- 16 int slots
-- t[1]..t[15] = pairs 0..14, t[16] = blocks
```

`p0..p14` are the 15 device channel pairs (pair p = channels 2p/2p+1; pair
0 = Out 1/2 = the main path, pair 1 = Out 3/4, ...), each the max of the
pair's two channels scaled ×1e6 (so 1000000 = 0 dBFS); slot 15 is the
running block counter (freshness check / stall detection). Peak/RMS of the
main pair stay available through `oxie16_getLevels`.

Coexists with other add-ins (sidekick wraps `read/write/poll/ppoll/epoll_ctl`;
this wraps `ioctl` and, for the button, `snd_rawmidi_open/close/read/write`; all of it goes on through `RTLD_NEXT`).

## Look first

`docs/probe.sh` only reads. It shows on the MPC whether the app holds a sound device, which sound library it uses and the format of the stream:
`ssh root@<mpc> sh -s < docs/probe.sh`. Useful for another model or a new MPC OS.
