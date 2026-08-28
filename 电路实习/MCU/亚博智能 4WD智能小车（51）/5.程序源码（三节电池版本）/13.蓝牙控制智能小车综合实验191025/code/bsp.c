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
	timer0_init();
    timer1_init();
    Serial_Init();
   	ColorLED_Init();

}