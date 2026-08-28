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



//蜂鸣器引脚定义
sbit buzzer = P2^7;

bit NewLineReceived = 0;       //串口接收完成标志位
bit StartBit  = 0;             //协议开始标志
int g_num=0;				   //定义变量
int g_packnum=0;
bit g_fanonoff = 0;			   //控制风扇开关
char InputString[50] = {0};    //用来储存接收到的内容
char ReturnTemp[50] = {0};     //存储返回值
unsigned char g_modeSelect = 0;

/*小车运行状态枚举*/
enum
	{
		enSTOP = 0,
  		enRUN,
  		enBACK,
  		enLEFT,
  		enRIGHT,
  		enTLEFT,
  		enTRIGHT
	}enCarState;

//宏定义
#define 	run_car     '1'//按键前
#define 	back_car    '2'//按键后
#define 	left_car    '3'//按键左
#define 	right_car   '4'//按键右
#define 	stop_car    '0'//按键停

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
	buzzer=0;	       //发声音
	delay(100);	       //延时100ms
	buzzer=1;	       //不发声音
	delay(1);	       //延时1ms

	buzzer=0;
	delay(200);
	buzzer=1;
	delay(2); 

	return;
}
/**
* Function       BeepOnOffMode
* @author        liusen
* @date          2017.07.20    
* @brief         模式启动关闭声音
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void BeepOnOffMode(void)
{
	buzzer=0;   	  //发声音
  	delay(500);       //延时100ms
  	buzzer=1;   	  //不发声音
}

/**
* Function       ModeBEEP
* @author        liusen
* @date          2017.08.17
* @brief         模式指示声音
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void ModeBEEP(int mode)
{
	int i;
	for (i = 0; i < mode; i++)
	{
		buzzer=0;        //发声音
		delay(50);	     //延时50ms
		buzzer=1;        //不发声音
		delay(50);	     //延时50ms
	}
	delay(100);
	buzzer=1;            //发声音
}

/**
* Function       StringFind
* @author        Danny
* @date          2017.08.16    
* @brief         字符串查找
* @param[in]     pSrc:源字符串; pDst:查找的字符串; v_iStartPos:源字符串起始位置
* @param[out]    void
* @retval        void
* @par History   无
*/
int StringFind(const char *pSrc, const char *pDst, int v_iStartPos)  
{  
	int i, j;  
    for (i = v_iStartPos; pSrc[i]!='\0'; i++)  	  //判断是否到了源字符串的结束符
    {  
        if(pSrc[i]!=pDst[0])  					  //与所要查找的字符串的第一个字节作比较
        	continue;         
        j = 0;  
        while(pDst[j] !='\0' && pSrc[i+j]!='\0')  //判断是否到了所要查找字符串以及源字符串的结束符
        {  
            j++;  
            if(pDst[j]!=pSrc[i+j])  
            break;  
        }  
        if(pDst[j]=='\0')  						  //判断是否到了所要查找字符串的结束符
            return i;  
    }  
    return -1;  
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
	/*解析模式切换*/
  	//先判断是否是模式选择	
	if(StringFind((const char *)InputString, (const char *)"MODE", 0) > 0 
		&& StringFind((const char *)InputString, (const char *)"4WD", 0) > 0)
	{
	    if (InputString[10] == '0')          //停止模式
	    {
	    	brake();
			g_CarState = enSTOP;
			g_modeSelect = 0;
			BeepOnOffMode();				 //调用控制开关闭声音模式函数
	    }
	    else
	    {
			switch (InputString[9])
			{
				case '0': g_modeSelect = 0; ModeBEEP(0); break;
				case '1': g_modeSelect = 1; ModeBEEP(1); break;
				case '2': g_modeSelect = 2; ModeBEEP(2); break;
				case '3': g_modeSelect = 3; ModeBEEP(3); break;
				case '4': g_modeSelect = 4; ModeBEEP(4); break;
				case '5': g_modeSelect = 5; ModeBEEP(5); break;
				case '6': g_modeSelect = 6; ModeBEEP(6); break;
				default: g_modeSelect = 0; break;
			}
			BeepOnOffMode();				 //调用控制开关闭声音模式函数
	    }
	    NewLineReceived = 0;  
		memset(InputString, 0x00, sizeof(InputString));		      //清空串口数据
	    return;
  	}

  	//解析蓝牙APP发来的舵机云台的控制指令并执行舵机旋转
  	//如:$4WD,PTZ180# 舵机转动到180度
	if (StringFind((const char *)InputString, (const char *)"PTZ", 0) > 0)
	{
		int m_kp, i, ii;
	
        //寻找以PTZ开头,#结束中间的字符
		i = StringFind((const char *)InputString, (const char *)"PTZ", 0); //查找到字符串"PTZ"的位置赋值给i
		ii = StringFind((const char *)InputString, (const char *)"#", i);  //查找到字符串"#"的位置赋值给ii
		if (ii > i)														   //判断ii与i的关系大小
		{
			char m_skp[5] = {0};
			memcpy(m_skp, InputString + i + 3, ii - i -3);
			//从InputString + i + 3所指的内存地址的起始位置开始拷贝(ii-i-3)个字节到m_skp所指的内存地址的起始位置中
			m_kp = atoi(m_skp);                                   //将找到的字符串m_skp转换成整形数赋值给m_kp

			servo_appointed_detection(180 - m_kp);                //转动到指定角度m_kp
			NewLineReceived = 0;  
			memset(InputString, 0x00, sizeof(InputString));       //清空串口数据
			return;
		}
  	}

    //解析蓝牙APP发来的七彩探照灯指令并点亮相应的颜色
    //如:$4WD,CLR255,CLG000,CLB000# 七彩灯亮红色
	if (StringFind((const char *)InputString, (const char *)"CLR", 0) > 0) //判断是否查找到了字符串"CLR"
 	{
		int m_kp, i, ii, red, green, blue;								   //定义变量
		char m_skp[5] = {0};

		//寻找以CLR开头,,结束中间的字符											   //定义数组存放数据
		i = StringFind((const char *)InputString, (const char *)"CLR", 0); //查找到字符串"CLR"的位置赋值给i
		ii = StringFind((const char *)InputString, (const char *)",", i);  //查找到字符串","的位置赋值给ii
		if (ii > i)														   //判断ii与i的关系大小
		{			
			memcpy(m_skp, InputString + i + 3, ii - i -3);	
			//从InputString + i + 3所指的内存地址的起始位置开始拷贝(ii-i-3)个字节到m_skp所指的内存地址的起始位置中
			m_kp = atoi(m_skp);											   //将找到的字符串m_skp转换成整形数赋值给m_kp
			red = m_kp;
		}

		//寻找以CLG开头,,结束中间的字符
		i = StringFind((const char *)InputString, (const char *)"CLG", 0); //查找到字符串"CLG"的位置赋值给i
		ii = StringFind((const char *)InputString, (const char *)",", i);  //查找到字符串","的位置赋值给ii
		if (ii > i)														   //判断ii与i的关系大小
		{
			memset(m_skp, 0x00, sizeof(m_skp));							   //清空m_skp中的数据
			memcpy(m_skp, InputString + i + 3, ii - i -3);
			//从InputString + i + 3所指的内存地址的起始位置开始拷贝(ii-i-3)个字节到m_skp所指的内存地址的起始位置中
			m_kp = atoi(m_skp);											   //将找到的字符串m_skp转换成整形数赋值给m_kp
			green = m_kp;
		}

		//寻找以CLB开头,#结束中间的字符
		i = StringFind((const char *)InputString, (const char *)"CLB", 0); //查找到字符串"CLB"的位置赋值给i
		ii = StringFind((const char *)InputString, (const char *)"#", i);  //查找到字符串","的位置赋值给ii
		if (ii > i)														   //判断ii与i的关系大小
		{
			memset(m_skp, 0x00, sizeof(m_skp));							   //清空m_skp中的数据
			memcpy(m_skp, InputString + i + 3, ii - i -3);
			//从InputString + i + 3所指的内存地址的起始位置开始拷贝(ii-i-3)个字节到m_skp所指的内存地址的起始位置中
			m_kp = atoi(m_skp);											   //将找到的字符串m_skp转换成整形数赋值给m_kp
			blue = m_kp;
			//sprintf(ReturnTemp, "%d", green);
			//uart_send_string(ReturnTemp);
			color_led_pwm(red, green, blue);                              //点亮相应颜色的灯
			NewLineReceived = 0;  
			memset(InputString, 0x00, sizeof(InputString));               //清空串口数据
			return;
		}
	}

  	//解析蓝牙APP发来的通用协议指令,并执行相应的动作
  	//如:$1,0,0,0,0,0,0,0,0,0#    小车前进
	if (StringFind((const char *)InputString, (const char *)"4WD", 0) == -1 )  //判断是否查找到了字符串"4WD"
  	{
    	//puts(InputString);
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
      		g_CarState = enSTOP;		    //小车停止
    	}

		//小车鸣笛判断
    	if (InputString[5] == '1')      //鸣笛
    	{
			whistle();
    	}

    	//小车加减速判断
    	if (InputString[7] == '1')       //加速，每次加5
    	{
			CarSpeedControl += 50;
      		if (CarSpeedControl > 250)
      		{
        		CarSpeedControl = 250;
      		}
		}
    	if (InputString[7] == '2')       //减速，每次减50
    	{
			CarSpeedControl -= 50;
      		if (CarSpeedControl < 50)
      		{
        		CarSpeedControl = 50;
			}
    	}
	
    	//舵机左旋右旋判断
		if (InputString[9] == '1')        //舵机旋转到180度
    	{
			servo_appointed_detection(180);
    	}
    	if (InputString[9] == '2')        //舵机旋转到0度
    	{
      		servo_appointed_detection(0);
    	}

    	//点灯判断
    	if (InputString[13] == '1')       //七彩灯亮白色
    	{
      		color_led_pwm(255, 255, 255);
    	}
    	else if (InputString[13] == '2')  //七彩灯亮红色
    	{
      		color_led_pwm(255, 0, 0);
    	}
    	else if (InputString[13] == '3')  //七彩灯亮绿灯
    	{
      		color_led_pwm(0, 255, 0);
    	}
    	else if (InputString[13] == '4')  //七彩灯亮蓝灯
    	{
      		color_led_pwm(0, 0, 255);
    	}
		else if (InputString[13] == '5')  //七彩灯亮青灯
    	{
      		color_led_pwm(0, 255, 255);
    	}
		else if (InputString[13] == '6')  //七彩灯亮品红
    	{
      		color_led_pwm(255, 0, 255);
    	}
		else if (InputString[13] == '7')  //七彩灯亮黄灯
    	{
      		color_led_pwm(255, 255, 0);
    	}
		else if (InputString[13] == '8')  //七彩灯灭掉
    	{
      		color_led_pwm(0, 0, 0);
    	}


    	//灭火判断
    	if (InputString[15] == '1')       //灭火
    	{
			//OutfirePin = ~OutfirePin;
			if(g_fanonoff == 0)
			{
				g_fanonoff = 1;
				push_val_fan = 80;  //速度可调，保证电池电源够用
			}
			else
			{
				g_fanonoff = 0;
				push_val_fan = 0;
			}
    	}

    	//舵机归为判断
    	if (InputString[17] == '1')      //舵机旋转到90度
    	{
      		servo_appointed_detection(90);
    	}

    	//小车的前进,后退,左转,右转,停止动作
    	if (g_CarState != enTLEFT && g_CarState != enTRIGHT)
    	{
      		switch (InputString[1])
      		{
        		case run_car:   g_CarState = enRUN;  break;
        		case back_car:  g_CarState = enBACK;  break;
        		case left_car:  g_CarState = enLEFT;  break;
        		case right_car: g_CarState = enRIGHT; break;
        		case stop_car:  g_CarState = enSTOP;  break;
        		default: g_CarState = enSTOP; break;
      		}
    	}
    	memset(InputString, 0x00, sizeof(InputString));                        //清空串口数据
    	NewLineReceived = 0;												   //串口接收完成标志位

    	//根据小车状态做相应的动作
    	switch (g_CarState)
    	{
      		case enSTOP: brake(); break; 										//停止
      		case enRUN: run(CarSpeedControl); break;							//前进
      		case enLEFT: left(CarSpeedControl); break;							//左转
      		case enRIGHT: right(CarSpeedControl); break;						//右转
      		case enBACK: back(CarSpeedControl); break;							//后退
      		case enTLEFT: spin_left(CarSpeedControl, CarSpeedControl); break;	//原地左转
      		case enTRIGHT: spin_right(CarSpeedControl, CarSpeedControl); break;	//原地右转
      		default: brake(); break;
    	}
  	}
}


