#include "sensor_test.h"
#include "STC12C5A60S2.H"

//循迹红外引脚定义
//TrackSensorLeftPin1 TrackSensorLeftPin2 TrackSensorRightPin1 TrackSensorRightPin2
//      P1.1               P1.0                 P1.2                  P1.3
sbit TrackSensorLeftPin1  =  P1^1;   //定义左边第一个循迹红外传感器引脚为P1.1
sbit TrackSensorLeftPin2  =  P1^0;   //定义左边第二个循迹红外传感器引脚为P1.0
sbit TrackSensorRightPin1 =  P1^2;   //定义右边第一个循迹红外传感器引脚为P1.2
sbit TrackSensorRightPin2 =  P1^3;   //定义右边第二个循迹红外传感器引脚为P1.3

//定义各个循迹红外引脚采集的数据的变量
unsigned char TrackSensorLeftValue1;
unsigned char TrackSensorLeftValue2;
unsigned char TrackSensorRightValue1;
unsigned char TrackSensorRightValue2;
char infrared_track_value[5] = {0};		  

//红外避障引脚定义
sbit AvoidSensorLeft =  P1^6; //定义左边避障的红外传感器引脚为IN7---P1.6
sbit AvoidSensorRight = P1^4; //定义右边避障的红外传感器引脚为IN5---P1.4

unsigned char LeftSensorValue ;//定义变量来保存红外传感器采集的数据大小
unsigned char RightSensorValue ;
char infrared_avoid_value[3] = {0};

//寻光引脚定义
sbit LdrSensorLeft =  P1^7; //定义左边光敏电阻引脚为IN8---P1.7
sbit LdrSensorRight = P1^5; //定义右边光敏电阻引脚为IN6---P1.5

unsigned char LdrSersorLeftValue ;//定义变量来保存红外传感器采集的数据大小
unsigned char LdrSersorRightValue ;
char LDR_value[3] = {0};

///**
//* Function       track_test
//* @author        Danny
//* @date          2017.08.16
//* @brief         循迹模式引脚测试
//* @param[in]     void
//* @param[out]    void
//* @retval        void
//* @par History   无
//*/
//void track_test()
//{
//  //检测到黑线时循迹模块相应的指示灯亮，端口电平为LOW
//  //未检测到黑线时循迹模块相应的指示灯灭，端口电平为HIGH
//  TrackSensorLeftValue1 = TrackSensorLeftPin1;
//  TrackSensorLeftValue2 = TrackSensorLeftPin2;
//  TrackSensorRightValue1 = TrackSensorRightPin1;
//  TrackSensorRightValue2 = TrackSensorRightPin2;
// 
//  //由于上位机上的逻辑是高电平亮，所以这里我们需要更换逻辑
//  infrared_track_value[0] = ((TrackSensorLeftValue1 == 0)? '1' : '0');
//  infrared_track_value[1] = ((TrackSensorLeftValue2 == 0)? '1' : '0');
//  infrared_track_value[2] = ((TrackSensorRightValue1 == 0)?'1': '0');
//  infrared_track_value[3] = ((TrackSensorRightValue2 == 0)? '1': '0');
//  return;
//}

/**
* Function       infrared_avoid_test
* @author        Danny
* @date          2017.08.16
* @brief         避障红外引脚测试
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
//void infrared_avoid_test()
//{ 
//  //遇到障碍物,红外避障模块的指示灯亮,端口电平为LOW
//  //未遇到障碍物,红外避障模块的指示灯灭,端口电平为HIGH
//  LeftSensorValue  = AvoidSensorLeft;
//  RightSensorValue = AvoidSensorRight;
//  
//  //由于上位机上的逻辑是高电平亮，所以这里我们需要更换逻辑
//  infrared_avoid_value[0]=((LeftSensorValue == 0) ?'1' : '0');
//  infrared_avoid_value[1]=((RightSensorValue == 0) ? '1' : '0');
//  return;
//}

/**
* Function       follow_light_test
* @author        Danny
* @date          2017.08.16
* @brief         寻光引脚测试
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
//void follow_light_test()
//{
//  //遇到光线,寻光模块的指示灯灭,端口电平为HIGH
//  //未遇光线,寻光模块的指示灯亮,端口电平为LOW
//  LdrSersorRightValue = LdrSensorRight;
//  LdrSersorLeftValue  = LdrSensorLeft;
//
//  LDR_value[0]=((LdrSersorLeftValue == 0) ? '0' :  '1');
//  LDR_value[1]=((LdrSersorRightValue == 0)? '0' :  '1');
//  return;
//}
