/**
* @par Copyright (C): 2010-2019, Shenzhen Yahboom Tech
* @file         gForce_control.c
* @author       Danny
* @version      V1.0
* @date         2017.08.16
* @brief        手势控制小车
* @details
* @par History  见如下说明
*/
#include "STC12C5A60S2.H"
#include "gForceAdapter.h"

#define ON 1     //使能LED
#define OFF 0    //禁止LED

 /*协议定义*/
bit startBit = 0;  				//串口接收开始标志位
bit newLineReceived = 0; 		//串口一帧协议包接收完成
unsigned char inputString[50];  //接收数据协议
int Len = 0;

//RGB三色灯引脚定义
sbit LED_B= P4^4;
sbit LED_G= P4^5;
sbit LED_R =P4^3;

//定义电机引脚
sbit Left_motor_go=P2^1;	   //左电机前进AIN2
sbit Left_motor_back=P2^2;	   //左电机后退AIN1
sbit Right_motor_go=P2^4;	   //右电机前进BIN2
sbit Right_motor_back=P2^3;	   //右电机后退BIN1
sbit Left_motor_pwm=P2^0;	   //左电机控速PWMA
sbit Right_motor_pwm=P2^5;	   //右电机控速PWMB

//蜂鸣器引脚定义
sbit buzzer = P2^7;

unsigned char pwm_val_left  =0;//变量定义
unsigned char pwm_val_right =0;

//速度调节变量 0-20,0最小,20最大
unsigned char push_val_left =5;// 左电机占空比push_val_left/20 
unsigned char push_val_right=5;// 右电机占空比push_val_right/20 

bit Right_PWM_ON=1;	           //右电机PWM开关
bit Left_PWM_ON =1;			   //左电机PWM开关

unsigned char CarSpeedControl = 15;

//函数声明
void delay(unsigned int xms);
void pwm_out_left_motor(void);
void pwm_out_right_motor(void);

/**
* Function       TIME0_init
* @author        Danny
* @date          2017.08.16
* @brief         定时器0初始化
* @param         void
* @retval        void
* @par History   无
*/
void TIME0_init()
{
	TMOD|=0X01;  //定时器工作方式1
    TH0=0XFC;    //1ms定时，装入初值
    TL0=0X66;
    TR0=1;		 //启动T0工作
    ET0=1;		 //允许T0中断
	EA =1;	     //开总中断
}

/**
* Function       UsartConfiguration
* @author        Danny
* @date          2017.08.16
* @brief         串口初始化函数(波特率115200)
*				 波特率的计算公式：
*                (2的SMOD次方/32)*sysclk(系统内部时钟频率)/(256-BRT)
                  =11059200/(32*3)
				  =115200
* @param         void
* @retval        void
* @par History   无
*/
void UsartConfiguration()
{	
	PCON &= 0x7F;		//波特率不倍速
	SCON = 0x50;		//8位数据,可变波特率
	AUXR |= 0x04;		//独立波特率发生器时钟为Fosc,即1T
	BRT = 0xFD;		    //设定独立波特率发生器重装值
	AUXR |= 0x01;		//串口1选择独立波特率发生器为波特率发生器
	AUXR |= 0x10;		//启动独立波特率发生器
	ES=1;			    //打开接收中断
	EA=1;			    //打开总中断
}

/**
* Function       run
* @author        Danny
* @date          2017.08.16
* @brief         小车前进
* @param[in]     v_Carspeed:小车速度
* @param[out]    void
* @retval        void
* @par History   无
*/
void run(unsigned char v_Carspeed)
{
  	//左电机前进
  	Left_motor_go = 1;     //左电机前进使能
  	Left_motor_back = 0;   //左电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-20）
  	push_val_left=v_Carspeed;
	 
  	//右电机前进
  	Right_motor_go=1;      //右电机前进使能
  	Right_motor_back=0;    //右电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-20）
  	push_val_right=v_Carspeed;
  
  	return;
}

/**
* Function       brake
* @author        Danny
* @date          2017.08.16
* @brief         小车刹车
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void brake()
{
  	//左电机停止
  	Left_motor_go = 0;   //左电机前进禁止
  	Left_motor_back = 0; //左电机后退禁止
	 
  	//右电机停止
  	Right_motor_go=0;    //右电机前进禁止
  	Right_motor_back=0;  //右电机后退禁止
 
  	return;
}

/**
* Function       left
* @author        Danny
* @date          2017.08.16
* @brief         小车左转 左转(左轮不动,右轮前进)
* @param[in]     v_Carspeed:小车速度
* @param[out]    void
* @retval        void
* @par History   无
*/
void left(unsigned char v_Carspeed)
{
  	//左电机停止
  	Left_motor_go = 0;     //左电机前进禁止
  	Left_motor_back = 0;   //左电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-20）
  	push_val_left=0;
	 
  	//右电机前进
  	Right_motor_go=1;      //右电机前进使能
  	Right_motor_back=0;    //右电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-20）
 	push_val_right=v_Carspeed;
  
  	return;
}

