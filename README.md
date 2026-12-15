# ECE 520 Final Project: Step Sequencer and Beat Maker

## Project Overview

The Step Sequencer and Beat Maker is a hardware/software co-design project for the Digilent Zybo Z7-10, which uses a Xilinx Zynq-7000 SoC. It creates programmable eight-step drum patterns using kick, snare, hi-hat, and silence events.

The project combines custom audio hardware in the Zynq programmable logic (PL) with a Vitis C application running on the ARM processing system (PS). The application provides serial-terminal controls for tempo, volume, pattern, preset, and playback.

## System Architecture

- **Processing system and software:** The Vitis application configures and controls the sequencer.
- **Programmable logic:** Custom AXI audio IP provides step timing, pattern playback, and sound generation.
- **PS-to-PL control:** AXI4-Lite connects the software running on the ARM processor to the custom hardware.
- **Audio:** The Zynq configures the Zybo’s SSM2603 audio codec over I2C. Audio data is sent over I2S to the codec and out through the board’s audio output.

## Features

- Eight programmable steps
- Kick, snare, hi-hat, and silence events
- Tempo range of 60–180 BPM
- Start, stop, and reset controls
- Vitis serial-terminal controls for pattern, tempo, preset, volume, and playback

The initial Vitis demo configured the codec, set the tempo to 120 BPM and volume to 255, loaded pattern `0x2D2D`, and started playback. The terminal reported codec initialization success and that the sequencer was running.

## Repository Contents

- `ip_repo/` — custom IP source files
- `step_sequencer/` — Vivado project and hardware design files
- `vitis_workspace/` — initial Vitis application workspace
- `vitis_workspace_audio_clear/` — separate workspace for the audio-clear build
- `docs/RUN_INSTRUCTIONS.md` — board setup and run instructions
- `demo/Step_Sequencer_Demo.mov` — project demonstration video

## Build and Run

See [Board Run Instructions](docs/RUN_INSTRUCTIONS.md) for how to build the Vivado and Vitis projects, program the Zybo Z7-10, connect the audio output, and operate the sequencer.

## Demonstration

The demonstration video will be stored at `demo/Step_Sequencer_Demo.mov`.

## References

- ECE 520/L, *Final Project Guidelines*, Fall 2026.
- Digilent, [Zybo Z7 Board Reference Manual](https://digilent.com/reference/_media/reference/programmable-logic/zybo-z7/zybo-z7_rm.pdf).
- AMD, [Zynq-7000 SoC Technical Reference Manual, UG585](https://docs.amd.com/r/en-US/ug585-zynq-7000-SoC-TRM).
- AMD, [Vivado Design Suite: AXI Reference Guide, UG1037](https://docs.amd.com/v/u/en-US/ug1037-vivado-axi-reference-guide).
- Analog Devices, [SSM2603 Data Sheet](https://www.analog.com/media/en/technical-documentation/data-sheets/SSM2603.pdf).

