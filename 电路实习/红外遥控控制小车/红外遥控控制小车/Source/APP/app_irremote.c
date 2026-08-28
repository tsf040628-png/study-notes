/**
* @par Copyright (C): 2010-2019, Shenzhen Yahboom Tech
* @file         app_irremote.c	
* @author       liusen
* @version      V1.0
* @date         2017.09.17
* @brief        红外遥控业务代码
* @details      
* @par History  见如下说明
*                 
* version:		liusen_20170919
*/

#include "app_irremote.h"
#include "bsp.h"
#include "bsp_irremote.h"
#include "app_buzzer.h"
#include "bsp_servo.h"
#include "bsp_colorful.h"
#include "bsp_fire.h"
#include "app_motor.h"
#include "protocol.h"
#include "stm32f10x.h"
#include <stdio.h>
#include "app_linewalking.h"
#include "app_iravoid.h"
#include "app_bluetooth.h"
/**
* Function       app_irremote_deal
* @author        liusen
* @date          2017.09.03    
* @brief         处理红外接收串口显示
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/



int g_colorlight = 0 ;



void app_irremote_deal(void)
{
	int key;
	key = Remote_Scan();	
	if( key != -1)
	{	 				  
		switch(key)
		{
			case 0x00:printf("POWER");printf("Key:%x, cnt:%d\n", key, RmtCnt);break;   
			case 0x80:printf("up");printf("Key:%x, cnt:%d\n", key, RmtCnt);break;	    
			case 0x40:printf("LED");printf("Key:%x, cnt:%d\n", key, RmtCnt);break;	    
			
			case 0x20:printf("left");printf("Key:%x, cnt:%d\n", key, RmtCnt);break;		 
			case 0xa0:printf("beep");printf("Key:%x, cnt:%d\n", key, RmtCnt);break;		  
			case 0x60:printf("right");printf("Key:%x, cnt:%d\n", key, RmtCnt);break;	   
			
			case 0x10:printf("TLEFT");printf("Key:%x, cnt:%d\n", key, RmtCnt);break;		  
			case 0x90:printf("down");printf("Key:%x, cnt:%d\n", key, RmtCnt);break;		  
			case 0x50:printf("TRIGHT");printf("Key:%x, cnt:%d\n", key, RmtCnt);break;		   
			
			case 0x30:printf("+");printf("Key:%x, cnt:%d\n", key, RmtCnt);break;		    
			case 0xb0:printf("0");printf("Key:%x, cnt:%d\n", key, RmtCnt);break;		  
			case 0x70:printf("-");printf("Key:%x, cnt:%d\n", key, RmtCnt);break;	   
			
			case 0x08:printf("1");printf("Key:%x, cnt:%d\n", key, RmtCnt);break;	    
			case 0x88:printf("2");printf("Key:%x, cnt:%d\n", key, RmtCnt);break;		    
			case 0x48:printf("3");printf("Key:%x, cnt:%d\n", key, RmtCnt);break;		    
			
			case 0x28:printf("4");printf("Key:%x, cnt:%d\n", key, RmtCnt);break;		  
			case 0xa8:printf("5");printf("Key:%x, cnt:%d\n", key, RmtCnt);break;			   					
			case 0x68:printf("6");printf("Key:%x, cnt:%d\n", key, RmtCnt);break;	 
			
			case 0x18:printf("7");printf("Key:%x, cnt:%d\n", key, RmtCnt);break;
			case 0x98:printf("8");printf("Key:%x, cnt:%d\n", key, RmtCnt);break;
			case 0x58:printf("9");printf("Key:%x, cnt:%d\n", key, RmtCnt);break;
			default: break;		 
		}
	
	}
	else 
		delay_ms(10);	  

}

/**
* Function       app_irremote_ctrl
* @author        liusen
* @date          2017.09.03    
* @brief         红外遥控控制4WD小车
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/		
void app_irremote_ctrl(void)
{
	int key;
	key = Remote_Scan();	
	if( key != -1)
	{	 				  
		switch(key)
		{

			case 0x00: g_CarState = enSTOP; break;   
			case 0x80: g_CarState = enRUN; break;	    
			case 0x40: g_colorlight++; if (g_colorlight > 9) g_colorlight = 0;  break;	    
			
			case 0x20: g_CarState = enLEFT; break;		 
			case 0xa0: whistle(); break;		  
			case 0x60: g_CarState = enRIGHT; break;	   
			
			case 0x10: g_CarState = enTLEFT; break;		  
			case 0x90: g_CarState = enBACK; break;		  
			case 0x50: g_CarState = enTRIGHT; break;		   
			
			case 0x30:
			{
				CarSpeedControl += 600;
				if (CarSpeedControl > 7200)
				{
					CarSpeedControl = 7200;
				}
			}break;		    
			case 0xb0:break;		  
			case 0x70:
			{
				CarSpeedControl -= 600;
				if (CarSpeedControl < 3600)
				{
					CarSpeedControl = 3600;
				}
			}break;	   
			
			case 0x08:{
				BeepOnOffMode();
				while(key!=0x00){
					app_LineWalking();
					key=Remote_Scan();
				}
			}break;	    
			case 0x88:{
				BeepOnOffMode();
				while(key!=0x00){
					app_IRAvoid();
					key=Remote_Scan();
				}
			}break;		    
			case 0x48:
				{
					BeepOnOffMode();
				while(key!=0x00){
					app_IRFollow();
					key=Remote_Scan();
				}
				}
			break;
			case 0x28:break;		  
			case 0xa8:break;			   					
			case 0x68:break;	 
			
			case 0x18: Angle_J1 = 180;break;   //7
			case 0x98:Angle_J1 = 90;break;	   //8
			case 0x58:Angle_J1 = 0;break;	   //9
			default: break;		 
		}
	
	}
	else 
		delay_ms(10);	  
	//根据小车状态做相应的动作
	switch (g_CarState)
	{
		case enSTOP: Car_Stop(); break;
		case enRUN: Car_Run(CarSpeedControl); break;
		case enLEFT: Car_Left(CarSpeedControl); break;
		case enRIGHT: Car_Right(CarSpeedControl); break;
		case enBACK: Car_Back(CarSpeedControl); break;
		case enTLEFT: Car_SpinLeft(CarSpeedControl, CarSpeedControl); break;
		case enTRIGHT: Car_SpinRight(CarSpeedControl, CarSpeedControl); break;
		default: Car_Stop(); break;
	}
	switch (g_colorlight)
	{ 
	    case 0: bsp_Colorful_RGB_PWM(0, 0, 0); break;  
	    case 1: bsp_Colorful_RGB_PWM(255, 0, 0); break;
	    case 2: bsp_Colorful_RGB_PWM(0, 255, 0); break;
	    case 3: bsp_Colorful_RGB_PWM(0, 0, 255); break;
	    case 4: bsp_Colorful_RGB_PWM(255, 255, 0); break;
	    case 5: bsp_Colorful_RGB_PWM(255, 0, 255); break;
	    case 6: bsp_Colorful_RGB_PWM(0, 255, 255); break;
	    case 7: bsp_Colorful_RGB_PWM(255, 255, 255); break;
	    case 8: bsp_Colorful_RGB_PWM(0, 0, 0); break;
	}
}
