/**
* @par Copyright (C): 2010-2019, Shenzhen Yahboom Tech
* @file         IRRemote.c
* @author       Danny
* @version      V1.0
* @date         2017.08.16
* @brief        红外遥控实验
* @details
* @par History  见如下说明
*
*/
#include "STC12C5A60S2.H"
#include <stdio.h>

#define ON 1     //使能LED
#define OFF 0    //禁止LED

//红外引脚定义
sbit IR=P3^2;

//定义电机引脚
sbit Left_motor_go=P2^1;	   //左电机前进AIN2
sbit Left_motor_back=P2^2;	   //左电机后退AIN1
sbit Right_motor_go=P2^4;	   //右电机前进BIN2
sbit Right_motor_back=P2^3;	   //右电机后退BIN1
sbit Left_motor_pwm=P2^0;	   //左电机控速PWMA
sbit Right_motor_pwm=P2^5;	   //右电机控速PWMB

unsigned char pwm_val_left  =0;//变量定义
unsigned char pwm_val_right =0;

//速度调节变量 0-200,0最小,200最大
unsigned char push_val_left =100; //左电机占空比push_val_left/200
unsigned char push_val_right=100; //右电机占空比push_val_right/200 

bit Right_PWM_ON=1;	              //右电机PWM开关
bit Left_PWM_ON =1;			      //左电机PWM开关

/*小车初始速度控制*/
unsigned char CarSpeedControl = 100;

unsigned char irtime;//红外用的全局变量，用于脉冲计时

//RGB三色灯引脚定义
sbit LED_B= P4^4;
sbit LED_G= P4^5;
sbit LED_R= P4^6;

//led计数变量
unsigned char g_lednum = 0;

//蜂鸣器引脚定义
sbit buzzer = P2^7;

//定义舵机引脚
sbit ServoPin=P0^5;
int myangle = 90;

//舵机计数值
unsigned int servocount;

//红外接收标志位
bit irpro_ok,irok;

//红外接收的码值：
//如0x00ff	(用户码)00ff（电源按键值+电源按键的反码）
//我们只需要识别IRcord[2]按键值即可。
unsigned char IRcord[4];
//记录两个下降沿之间的持续的时间的数组,
//引导码（1）+客户码（8）+客户反码（8）+操作码（8）+操作反码（8）
unsigned char irdata[33];

//函数声明
void Ir_work(void);
void Ircordpro(void);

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
          if(pwm_val_left>=200) //这里的200代表的是pwm为20ms即50hz
	      pwm_val_left=0;
     }
     else    
     {
          Left_motor_pwm=0;    //若未开启PWM则PWMA=0 左电机停止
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
	    if(pwm_val_right>=200) //这里的200代表的是pwm为20ms即50hz
	    pwm_val_right=0;
    }
    else    
    {
        Right_motor_pwm=0;	  //若未开启PWM则PWMB=0右电机停止
    }
}

/**
* Function       servo_appointed_detection
* @author        Danny
* @date          2017.08.16
* @brief         舵机旋转到指定角度
* @param[in]     pos：指定的角度
* @param[out]    void
* @retval        void
* @par History   无
*/
void servo_appointed_detection(int pos)
{
	int i = 0;
  	for (i = 0; i <= 15; i++)    //产生PWM个数，等效延时以保证能转到响应角度
  	{
    	myangle= pos;              //模拟产生PWM
		delay(20);
  	}
}