/**
* Function       right
* @author        Danny
* @date          2017.08.16
* @brief         小车右转 右转(左轮前进,右轮不动)
* @param[in]     v_Carspeed:小车速度
* @param[out]    void
* @retval        void
* @par History   无
*/
void right(unsigned char v_Carspeed)
{
  	//左电机前进
  	Left_motor_go = 1;      //左电机前进使能
  	Left_motor_back = 0;    //左电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-20）
  	push_val_left=v_Carspeed;
	 
  	//右电机停止
  	Right_motor_go=0;      //右电机前进禁止
  	Right_motor_back=0;    //右电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-20）
  	push_val_right=0;
  
  	return;
}

/**
* Function       back
* @author        Danny
* @date          2017.08.16
* @brief         小车后退 
* @param[in]     v_Carspeed:小车速度
* @param[out]    void
* @retval        void
* @par History   无
*/
void back(unsigned char v_Carspeed)
{
  	//左电机后退
  	Left_motor_go = 0;   //左电机前进禁止
  	Left_motor_back = 1; //左电机后退使能
  	//更新指定管脚的PWM值，更改可实现控速（0-20）
  	push_val_left=v_Carspeed;
	 
  	//右电机后退
  	Right_motor_go=0;   //右电机前进禁止
  	Right_motor_back=1; //右电机后退使能
  	//更新指定管脚的PWM值，更改可实现控速（0-20）
  	push_val_right=v_Carspeed;

  	return;
}

/**
* Function       delay
* @author        Danny
* @date          2017.08.16
* @brief         延时函数
* @param         xms：延时时间（ms）
* @retval        void
* @par History   无
*/
void delay(unsigned int xms)				
{
    unsigned int i,j;
	for(i=xms;i>0;i--)		      
    for(j=900;j>0;j--);
}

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
void whistle(char beepflag)
{
	if(beepflag == 1)
  	{
		buzzer=0;	 //发声音
		delay(100);	 //延时100ms
		buzzer=1;	 //不发声音
		delay(1);	 //延时1ms

		buzzer=0;
		delay(200);
		buzzer=1;
		delay(2);
  	}
  	else
  	{
		buzzer=0;	 //发声音
		delay(100);	 //延时100ms
		buzzer=1;	 //不发声音
		delay(1);	 //延时1ms
  	}
	return;
}

/**
* Function       color_led
* @author        Danny
* @date          2017.08.16
* @brief         由R,G,B三色的不同组合形成7种不同的色彩
* @param[in1]    Red开关
* @param[in2]    Green开关
* @param[in3]    Blue开关
* @retval        void
* @par History   无
*/
void color_led(int v_iRed, int v_iGreen, int v_iBlue)
{
  	//红色LED
  	v_iRed == ON ? (LED_R = 1): (LED_R = 0);
 
  	//绿色LED
  	v_iGreen == ON ? (LED_G = 1): (LED_G = 0);
  
  	//蓝色LED
  	v_iBlue == ON ? (LED_B = 1): (LED_B = 0);
}

/**
* Function       timer0
* @author        Danny
* @date          2017.08.16
* @brief         TIMER0中断服务子函数产生PWM信号，用于电机控速
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void timer0()interrupt 1 using 2
{
	TH0=0XFC;	      //1Ms定时
	TL0=0X66;
	pwm_val_left++;
	pwm_val_right++;
	pwm_out_left_motor();
	pwm_out_right_motor();
}

/**
* Function       pwm_out_left_motor
* @author        Danny
* @date          2017.08.16
* @brief         左电机调速	,调节push_val_left的值改变电机转速,占空比
* @param         void
* @retval        void
* @par History   无
*/                                        
void pwm_out_left_motor(void)
{  
	if(Left_PWM_ON)
    {
		if(pwm_val_left<=push_val_left)
	    {
			Left_motor_pwm =1; 
	    }
	    else 
	    {
	         Left_motor_pwm=0;
        }
        if(pwm_val_left>=20) //这里的20代表的是pwm为20ms即50hz
	    pwm_val_left=0;
	}
	else    
    {
		Left_motor_pwm=0;   //若未开启PWM则PWMA=0 左电机停止
	}
}

