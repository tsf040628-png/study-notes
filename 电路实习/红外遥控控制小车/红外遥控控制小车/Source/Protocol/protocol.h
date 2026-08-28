

#ifndef __PROTOCOL_H__
#define __PROTOCOL_H__

#include "delay.h"
#include "bsp_gpio.h"
#include "bsp_motor.h"
#include "bsp_servo.h"
#include "bsp_timer.h"
#include "bsp_linewalking.h"
#include "bsp_ultrasonic.h"
#include "usart.h"
#include "bsp_adc.h"


/*小车运行状态枚举*/

enum {

  enSTOP = 0,
  enRUN,
  enBACK,
  enLEFT,
  enRIGHT,
  enTLEFT,
  enTRIGHT

};

extern int g_CarState; //  1前2后3左4右0停止
extern int CarSpeedControl;


void Protocol(void);



#endif
