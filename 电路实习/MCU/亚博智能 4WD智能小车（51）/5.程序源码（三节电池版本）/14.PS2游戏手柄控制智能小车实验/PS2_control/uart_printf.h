#ifndef UART_PRINTF
#define UART_PRINTF

#define uchar unsigned char
void UART_Init(uchar RELOAD,bit doubledBaud,bit timeMod);
void uart_sendbyte(uchar *send_dat);
void UartInit(void);

#endif