/**
* Function       run
* @author        Danny
* @date          2017.08.16
* @brief         小车前进
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void run()
{
  	//左电机前进
  	Left_motor_go = 1;     //左电机前进使能
  	Left_motor_back = 0;   //左电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-200）
  	push_val_left=CarSpeedControl;
	 
  	//右电机前进
  	Right_motor_go=1;     //右电机前进使能
  	Right_motor_back=0;   //右电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-200）
  	push_val_right=CarSpeedControl;
  
  	return;
}

/**
* Function       left
* @author        Danny
* @date          2017.08.16
* @brief         小车左转 左转(左轮不动,右轮前进)
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void left()
{
  	//左电机停止
  	Left_motor_go = 0;     //左电机前进禁止
  	Left_motor_back = 0;   //左电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-200）
  	push_val_left=0;
	 
  	//右电机前进
 	Right_motor_go=1;      //右电机前进使能
  	Right_motor_back=0;    //右电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-200）
  	push_val_right=CarSpeedControl;
  
  	return;
}

/**
* Function       right
* @author        Danny
* @date          2017.08.16
* @brief         小车右转 右转(左轮前进,右轮不动)
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void right()
{
  	//左电机前进
  	Left_motor_go = 1;     //左电机前进使能
  	Left_motor_back = 0;   //左电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-200）
  	push_val_left=CarSpeedControl;
	 
  	//右电机停止
  	Right_motor_go=0;     //右电机前进禁止
  	Right_motor_back=0;   //右电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-200）
  	push_val_right=0;
  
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
* Function       spin_left
* @author        Danny
* @date          2017.08.16
* @brief         小车原地左转 原地左转(左轮后退，右轮前进)
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void spin_left()
{
  	//左电机后退
  	Left_motor_go = 0;     //左电机前进禁止
  	Left_motor_back = 1;   //左电机后退使能
  	//更新指定管脚的PWM值，更改可实现控速（0-200）
  	push_val_left=CarSpeedControl;
	 
  	//右电机前进
  	Right_motor_go=1;     //右电机前进使能
  	Right_motor_back=0;   //右电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-200）
  	push_val_right=CarSpeedControl;
  
  	return;
}

/**
* Function       spin_right
* @author        Danny
* @date          2017.08.16
* @brief         小车原地右转 原地右转(右轮后退，左轮前进)
* @param[in1]    void
* @param[out]    void
* @retval        void
* @par History   无
*/
void spin_right()
{
  	//左电机前进
  	Left_motor_go = 1;    //左电机前进使能
  	Left_motor_back = 0;  //左电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-200）
  	push_val_left=CarSpeedControl;
	 
  	//右电机后退
  	Right_motor_go=0;    //右电机前进禁止
  	Right_motor_back=1;  //右电机后退使能
  	//更新指定管脚的PWM值，更改可实现控速（0-200）
  	push_val_right=CarSpeedControl;
  
  	return;
}

/**
* Function       back
* @author        Danny
* @date          2017.08.16
* @brief         小车后退 
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void back()
{
  	//左电机后退
  	Left_motor_go = 0;   //左电机前进禁止
  	Left_motor_back = 1; //左电机后退使能
  	//更新指定管脚的PWM值，更改可实现控速（0-200）
  	push_val_left=CarSpeedControl;
	 
  	//右电机后退
  	Right_motor_go=0;   //右电机前进禁止
  	Right_motor_back=1; //右电机后退使能
  	//更新指定管脚的PWM值，更改可实现控速（0-200）
  	push_val_right=CarSpeedControl;
  
  	return;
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
* Function       time1
* @author        Danny
* @date          2017.08.16
* @brief         定时器1,用于电机控速,舵机控制pwm
* @param         void
* @retval        void
* @par History   无
*/
void time1() interrupt 3
{
	int PulseWidth;
    TH1=0XFF;	      //100Us定时
	TL1=0XA4;
	servocount++;
	             	          
    PulseWidth = ((myangle*11)+500)/240 ; //为了将0-180度转换为相应的脉宽值
    if(servocount == PulseWidth)
    {
		ServoPin=0;               //将舵机接口电平置高
    }	           
    if(servocount == 75)		  //75为最终调试获得的一个最佳值
    {
    	servocount = 0;
        ServoPin=1;               //将舵机接口电平置低
    }
	 	 	 
	pwm_val_left++;
	pwm_val_right++;
	pwm_out_left_motor();
	pwm_out_right_motor();
}

