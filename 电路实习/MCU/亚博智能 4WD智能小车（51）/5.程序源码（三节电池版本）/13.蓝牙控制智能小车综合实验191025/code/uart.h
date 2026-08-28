#ifndef __UART_H__
#define __UART_H__

/*串口长度变量*/


extern  int StringFind(const char *pSrc, const char *pDst, int v_iStartPos);
extern  void serial_data_parse();
extern  void serial_data_postback();
extern  void uart_send_byte(unsigned char dat);
extern  void uart_send_string(unsigned char *str);
extern  void Serial_Init();

extern bit NewLineReceived; 	//串口接收完成标志位
extern char InputString[50]; 	//串口接收数据
extern char ReturnTemp[50];   //存储返回值
extern unsigned char g_modeSelect;


#endif