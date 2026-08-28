/**
* @par Copyright (C): 2010-2019, Shenzhen Yahboom Tech
* @file         master_system_control.c
* @author       Danny
* @version      V1.0
* @date         2017.08.16
* @brief        上位机控制智能小车实验
* @details
* @par History  见如下说明
*
*/
#include "STC12C5A60S2.H"
#include <stdio.h>
#include <intrins.h> //	包含nop等系统函数
#include <string.h>
#include <stdlib.h>

#include "bsp.h"
#include "protocol.h"
#include "uart.h"
#include "colorled.h"

//定义舵机引脚
sbit ServoPin=P0^5;

//超声波引脚定义
sbit EchoPin=P3^6;
sbit TrigPin=P3^7;

//按键引脚定义
sbit key = P2^7; 

/*计时变量*/
unsigned int time = 20000;
unsigned int serialcount = 30;
//RGB三色灯引脚定义
sbit LED_B = P4^4;
sbit LED_G = P4^5;
sbit LED_R = P4^6;

 
//char g_CarState = enSTOP;              //1前2后3左4右0停止

/**
* Function       main
* @author        Danny
* @date          2017.08.16
* @brief         对串口发送过来的数据解析，并执行相应的指令
* @param[in]     void
* @retval        void
* @par History   无
*/
void main()
{
	NewLineReceived = 0;

		//设置P4口作为普通的IO口使用
   	P4SW |= (1<<4);
   	P4SW |= (1<<5);
   	P4SW |= (1<<6);

	//设置led为强推免输出
	P4M1 &= ~(1<<4); 
	P4M1 &= ~(1<<5);
	P4M1 &= ~(1<<6);

   	P4M0 |= (1<<4);
   	P4M0 |= (1<<5);
   	P4M0 |= (1<<6);
	//初始化led为低电平
	color_led_pwm(0, 0, 0);
	
	/*硬件设备初始化*/
	bsp_init();	
    uart_send_string("Init OK!");
	   
   	while(1)
	{ 
		if(NewLineReceived == 1)
		{
			serial_data_parse(); //调用串口解析函数
			NewLineReceived = 0;
		}
	}
}
