/**
* @par Copyright (C): 2010-2019, Shenzhen Yahboom Tech
* @file         master_system_control.c
* @author       Danny
* @version      V1.0
* @date         2017.08.16
* @brief        蓝牙app控制智能小车实验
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
#include "mode.h"
#include "csb.h"

//定义舵机引脚
sbit ServoPin=P0^5;

//超声波引脚定义
sbit EchoPin=P3^6;
sbit TrigPin=P3^7;

//按键引脚定义
sbit key = P2^7; 

//计时变量
unsigned int time = 20000;
unsigned int serialcount = 100;
 
/*
//测试超声波距离显示
void test()
{
	while(1)
	{
		unsigned int distance1 = 0;
		char str[5] = {0};
		//超声波
  		distance1 = get_average_distance();

  		sprintf(str, "%d\n", distance1);
		uart_send_string(str);
	}
}
*/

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
	time = 20000;
	serialcount = 30;
	bsp_init();												  //硬件设备初始化	
    uart_send_string("Init OK!");
	color_led_pwm(0, 0, 0);
	   
   	while(1)
	{ 
		if(NewLineReceived == 1)
		{
			serial_data_parse();                       //调用串口解析函数
			NewLineReceived = 0;
		}

		// 切换不同功能模式, 功能模式显示
		switch (g_modeSelect)
		{
			case 1: break; 								//暂时保留
			case 2: app_LineWalking(); break; 			//巡线模式
			case 3: app_ultrasonic_mode(); break;  	    //超声波避障模式
			case 4: app_colorMode(); break;             //七彩颜色识别模式
			case 5: app_LightSeeking(); break;  		//寻光模式
			case 6: app_IRFollow(); break;  			//跟随模式
			default:break;
		}

		if(g_modeSelect == 0)
		{
			time--;
			if(time==0)
			{
				time=20000;
				serialcount--;
				if(serialcount == 0)
				{
					serial_data_postback();
					uart_send_string(ReturnTemp);
					time=20000;
					serialcount=30;
					//uart_send_string("$4WD,CSB120,PV8.3,GS214,LF1011,HW11,GM11#"); 
				}
			}	  	
		}	 
	}
}