/**
* Function       time0
* @author        Danny
* @date          2017.08.16
* @brief         定时器0中断T0,用于计数2个下降沿之间的时间
* @param         void
* @retval        void
* @par History   无
*/
void time0() interrupt 1   using 1
{
	irtime++;  //用于计算两个下降沿之间的时间
}

/**
* Function       EX0_ISR
* @author        Danny
* @date          2017.08.16
* @brief         外部中断0中断处理
* @param         void
* @retval        void
* @par History   无
*/
//当按下红外按键之后产生的下降沿会触发此中断处理函数
//第一个下降沿时，会直接进入到else语句里面此时通过irtime计数值
//归零，定时器开始计数第一个下降沿，（定时器从打开EA就一直在计时）
//第二次下降沿时因为startflag=1，进入if里面，因为引导码的两个下降沿
//是9+4.5ms,if程序会把第一个两个下降沿的时间保存在irdata[0]中，依次
//保存后面的高低电平持续的时间值。
void EX0_ISR(void) interrupt 0 	 
{ 
	static unsigned char i;	 //接收红外信号处理
	static bit startflag;	 //是否开始处理标志位

	if (startflag)
	{	
	    //33代表是0.278*33= 9.17ms
		//63代表是0.278*63= 17.51ms 这里主要是处理我们的引导码持续的时间是
		//9ms+4.5ms正好是介于两者之间的。	
		if(irtime<63 && irtime>=33)	  
		{
		  	i=0;
		}
		irdata[i]=irtime;   //存储每个电平的持续时间，用于以后判断是0还是1
		irtime=0;
		i++;
		if(i==33)
		{
		  	irok=1;           //红外一组数据接收完成标志位，保存了每个高低电平持续时间
		  	i=0;
		}
	}
	else
	{
	  	irtime=0;
	  	startflag=1;
	}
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
* Function       color_led_control
* @author        Danny
* @date          2017.08.16
* @brief         控制颜色的函数
* @param         void
* @retval        void
* @par History   无
*/
void color_led_control()
{
	g_lednum++;
    if(g_lednum == 1)
	{
		color_led(ON, ON, ON);
	}
	else if(g_lednum == 2)
	{
		color_led(ON,OFF,OFF);
	}
	else if(g_lednum == 3)
    {
		color_led(OFF,ON,OFF);
	}
	else if(g_lednum == 4)
	{
		color_led(OFF,OFF,ON);
	}
	else if(g_lednum == 5)
	{
		color_led(ON,ON,OFF);
	}
	else if(g_lednum == 6)
	{
		color_led(OFF,ON,ON);
	}
	else if(g_lednum == 7)
	{
		color_led(ON,OFF,ON);
	}
	else
	{
		color_led(OFF,OFF,OFF);
		g_lednum=0;
	}
}

/**
* Function       TIM0init
* @author        Danny
* @date          2017.08.16
* @brief         定时器0初始化函数；这里初值一般是重新装载，用于红外计时
                 定时器0采用的工作方式2：
				 最长定时时间：
				 （2的8次方-初值）* 振荡周期 * 12=（256-0）* (1/11.0592) * 12 us=	 0.278ms
* @param         void
* @retval        void
* @par History   无
*/
void TIM0init(void)	
{
	TMOD|=0x02;  //定时器T0工作方式，TH0是重装值，TL0是初值
    TH0=0X00;    //重载值
    TL0=0X00;    //初始化值
    ET0=1;	    //T0的溢出中断允许位。 置1为允许T0中断
    TR0=1;	    //定时器运行控制位
}

/**
* Function       TIM1init
* @author        Danny
* @date          2017.08.16
* @brief         定时器1初始化函数,用于电机的控速和舵机
* @param         void
* @retval        void
* @par History   无
*/
void TIM1init(void)
{
	TMOD|=0X01;  //定时器0工作方式1
    TH1=0XFF;    //100us定时，装入初值
    TL1=0XA4;
    TR1=1;		 //启动T1工作
    ET1=1;	 	 //允许T1中断	
}

/**
* Function       EX0init
* @author        Danny
* @date          2017.08.16
* @brief         外部中断0初始化
* @param         void
* @retval        void
* @par History   无
*/
void EX0init(void)
{
	IT0 = 1;	//指定外部中断0下降沿触发，INT0端口
  	EX0 = 1;	//外部中断1中断允许位
  	EA = 1;	//开总中断，这里定时器就已经开始计时了
}

/**
* Function       Ir_work
* @author        Danny
* @date          2017.08.16
* @brief         红外接收后的处理函数
* @param         void
* @retval        void
* @par History   无
*/
void Ir_work(void)
{
	switch(IRcord[2])
	{  
  		case  0x80:run();break;		  //前进-----0X80----按键上
		case  0x90:back();break;	  //后退-----0X90----按键下
		case  0x20:left();break;	  //左转-----0X20----按键左
		case  0x60:right();break;	  //右转-----0X60----按键右
		case  0x10:spin_left();break; //原地左转-0X10----按键左旋
		case  0x50:spin_right();break;//原地右转-0X50----按键右旋
		case  0x00:brake();break;	  //小车停止-0X00----电源按键
		case  0xA0:whistle();break;	  //蜂鸣器响-0XA0----按键中
		case  0x30:
		{				  //加速
	  		CarSpeedControl += 50;
      		if (CarSpeedControl > 200)
      		{
        		CarSpeedControl = 200;
      		}
		};
		break;
	  	case 0x70:
		{				  //减速
	  		CarSpeedControl -= 50;
      		if (CarSpeedControl < 50)
      		{
        		CarSpeedControl = 50;
      		}
		};
		break;

		case 0x08: servo_appointed_detection(180);break;  //舵机左--0X08--按键1
		case 0x88: servo_appointed_detection(90);break;	  //舵机中--0X88--按键2
		case 0x48: servo_appointed_detection(0);break;	  //舵机右--0X48--按键3
		case 0x40: color_led_control();break;			  //颜色控制--0X40-按键灯
		default:break;
	}  
    irpro_ok=0;//处理完成标志
}

/**
* Function       Ircordpro
* @author        Danny
* @date          2017.08.16
* @brief         红外码值处理函数
* @param         void
* @retval        void
* @par History   无
*/
void Ircordpro(void) //红外码值处理函数
{
	unsigned char i,j,k;
	unsigned char cord;
	unsigned char value=0;
	k=1;
	//这里我们主要是调取我们之前采集的每两个下降沿之间的持续的时间
	//逻辑0的时长为1.12ms  逻辑1的时长为2.245ms
	for(i=0;i<4;i++)
	{
		for(j=1;j<=8;j++)
	  	{
	    	cord=irdata[k];
			//这里的7正好是7*0.278= 1.946ms介于高低电平
			//持续的时间之间，可以用来区分逻辑0和1
			if(cord>7)     
			{ 		  
		  		value|=0x01;
			}
			if(j<8)
			{
		  		value <<=1;
			}
			k++;
		}
	  	IRcord[i]=value;
	  	value=0;
	}
	irpro_ok=1;    //处理完成标志置1
}

/**
* Function       main
* @author        Danny
* @date          2017.08.16
* @brief         主函数
* @param         void
* @retval        void
* @par History   无
*/
void main(void)
{
	EX0init(); //外部中断0初始化
   	TIM0init();//定时器T0初始化
   	TIM1init();//定时器T1初始化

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

   	//RGBled灯初始化为灭
   	LED_G = 0;
   	LED_B = 0;
	LED_R = 0;

   	//舵机引脚初始化为高电平
   	ServoPin=1;
   
   	//舵机归位
   	servo_appointed_detection(90);

	while(1)
   	{      
	 	if(irok)	 //如果接收好了，进行红外处理
		{	
			Ircordpro();
	    	irok=0;
		}
     	if(irpro_ok)//如果处理好后，进行工作处理，如按对应的按键后，进行相应的动作
    	{
	   		Ir_work();
		}
	}
}