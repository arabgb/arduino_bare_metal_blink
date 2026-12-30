# Bare-Metal Arduino Uno Blink

Blink the onboard LED (pin 13 / PB5) on an Arduino Uno R3 **without** the Arduino IDE,
Arduino libraries, or the Arduino core. Pure AVR bare-metal C, compiled with `avr-gcc`
and flashed with `avrdude`.

This is a learning project: the smallest possible "hello world" for AVR microcontrollers.

## Hardware

- Arduino Uno R3 (ATmega328P, 16 MHz crystal)
- USB cable
- Linux host (tested on Linux Mint 27)

## Prerequisites

Install the AVR toolchain:

```bash
sudo apt update
sudo apt install gcc-avr avr-libc avrdude make
```

Grant yourself serial port access (required once):

```bash
sudo usermod -aG dialout $USER
```

**Log out and back in** (or reboot) for the group change to take effect.

## Project Structure

```
.
├── blink.c      # Bare-metal source
├── Makefile     # Build and flash targets
└── README.md
```

## The Code

`blink.c` talks directly to the ATmega328P registers:

```c
#include <avr/io.h>
#include <util/delay.h>

int main(void)
{
    // Set PB5 (Arduino pin 13) as output
    DDRB |= (1 << DDB5);

    while (1) {
        PORTB |= (1 << PORTB5);   // LED on
        _delay_ms(500);
        PORTB &= ~(1 << PORTB5);  // LED off
        _delay_ms(500);
    }
}
```

- `DDRB` — data direction register for port B (1 = output)
- `PORTB` — output level register for port B
- `_delay_ms()` — busy-wait delay calibrated by `F_CPU`

No `setup()`, no `loop()`, no `digitalWrite()`. Just registers.

## Build and Flash

Compile:

```bash
make
```

This produces `blink.o`, `blink.elf`, and `blink.hex`.

Flash to the board:

```bash
make flash
```

If your board appears on a different serial device, edit `PORT` at the top of the
`Makefile` (check with `ls /dev/ttyACM*`).

Clean build artifacts:

```bash
make clean
```

## Makefile Targets

| Target | Action |
|--------|--------|
| `make` | Compile and generate `blink.hex` |
| `make flash` | Build if needed and flash via `avrdude` |
| `make clean` | Remove `.o`, `.elf`, `.hex` |

## Why Bare Metal?

Compared to the standard Arduino `Blink` sketch:

| Metric | Arduino `digitalWrite()` | This bare-metal version |
|--------|--------------------------|-------------------------|
| Flash size | ~924 bytes | ~176 bytes |
| GPIO toggle time | ~3–5 µs | ~0.125 µs |

The Arduino core adds pin validation, port lookup, and timer-conflict handling.
Direct register access skips all of that. For a blink this is overkill, but it is
the foundation for timing-critical or resource-constrained work.

## Notes

- The Makefile recipe lines **must be indented with a Tab**, not spaces.
- `avrdude -F` suppresses signature mismatch errors. It is harmless here because
  the signature matched, but you can drop `-F` for stricter verification.
- Flashing erases the chip by default. Add `-D` to `avrdude` if you want to
  preserve EEPROM between flashes.

## License

MIT — do whatever you want with it.
