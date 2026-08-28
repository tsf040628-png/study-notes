/**
* @par Copyright (C): 2010-2019, Shenzhen Yahboom Tech
* @file         uart.c
* @author       liusen
* @version      V1.0
* @date         2017.10.18
* @brief        串口驱动接收源代码
* @details      
* @par History  见如下说明
*                 
* version:	liusen_20170717
*/
#include "uart.h"
#include "STC12C5A60S2.H"
#include <stdio.h>
#include <intrins.h> //	包含nop等系统函数
#include <string.h>
#include <stdlib.h>
#include "motor.h"
#include "colorled.h"
#include "csb.h"
#include "sensor_test.h"

/*灭火电机引脚设置*/
sbit OutfirePin = P0^0;

//蜂鸣器引脚定义
sbit buzzer = P2^7;

//定义RGB七彩灯引脚
sbit LED_R = P4^6;	//LED_R接在STC12C5A60S2的EA（P4^6）管脚
sbit LED_G = P4^5;  //LED_G接在STC12C5A60S2的ALE（P4^5）管脚
sbit LED_B = P4^4;	//LED_B接在STC12C5A60S2的PSEN（P4^4）管脚

bit NewLineReceived = 0; //串口接收完成标志位
bit StartBit  = 0;       //协议开始标志
int g_num=0;
int g_packnum=0;
char InputString[50] = {0};  //用来储存接收到的内容
char ReturnTemp[50] = {0};   //存储返回值


/*小车运行状态枚举*/
enum {
  enSTOP = 0,
  enRUN,
  enBACK,
  enLEFT,
  enRIGHT,
  enTLEFT,
  enTRIGHT
}enCarState;

//小车运动状态宏定义
#define 	run_car     '1'//按键前
#define 	back_car    '2'//按键后
#define 	left_car    '3'//按键左
#define 	right_car   '4'//按键右
#define 	stop_car    '0'//按键停

//初始化小车的运行状态为停止
int g_CarState = enSTOP; //  1前2后3左4右0停止

/**
* Function       whistle
* @author        Danny
* @date          2017.08.16
* @brief         小车鸣笛
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void whistle()
{
	buzzer=0;	  //发声音
	delay(100);	  //延时100ms
	buzzer=1;	  //不发声音
	delay(1);	  //延时1ms

	buzzer=0;
	delay(200);
	buzzer=1;
	delay(2);
	return;
}

/**
* Function       serial_data_parse
* @author        Danny
* @date          2017.08.16
* @brief         串口数据解析并指定相应的动作
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void serial_data_parse()
{
     float distance;
	 char *p= ReturnTemp;
	 char str[10];
	 memset(ReturnTemp,0,sizeof(ReturnTemp));
	 memset(str, 0x00, 10);

	//解析上位机发来的小车运动的指令
	//如：$0,0,0,0,0,0,0,0,0,0,0,0,0#代表小车停止
	switch (InputString[1])
     {
        case run_car:   g_CarState = enRUN;  break;
        case back_car:  g_CarState = enBACK;  break;
        case left_car:  g_CarState = enLEFT;  break;
        case right_car: g_CarState = enRIGHT;  break;
        case stop_car:  g_CarState = enSTOP;  break;
        default: g_CarState = enSTOP; break;
     }
    //小车原地左旋右旋判断
    if (InputString[3] == '1')      //小车原地左旋
    {
      g_CarState = enTLEFT;
    }
    else if (InputString[3] == '2') //小车原地右旋
    {
      g_CarState = enTRIGHT;
    }
	else
	{
	  g_CarState = enSTOP;
	}
	
	//小车鸣笛判断
    if (InputString[5] == '1')     //鸣笛
    {
      whistle();
    }

    //小车加减速判断
    if (InputString[7] == '1')     //加速，每次加50
    {
      CarSpeedControl += 50;
      if (CarSpeedControl > 255)
      {
        CarSpeedControl = 255;
      }
    }
    if (InputString[9] == '1')    //减速，每次减50
    {
      CarSpeedControl -= 50;
      if (CarSpeedControl < 50)
      {
        CarSpeedControl = 50;
      }
    }
	//舵机左旋右旋判断
    if (InputString[11] == '1') //舵机旋转到180度
    {
      servo_appointed_detection(180);
    }
    if (InputString[13] == '1') //舵机旋转到0度
    {
      servo_appointed_detection(0);
    }
	
	//点灯判断
    if (InputString[17] == '1')//七彩灯亮白色
    {
      color_led_pwm(255, 255, 255);
    }
    if (InputString[17] == '2')//七彩灯亮红色
    {
      color_led_pwm(255, 0, 0);
    }
    if (InputString[17] == '3')//七彩灯亮绿灯
    {
      color_led_pwm(0, 255, 0);
    }
    if (InputString[17] == '4') //七彩灯亮蓝灯
    {
      color_led_pwm(0, 0, 255);
    }
	if (InputString[17] == '5')//七彩灯青色灯
    {
      color_led_pwm(0, 255, 255);
    }
    if (InputString[17] == '6')//七彩灯品红灯
    {
      color_led_pwm(255, 0, 255);
    }
    if (InputString[17] == '7') //七彩灯黄色灯
    {
      color_led_pwm(255, 255, 0);
    }
	if (InputString[17] == '8') //七彩灯灭掉
    {
      color_led_pwm(0, 0, 0);
    }
	
	//灭火判断
    if (InputString[19] == '1')  //灭火
    {
      OutfirePin = ~OutfirePin;
    }

    //舵机归为判断
    if (InputString[21] == '1') //舵机旋转到90度
    {
      servo_appointed_detection(90);
    }
     //超声波
	 distance = measure_Distance();
     //利用sprintf函数将unsigned int类型的数据转换为字符数组
     sprintf(str, "%d", distance);

     strcat(p, "$0,0,0,0,0,0,0,0,0,0,0,");
     
     strcat(p, str);
	 strcat(p,"cm,8.4v#");
	 uart_send_string(ReturnTemp);

	 //根据小车状态做相应的动作
    switch (g_CarState)
    {
      case enSTOP: brake(); break;
      case enRUN: run(); break;
      case enLEFT: left(); break;
      case enRIGHT: right(); break;
      case enBACK: back(); break;
      case enTLEFT: spin_left(); break;
      case enTRIGHT: spin_right(); break;
      default: brake(); break;
    }
}

/**
* Function       uart_send_byte
* @author        Danny
* @date          2017.08.16
* @brief         串口发送一个字符
* @param[in]     data:字符
* @param[out]    void
* @retval        void
* @par History   无
*/
void uart_send_byte(unsigned char dat)
{
   SBUF = dat;	    //把数据放到SBUF中
   //TI：发送中断请求中断标志位，在方式0，当串行发送数据第8位结束时
   //由内部硬件自动置位，即TI=1，向主机请求中断，相应中断后TI必须用
   //软件清零，即TI=0.在其他方式中，则在停止位开始发送时由内部硬件置位，
   //即TI=1，响应中断后TI必须用软件清零。
   while(TI == 0);	//未发送完毕就等待
   TI=0;            //发送完毕后，要把TI重置0
}

