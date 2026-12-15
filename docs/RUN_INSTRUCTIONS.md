# Zybo Z7-10 Run Instructions

## Requirements

- Digilent Zybo Z7-10 board
- Vivado and Vitis 2023.1
- USB cable for board power, JTAG, and UART
- Headphones or a powered speaker connected to the Zybo audio output

## Select a Matching Project Version

This repository contains two project variants. Use the Vivado hardware handoff and Vitis workspace from the same row.

| Variant | Vivado hardware handoff (XSA) | Vitis workspace |
|---|---|---|
| Initial demo | `step_sequencer/step_sequencer/step_sequencer_bd_wrapper.xsa` | `vitis_workspace/` |
| Audio-clear build | `step_sequencer/step_sequencer_audio_clear/step_sequencer_audio_clear.xsa` | `vitis_workspace_audio_clear/` |

The initial Vitis workspace was kept as the original demo. The audio-clear workspace is a separate build.

## Build the Hardware

1. Open `step_sequencer/step_sequencer.xpr` in Vivado.
2. If Vivado cannot find the custom IP, add the repository’s `ip_repo/` directory under **Project Settings → IP → Repository**, then refresh the IP catalog.
3. Validate the block design and run synthesis and implementation.
4. Generate the bitstream and export the hardware platform as an XSA with the bitstream included.

If using an existing XSA from the table above, confirm it matches the Vitis workspace you plan to run.

## Build and Run the Software

1. Open Vitis and select the matching workspace listed above.
2. Build the `step_sequencer_app` application and its platform.
3. Connect the Zybo Z7-10 to the computer and power it on.
4. Program the FPGA with the matching bitstream.
5. Open the Vitis serial terminal and select the COM port assigned to the Zybo. Use the UART baud rate configured in the Vitis platform BSP.
6. Run `step_sequencer_app` on the board and follow the serial-terminal menu prompts.

## Audio and Demo Configuration

The Vitis application configures the Zybo’s SSM2603 audio codec. Connect headphones or a powered speaker to the board’s audio output to hear playback.

The initial demo configuration used 120 BPM, volume 255, and pattern `0x2D2D`. The application reported codec initialization success and that the sequencer was running. The serial menu provides controls for tempo, volume, pattern, preset, and playback.

## Troubleshooting

- If the serial terminal is blank, verify the selected COM port and that its baud rate matches the Vitis platform BSP.
- If Vivado reports a missing custom IP, add `ip_repo/` as described above and refresh the catalog.
- If audio is not heard, confirm the board is programmed with the bitstream matching the selected Vitis workspace and that the speaker or headphones are connected to the Zybo audio output.
