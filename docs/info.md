## How it works

This tile multiplies two 2×2 matrices. Each element is a byte. Each of four processing elements accumulates the two products for one output, retaining the low eight bits of the sum. MMAlpha schedules the row and column broadcasts. Each processing element has a five-stage HAriCo multiplier and a one-cycle accumulator feedback path.

The interface accepts one byte per rising edge when READY (UIO6) and WRITE (UIO0) are both high. Drive the byte on UI7…UI0. In one-based matrix indices, the eight bytes are A11, A21, B11, B12, A12, A22, B21, B22. The first four bytes feed the first outer product. The last four feed the second.

After the eighth write, READY goes low for seven clocks. Writes during this interval are ignored. On the seventh rising edge after the final write, VALID (UIO7) and READY both go high. UIO2…UIO1 select the result on UO7…UO0. Selectors 0, 1, 2, 3 read C11, C12, C21, C22 respectively. Selection is combinational. All four bytes remain available until the next accepted write or synchronous reset. UO reads zero while VALID is low.

## How to test

1. Select the project and stop the automatic clock. Set the host bidirectional output-enable mask to 0x07. The host drives UIO0…UIO2 and reads UIO6 and UIO7. Leave UIO3…UIO5 as inputs on the host.
2. Hold reset low with WRITE low for at least one rising edge, then release it. Read READY high, VALID low and UO equal to zero.
3. Write the decimal bytes 1, 3, 5, 6, 2, 4, 7, 8. Hold each byte stable through one rising edge with WRITE high. To pause between bytes, lower WRITE.
4. Lower WRITE and pulse seven clocks. With READY and VALID both high, select 0, 1, 2, 3 in turn and read the decimal values 19, 22, 43, 50.
5. Write eight bytes of 255 and repeat. Each output should be 2 because (255 × 255 + 255 × 255) modulo 256 equals 2.

A clock edge with reset asserted or tile enable low discards a partial frame or result. Apply a clocked reset after selecting the project on a demo board. During reset or deselection the chip releases its bidirectional pins.

## External hardware

A Tiny Tapeout demo board with the matching SKY130 chip and its normal USB connection is sufficient. Turn off the input DIP switches before using the onboard microcontroller to drive the input byte.