/**
* Function       uart_send_string
* @author        Danny
* @date          2017.08.16
* @brief         串口发送一个字符串
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void uart_send_string(unsigned char *str)
{
	while(*str != '\0')
	{
	   uart_send_byte(*str);
	   str++;
	}
}
/**
* Function       Serial_Init
* @author        Danny
* @date          2017.08.16
* @brief         串口初始化函数
* @param         void
* @retval        void
* @par History   无
*/
void Serial_Init()
{
  	SCON=0x50; //[bit6:5]SM1 SM2 = 1 0;[bit4]REN=1
  	AUXR=0x11; //[bit4]BRTR=1,允许独立波特率发生器运行;[bit0]SIBRS=1,
               //独立波特率作为串口1的波特率发生器，此时定时器1释放
	BRT=0XFD;  //独特波特率发生器定时器（产生波特率9600）

  	ES=1;
  	EA=1;
}

/**
* Function       serial_IRQHandler
* @author        Danny
* @date          2017.08.16
* @brief         串口中断处理接收串口数据函数
* @param         void
* @retval        void
* @par History   无
*/
//UART1（串口1）中断向量地址 0023H， C语言编程：void UART_Routine(void) interrupt4;
void serial_IRQHandler(void) interrupt 4 using 1
{
  unsigned char date = 0;
  //RI：接收中断请求中断标志位。在方式0，当串行接收到第8位结束时由内部硬件自动置位
  //RI=1，向主机请求中断，响应中断后RI必须用软件清零，即RI=0.
  if(RI)
  {
    RI=0;
	//将接收的串口数据直接付给date去保存
	date=SBUF;
	if(date == '$')
	{
	  	StartBit = 1;
	  	g_num = 0;
	}
	if(StartBit == 1)
	{
		InputString[g_num]=date;
	}
	if(StartBit == 1 && date == '#')
	{
	  	NewLineReceived = 1;
	  	StartBit = 0;
	  	g_packnum = g_num;
	}
	g_num++;
	//如果数据包过大，接受错误，重新接收
	if(g_num >= 80)
	{
		g_num=0;
		StartBit=0;
		NewLineReceived=0;
	}
  }
}