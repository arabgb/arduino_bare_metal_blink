#include <avr/io.h>
#include <util/delay.h>

int main(void) {
  // Set PB5 (Arduino pin 13) as output
  DDRB |= (1 << DDB5);

  while (1) {
    PORTB |= (1 << PORTB5); // PB5 high, LED on
    _delay_ms(3000);
    PORTB &= ~(1 << PORTB5); // PB5 low, LED off
    _delay_ms(3001);
  }
}
