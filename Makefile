MCU     = atmega328p
F_CPU   = 16000000UL
PORT    = /dev/ttyACM0
BAUD    = 115200
TARGET  = blink

all: $(TARGET).hex

$(TARGET).o: $(TARGET).c
	avr-gcc -Os -DF_CPU=$(F_CPU) -mmcu=$(MCU) -c -o $@ $<

$(TARGET).elf: $(TARGET).o
	avr-gcc -mmcu=$(MCU) -o $@ $<

$(TARGET).hex: $(TARGET).elf
	avr-objcopy -O ihex -R .eeprom $< $@

flash: $(TARGET).hex
	avrdude -F -V -c arduino -p $(MCU) -P $(PORT) -b $(BAUD) -U flash:w:$<

clean:
	rm -f *.o *.elf *.hex

.PHONY: all flash clean
