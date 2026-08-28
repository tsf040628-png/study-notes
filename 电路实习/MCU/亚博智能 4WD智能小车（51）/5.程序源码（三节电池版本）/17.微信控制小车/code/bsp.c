/**
* @par Copyright (C): 2010-2019, Shenzhen Yahboom Tech
* @file         bsp.c
* @author       liusen
* @version      V1.0
* @date         2017.10.18
* @brief        硬件设备初始化源文件
* @details      
* @par History  见如下说明
*                 
* version:	liusen_20170717
*/
#include "bsp.h"
#include "uart.h"
#include "STC12C5A60S2.H"
#include "colorled.h"
#include "timer.h"

/**
* Function       bsp_init
* @author        liusen
* @date          2017.08.16
* @brief         对串口发送过来的数据解析，并执行相应的指令
* @param[in]     void
* @retval        void
* @par History   无
*/
void bsp_init(void)
{
    //用于电机控速，舵机控制角度，以及pwm控制led
	timer0_init();
	//用于超声波高电平计时
    timer1_init();
	//独立的波特率发生器
    Serial_Init();
	//RGB三色灯初始化
   	ColorLED_Init();

}