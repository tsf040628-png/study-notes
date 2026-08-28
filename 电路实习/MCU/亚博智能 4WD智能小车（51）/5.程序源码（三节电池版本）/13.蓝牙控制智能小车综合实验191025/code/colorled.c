#include "colorled.h"
#include "STC12C5A60S2.H"

//RGB三色灯引脚定义
sbit LED_B = P4^4;
sbit LED_G = P4^5;
sbit LED_R = P4^6;

unsigned char Rednum;
unsigned char Greennum;
unsigned char Bluenum;
unsigned char ledRnum=0;
unsigned char ledGnum=0;
unsigned char ledBnum=0;

/**
* Function       ColorLED_Init
* @author        Danny
* @date          2017.08.16
* @brief         初始化七彩灯
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void ColorLED_Init()
{
	//设置P4口作为普通的IO口使用
   	P4SW |= (1<<4);
   	P4SW |= (1<<5);
   	P4SW |= (1<<6);

	P4M1 &= ~(1<<4); 
	P4M1 &= ~(1<<5);
	P4M1 &= ~(1<<6);

   	P4M0 |= (1<<4);
   	P4M0 |= (1<<5);
   	P4M0 |= (1<<6);
   
   	LED_G = 0;
   	LED_B = 0;
   	LED_R = 0;
}

/**
* Function       color_led_pwm
* @author        Danny
* @date          2017.08.16
* @brief         点亮七彩灯
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void color_led_pwm(unsigned char v_ired, unsigned char v_igreen, unsigned char v_iblue)//点亮相应颜色的灯
{
	Rednum = v_ired;
	Greennum = v_igreen;
	Bluenum = v_iblue;
}

/**
* Function       Update_ColorPWM
* @author        Danny
* @date          2017.08.16
* @brief         LED产生pwm
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void Update_ColorPWM()
{
	ledRPwmWrite();
	ledGPwmWrite();
	ledBPwmWrite();
}

/**
* Function       ledRPwmWrite
* @author        Danny
* @date          2017.08.16
* @brief         LED_R产生pwm
* @param         void
* @retval        void
* @par History   无
*/ 
void ledRPwmWrite()
{
	if((Rednum != 0) && (Rednum!=255))
	{
		if(ledRnum <=  Rednum)
			LED_R=1;
		else
			LED_R=0;
	}
	else if(Rednum==0)
		LED_R=0;
	else if(Rednum==255)
	   	LED_R=1;
}

/**
* Function       ledGPwmWrite
* @author        Danny
* @date          2017.08.16
* @brief         LED_G产生pwm
* @param         void
* @retval        void
* @par History   无
*/ 
void ledGPwmWrite()
{
	if((Greennum != 0)&&(Greennum!=255))
	{
		if(ledGnum<=Greennum)
		LED_G=1;
		else
		LED_G=0;
	}
	else if(Greennum==0)
	   LED_G=0;
	else if(Greennum==255)
	   LED_G=1;
}

/**
* Function       ledBPwmWrite
* @author        Danny
* @date          2017.08.16
* @brief         LED_B产生pwm
* @param         void
* @retval        void
* @par History   无
*/ 
void ledBPwmWrite()
{
	if((Bluenum != 0)&&(Bluenum!=255))
	{
		if(ledBnum<=Bluenum)
		LED_B=1;
		else
		LED_B=0;
	}
	else if(Bluenum==0)
	   LED_B=0;
	else if(Bluenum==255)
	   LED_B=1;
}