/**
* Function       pwm_out_right_motor
* @author        Danny
* @date          2017.08.16
* @brief         右电机调速	,调节pwm_val_right的值改变电机转速,占空比
* @param         void
* @retval        void
* @par History   无
*/  
void pwm_out_right_motor(void)
{ 
	if(Right_PWM_ON)
    { 
        if(pwm_val_right<=push_val_right)	
	    {
	        Right_motor_pwm=1; 							
        }
	    else 
	    {
	        Right_motor_pwm=0;
        }
	    if(pwm_val_right>=20) //这里的20代表的是pwm为20ms即50hz
	    pwm_val_right=0;
    }
    else    
    {
        Right_motor_pwm=0;	  //若未开启PWM则PWMB=0右电机停止
    }
}

/**
* Function       main
* @author        Danny
* @date          2017.08.16
* @brief         主函数
* @param[in]     void
* @retval        void
* @par History   无
*/
void main()
{
	TIME0_init();
	UsartConfiguration();

   	//设置P4口作为普通的IO口使用
   	P4SW |= (1<<4);
   	P4SW |= (1<<5);
   	P4SW |= (1<<6);

	//设置P4口为强推挽输出模式
	P4M1 &= ~(1<<4); 
	P4M1 &= ~(1<<5);
	P4M1 &= ~(1<<6);

   	P4M0 |= (1<<4);
   	P4M0 |= (1<<5);
   	P4M0 |= (1<<6);
	
	//led初始化
	LED_R=0;
	LED_G=0;
	LED_B=0;

	while(1)
	{
		switch(g_enumGesture)
		{
			case GF_RELEASE: brake();color_led(OFF,OFF,OFF); break;               //放松  停止
			case GF_FIST:back(CarSpeedControl);color_led(ON,OFF,OFF);  break;     //握拳  后退
			case GF_SPREAD: run(CarSpeedControl);color_led(OFF,ON,OFF); break;    //申掌  前进
			case GF_WAVEIN:	 left(CarSpeedControl);color_led(OFF,OFF,ON); break;  //左摆  左转
			case GF_WAVEOUT: right(CarSpeedControl);color_led(ON,ON,ON); break;   //右摆  右转
			case GF_PINCH:  whistle(1);CarSpeedControl+=5;if(CarSpeedControl>20)CarSpeedControl=20; break; //捏	   减速
			case GF_SHOOT:  whistle(0);CarSpeedControl-=5;if(CarSpeedControl<5)CarSpeedControl=5; break;   //射击  加速
			case GF_UNKNOWN:brake();color_led(OFF,OFF,OFF);break;  //未知  停止
		}
	}
}

/**
* Function       serial_IRQHandler
* @author        liusen
* @date          2015.01.03    
* @brief         串口中断服务程序
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void serial_IRQHandler() interrupt 4
{
	unsigned char date;
	static int num = 0;		
	if(RI) 		     //判断是接收中断产生
	{
		RI = 0; 	 //标志位清零
		date = SBUF; //读入缓冲区的值

		//保证包头是正确的(0XAAFF)
	    if(num == 0 && date == MAGNUM_LOW)
	    { 			
			inputString[num] = date; 
			num++;
			return;
	    }
		if(num == 1 && date == MAGNUM_HIGH)
	    { 
			inputString[num] = date; 
			num++;
			return;	
	    }
		//判断是否是手势数据(0X0F代表不带package ID 0X8F代表带package ID)
		//package ID主要用于的是所发送的数据包的校验
		if(num == 2 )
		{
			if((date == 0x0f) || (date == 0x8f))
			{
				inputString[num] = date; 
				num++;
				return;	
			}
			else
			{
			    //表示收到的并不是手势的数据，直接取消接下来的接收
				startBit = 0;
		   		num = 0;
				return;
			}
		}
		//协议中规定这里是数据是表示Byte[4:]总共包含的字节数
		if(num == 3)//获取数据Len
		{
			Len = date;
			inputString[num] = date; 
			num++;
			startBit = 1;
			return;
		}
		//开始接收后面的数据，也许是BYTE[4]也许是BYTE[4]和BYTE[5]
	    if(startBit == 1 && num > 3)
	    {
			inputString[num] = date; 
			num++;  	 
	    } 
		//4其实是因为前面num已经自增1了
	    if (num == Len + 4 ) 
	    {
			startBit = 0;
		    num = 0;	
		    //协议数据接收完成调用数据解包函数	   
		    gForceAdapter(inputString);		  
	    }		
		if(num >= 50)
		{
			num = 0;
			startBit = 0;
			Len = 0;
		}
	}
}