/**
* Function       serial_data_postback
* @author        Danny
* @date          2017.08.16
* @brief         将采集的传感器数据通过串口传输给蓝牙APP显示
* @param[in]     void
* @retval        void
* @par History   无
*/
void serial_data_postback()
{
	//小车超声波传感器采集的信息发给上位机显示
  	//打包格式如:
  	//          超声波 电压  灰度  巡线  红外避障 寻光
  	//$4WD,CSB120,PV8.3,GS214,LF1011,HW11,GM11#
  	char *p= ReturnTemp;
  	char str[10];
  	unsigned int distance = 0;

  	memset(ReturnTemp, 0, sizeof(ReturnTemp));	   //初始化所定义的数组，用来存放返回值
  	memset(str, 0x00, 10);	   //相当于memset(str, 0, 10); 初始化所定义的数组，用来存放数据

  	//超声波
  	distance = measure_Distance();	       // 调用超声波测距函数
  	sprintf(str, "%d", distance);		   //打印出字符串
  	strcat(p, "$4WD,CSB");			       //将指针P所指的字符串与$4WD,CSB连接
  	strcat(p, str);					       //将指针P所指的字符串与数组str中的字符串连接

  	//电压
  	strcat(p, ",PV8.4");				   //将指针P所指的字符串与,PV8.4连接

  	//灰度
  	strcat(p, ",GS0");				   	   //将指针P所指的字符串与,GS0连接

  	//巡线
  	strcat(p, ",LF");					   //将指针P所指的字符串与,LF连接
  	track_test();						   // 调用循迹模式引脚测试函数
  	strcat(p, infrared_track_value);	   //将指针P所指的字符串与数组infrared_track_value中的字符串连接
										   
  	//红外避障
  	strcat(p, ",HW");					   //将指针P所指的字符串与,HW连接
  	infrared_avoid_test();				   // 调用红外避障模式引脚测试函数
  	strcat(p,infrared_avoid_value);		   //将指针P所指的字符串与数组infrared_avoid_value中的字符串连接

  	//寻光
  	strcat(p, ",GM");					   //将指针P所指的字符串与,GM连接
  	follow_light_test();				   // 调用寻光模式引脚测试函数
  	strcat(p, LDR_value);				   //将指针P所指的字符串与数组LDR_value中的字符串连接
  	strcat(p, "#");						   //将指针P所指的字符串与#连接

  	//将ReturnTemp所指的内容写入到串口设备中  
  	return;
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
   SBUF = dat;	          //把数据放到SBUF中
   while(TI == 0);	      //未发送完毕就等待
   TI=0;                  //发送完毕后，要把TI重置0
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
	while(*str != '\0')		     //判断指针str是否指向字符串的末尾
	{
	   uart_send_byte(*str);     //往串口上发送字符串
	   str++;					 //指针自增，按照一个字节一个字节发送字符串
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
  	SCON=0x50;      //[bit6:5]SM1 SM2 = 1 0;[bit4]REN=1
  	AUXR=0x11;      //[bit4]BRTR=1,允许独立波特率发生器运行;[bit0]SIBRS=1,
                    //独立波特率作为串口1的波特率发生器，此时定时器1释放
	BRT=0XFD;       //独特波特率发生器定时器（产生波特率9600）
  	ES=1;			//开串口中断
  	EA=1;			//开总中断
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
void serial_IRQHandler(void) interrupt 4 using 1  //串行口中断，第一组寄存器
{
	unsigned char date = 0;
  	if(RI)
  	{
    	RI=0;					       //清除接收中断标志位
		date=SBUF;				       //串行口接收到的数据
		if(date == '$')
		{
	  		StartBit = 1;		       //协议开始
	  		g_num = 0;
		}
		if(StartBit == 1)
		{
			InputString[g_num]=date;   //将接收到的数据存储到定义的数组中
		}
		if(StartBit == 1 && date == '#')
		{
	  		NewLineReceived = 1;	   //串口接收完成标志
	  		StartBit = 0;			   //协议关闭
	  		g_packnum = g_num;		   
		}
		g_num++;					    //g_num自增
		if(g_num >= 80)
		{
			g_num=0;				    //将g_num清零
			StartBit=0;
			NewLineReceived=0;		    //串口接收完成标志
		}
  	}
}