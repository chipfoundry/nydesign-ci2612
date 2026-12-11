<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

The 2-Digit Keypad Adding Calculator lets you press numbers from 1 to 8 and keeps a running decimal sum from 00 to 99. Each button connects directly to inputs 0 through 7, and everything else is built inside the chip: a BCD encoder, a rising edge detector so each press only adds once, a 4-bit adder with decimal correction for the ones digit, a mod-10 counter for the tens digit, and two 7-segment decoders. The chip drives the ones 7-segment display directly on outputs 0 through 6 and the tens 7-segment display directly on bidirectional pins 0 through 6.

## How to test

Run the clock at 100 Hz and press the red CLR button to reset the display to 00. Press any number button from 1 to 8 to add it to the total on the two 7-segment displays. For example, pressing 7, then 8, then 6 should show 07, 15, and 21. Press CLR at any time to go back to 00.

## External hardware

8 keypad buttons (1 through 8) and 1 CLR reset button

2 common-cathode 7-segment displays (for the tens and ones digits)

Pull-up resistors and wires for connecting the buttons and displays

All calculator and display decoder logic is printed on the chip
