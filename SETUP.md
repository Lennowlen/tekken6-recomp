# Tekken 6 on Android — setup guide

This is the install and import guide for the Android build of Tekken 6 Recomp.
It is written for a phone or tablet, not for a computer.

The game data is **not** distributed. You need your own copy of the Xbox 360
disc, as an ISO file.

## What you need

| | |
|---|---|
| Device | ARM64 phone or tablet, Android 8.0 or newer |
| Free space | about 16 GB **during** import; roughly 8 GB after |
| Game | Xbox 360 **Tekken 6**, USA or Europe, **Rev 1** (v0.0.0.1 also tested) |
| GPU | Adreno 710 / Snapdragon 8 Gen 1 class or better for full speed |

Below that GPU class the game runs, but not at a steady frame rate. A MediaTek
G85 or a Snapdragon 720G is not enough.

## Install

1. Copy the APK to the device and open it. Allow installation from that source
   if Android asks.
2. Open **Tekken 6**.

## Import your ISO

The disc image is converted on the device, so the ISO has to be reachable from
the phone:

1. Copy your `.iso` into internal storage — for example `Download/`.
   Do not put it in `Android/data`, and do not use the system root.
2. In the app, tap **Import ISO** and pick the file.
3. Wait. Extraction takes a few minutes and uses about 16 GB at its peak.
   The ISO copy the app made is deleted when extraction finishes.
4. Choose a 3D resolution:
   - **Low, 640x360** — the default, and the right first choice
   - **Medium, 768x432**
   - **High, 1024x576** — the original internal resolution
5. Tap **Play**.

The first launch shows nothing for a while: shaders are being prepared. Give it
a minute before deciding it has hung.

## Playing

The on-screen pad is the full Xbox layout: D-pad, both sticks, A/B/X/Y, LB/RB,
LT/RT, View/Guide/Menu. It is multi-touch, so holding a direction while
pressing an attack button works. A Bluetooth gamepad works at the same time.

In a fight, the face buttons are left punch, right punch, left kick and right
kick.

The frame-rate meter is on by default because a phone has no F3 key. Tap the
menu button on the pad to hide it.

## When something goes wrong

- **Black screen for more than two minutes on first launch.** It may still be
  compiling shaders. If it stays black, open the log.
- **Import fails.** Check the ISO is the Xbox 360 release, USA/Europe Rev 1,
  and that there is 16 GB free.
- **Share a log.** The launcher has **Export Log**, which shares the latest log
  through Android's share sheet. That file is what a bug report needs.

Saves, shader caches and logs live in the app's own data directory, so
uninstalling the app deletes them. Back up a save you care about before
reinstalling.
