#ifndef __COLORLED_H__
#define __COLORLED_H__

extern unsigned char Rednum;
extern unsigned char Greennum;
extern unsigned char Bluenum;
extern unsigned char ledRnum;
extern unsigned char ledGnum;
extern unsigned char ledBnum;


void ColorLED_Init();
void ledRPwmWrite();
void ledGPwmWrite();
void ledBPwmWrite();

void color_led_pwm(unsigned char v_ired, unsigned char v_igreen, unsigned char v_iblue);//点亮相应颜色的灯
void Update_ColorPWM();



#endif