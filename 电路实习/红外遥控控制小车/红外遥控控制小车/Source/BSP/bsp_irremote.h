/**
* @par Copyright (C): 2010-2019, Shenzhen Yahboom Tech
* @file         bsp_timer.h	
* @author       liusen
* @version      V1.0
* @date         2017.07.17
* @brief        定时器初始化
* @details      
* @par History  见如下说明
*                 
* version:		liusen_20170717
*/

#ifndef __BSP_IRREMOTE_H__
#define __BSP_IRREMOTE_H__
#include "sys.h"   

#define RDATA 	PAin(1)	 	//红外数据输入脚

//红外遥控识别码(ID),每款遥控器的该值基本都不一样,但也有一样的.
//我们选用的遥控器识别码为0
#define REMOTE_ID 0x00      		   

extern u8 RmtCnt;					//按键按下的次数

void TIM2_IRRemote_Init(void);    	//红外传感器接收头引脚初始化
int Remote_Scan(void);	 	   		//扫描按键

   
#endif

