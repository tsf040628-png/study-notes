
#include<stdio.h>
#include"uart_printf.h"
#include"STC12C5A60S2.H"

/*
void UartConfiguration()
{
    TMOD=0x20;      //设置计数器1的工作方式2
	TH1=0xfd;			//设置计数器1的初值，决定波特率
	TL1=0xfd;			//设置计数器1的初值，决定波特率
	PCON=0x00;      // 波特率倍增0x00不加倍	 0x80加倍
	SCON=0x50;		//设置工作方式1 开启接受允许
//	EA=1;		    //开启总中断
//	ES=1;			//开启串口接受中断
	TR1=1;			//计数器1开始运行
}
 */
/*
void UartInit(void)  
{
   AUXR &= 0xF7;  
   S2CON = 0x50;  
   AUXR &= 0xFB;  
   BRT = 0xFD;  //波特率9600
   AUXR |= 0x10; 
   IE2 = 0x01;
   ES=1;			//开启串口接受中断
}
*/
/*
void UART_Init(uchar RELOAD,bit doubledBaud,bit timeMod)
{
   SCON|=0X50;
   BRT=RELOAD;	//波特率
   if(timeMod==1)
   {
   	 AUXR|=0x15;
   }
	else
	{
	    AUXR|=0x15;
	 }
	if(	doubledBaud==1)
	{
	   PCON|=0x88;
	}
	 else
	 {
	   PCON&=0X7F;
	 }

     EA=1;
	 ES=1;
}
*/

void UartInit(void)        //9600bps@11.0592MHz
{
    PCON &= 0x7F;        //波特率不倍速
    SCON = 0x50;        //8位数据,可变波特率
    AUXR |= 0x04;        //独立波特率发生器时钟为Fosc,即1T
    BRT = 0xFD;            //设定独立波特率发生器重装值
    AUXR |= 0x01;        //串口1选择独立波特率发生器为波特率发生器
    AUXR |= 0x10;        //启动独立波特率发生器
    ES = 1;             //充许串口1中断
    EA=1;                 //开总中断
}



void uart_sendbyte(uchar *send_dat)
{
	while(1)
	{
		SBUF=*send_dat;
		while(!TI);
		TI = 0;                  //TI清零 
		send_dat++;
		if(*send_dat == '\0')
			break;  //在每个字符串的最后，会有一个'\0'   	
	}
	SBUF = '\r';
 	while(!TI);
	TI = 0;                  //TI清零 
	SBUF = '\n';
 	while(!TI);
	TI = 0;                  //TI清零 
}

/*
void UART1_Int(void) interrupt 4  
{  
    if (RI == 1)  
    {  
        RI = 0;  
        UART1_Recv_Val = SBUF;  
    }     
} 

*/














