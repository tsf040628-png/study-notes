/****************************************************************
 NAME: u2440mon.c
 DESC: u2440mon entry point,menu,download
 ****************************************************************/
 
 
 //还需要整定下棋的功能，整体联调一下，发现一下BUG
 //两个棋子的图片还需要整理  刷新的图标没有
 //五子棋的功能的选择画面没有
 //测试按键更换的功能
 
 
#define	GLOBAL_CLK		1

#include <stdlib.h>
#include <string.h>
#include "def.h"
#include "option.h"
#include "2440addr.h"
#include "2440lib.h"
#include "2440slib.h"
#include "mmu.h"
#include "profile.h"
#include "memtest.h"

extern char Image$$RO$$Limit[];
extern char Image$$RO$$Base[];
extern char Image$$RW$$Limit[];
extern char Image$$RW$$Base[];
extern char Image$$ZI$$Limit[];
extern char Image$$ZI$$Base[];

	extern unsigned char P1[];			//选择功能背景	480*272
	extern unsigned char P2[];			//童话背景		480*272
	extern unsigned char P3[];			//书功能选择	60*60
	extern unsigned char P4[];			//钢琴功能选择	60*60
	extern unsigned char P5[];			//打地鼠功能选择60*60
	extern unsigned char P6[];			//五子棋功能选择60*60
	extern unsigned char P7[];			//童话背景		480*272
	extern unsigned char P8[];			//童话背景		480*272
	extern unsigned char P9[];			//屏保		480*272
	extern unsigned char P10[];			//琴键			480*136
	extern unsigned char P11[];			//游戏背景		480*272
	extern unsigned char P12[];			//开机画面		480*272
	extern unsigned char P13[];			//被打地鼠		80*45
	extern unsigned char P14[];			//地鼠			80*45
	extern unsigned char P15[];			//返回键		30*30
	extern unsigned char pan[];			//棋盘			272*272
	extern unsigned char black[];			//黑色			17*17
	extern unsigned char white[];			//白色			17*17
	extern unsigned char musics[];     //音乐选择    60*60 
	extern unsigned char h3[];
	extern unsigned char h5[];
	extern unsigned char znpa[];
	extern unsigned char ctznl[];
	extern unsigned char zbth[];
	extern unsigned char picture[];     //相册     60*60
	
	extern unsigned char P19[];			//兰花草			17*17
		
	extern unsigned char bmp1[];
	extern unsigned char bmp2[];
	extern unsigned char bmp3[];
	extern unsigned char bmp4[];
	extern unsigned char bmp5[];
	extern unsigned char bmp6[];
	extern unsigned char bmp11[];
	extern unsigned char bmp22[];
	extern unsigned char bmp33[];
	extern unsigned char bmp44[];
	extern unsigned char bmp55[];
	extern unsigned char bmp66[];
	
		
		
	extern unsigned char SONG1[];
	extern unsigned char SONG2[];
	extern unsigned char SONG3[];
	extern unsigned char SONG4[];
	extern unsigned char SONG5[];		
	extern unsigned char SONG6[];
	extern unsigned char SONG7[];
	extern unsigned char SONG8[];

void Isr_Init(void);					
void HaltUndef(void);
void HaltSwi(void);
void HaltPabort(void);
void HaltDabort(void);
void ClearMemory(void);


void Clk0_Enable(int clock_sel);		
void Clk1_Enable(int clock_sel);
void Clk0_Disable(void);
void Clk1_Disable(void);









//*********************************************************************//
//程序初始化

int count=0;
volatile int xdata, ydata;			//触摸屏坐标
void __irq AdcTsAuto(void);
void Paint_Bmp(int x0,int y0,int h,int l,unsigned char bmp[]);
void music_play(unsigned char * music ,int a );					//放歌
void RTC_Time_Set( void );										//时钟初始化







int mode_my=0;							//状态变量
/*
0 时钟画面
1 选择功能画面
2 写字板
3 音乐诗
4 钢琴
5 游戏
*/
int delay_time=0,x_old;				//自动封面
int colour=0;						//全局变量
int key_my=0;						//按键读取
int b=0;							//钢琴按键初始化

int wite_out=0;

/*
int a=0;							//色板小块初始化
char xianshi[1024]={};
int jisuanqi=0;
char xianshi_base[15]={'%','0','.','=','1','2','3','+','4','5','6','-','7','8','9'};
int jisuanqi_output=0;				//用于计数存放字符串
int priority(char ch);				//中间函数
int jisan(char * opt);				//计算函数
char opt[1024]={0};					//要计算的字符串
*/

int mode_poem=0;					//诗歌翻页
int move[10]={3,6,4,2,5,8,7,9,7,5};
int i_time=0;

U16 year ;
U8 month, day ;		// week
U8 hour, minute, second ;

int number=0;
int dishu_number[25]={5,6,4,3,5,7,3,2,8,6,2,6,7,4,5,7,2,1,0,6,4,1,4,5,7};

int dishu_placeX[9]={45,98,153,40,98,149,32,97,168};			//地鼠出现位置
int dishu_placeY[9]={10,10,10, 51,51,51, 95,95,95};				

int dishu_fanweiXA[9]={247,247,247,420,420,420,660,660,660};			//地鼠点击范围
int dishu_fanweiYA[9]={640,450,220,640,450,220,640,450,220};
int dishu_fanweiXB[9]={420,420,420,660,660,660,850,850,850};			//地鼠点击范围
int dishu_fanweiYB[9]={824,640,450,824,640,450,824,640,450};

int gangqing[21]={0x60,0x55,0x4c,0x48,0x40,0x39,0x33,0x30,0x2b,
0x26,0x24,0x20,0x1c,0x19,0x18,0x15,0x13,0x12,0x10,0x0e,0x0b};

U8 key;				//按键

//               0  1  2   3  4  5  6  7    8   9   10  11  12  13  14 
int qipan_X[15]={53,62,71,80,89,98,107,116,124,133,142,151,160,169,178};
int qipan_Y[15]={2 ,11,20,29,38,47,56 ,65 ,74 ,82 ,91 ,99 ,108,117,126};

//                    0    1   2   3   4   5   6   7   8   9   10  11  12  13  14
int qipan_TOUCHX[15]={175,225,275,325,375,425,475,525,575,625,675,725,775,825,875};  //50
int qipan_TOUCHY[15]={755,721,687,653,619,585,551,517,483,449,415,381,347,313,279};  //34

int qipanX=0,qipanY=0,qipanXget=0,qipanYget=0;
//*********************************************************************//



extern void Lcd_TFT_Init(void);				//屏幕
extern void Lcd_TFT_Test( void ) ;			//屏幕测试程序
//extern void Test_Touchpanel(void) ;		//触摸屏测试
extern void Test_Adc(void) ;				//ADC测试
extern void KeyScan_Test(void) ;			//按键测试
extern void RTC_Display(void) ;				//时钟
extern void Test_IrDA_Tx(void) ;			//
extern void PlayMusicTest(void) ;			//放歌
extern void RecordTest( void ) ;			//声音记录
extern void Test_Iic(void) ;
extern void Test_SDI(void) ;
extern void Camera_Test( void ) ;

volatile U32 downloadAddress;

void (*restart)(void)=(void (*)(void))0x0;

volatile unsigned char *downPt;
volatile U32 downloadFileSize;
volatile U16 checkSum;
volatile unsigned int err=0;
volatile U32 totalDmaCount;

volatile int isUsbdSetConfiguration;

int download_run=0;
U32 tempDownloadAddress;
int menuUsed=0;

extern char Image$$RW$$Limit[];
U32 *pMagicNum=(U32 *)Image$$RW$$Limit;
int consoleNum;

static U32 cpu_freq;
static U32 UPLL;
static void cal_cpu_bus_clk(void)
{
	U32 val;
	U8 m, p, s;
	
	val = rMPLLCON;
	m = (val>>12)&0xff;
	p = (val>>4)&0x3f;
	s = val&3;

	//(m+8)*FIN*2 不要超出32位数!
	FCLK = ((m+8)*(FIN/100)*2)/((p+2)*(1<<s))*100;
	
	val = rCLKDIVN;
	m = (val>>1)&3;
	p = val&1;	
	val = rCAMDIVN;
	s = val>>8;
	
	switch (m) {
	case 0:
		HCLK = FCLK;
		break;
	case 1:
		HCLK = FCLK>>1;
		break;
	case 2:
		if(s&2)
			HCLK = FCLK>>3;
		else
			HCLK = FCLK>>2;
		break;
	case 3:
		if(s&1)
			HCLK = FCLK/6;
		else
			HCLK = FCLK/3;
		break;
	}
	
	if(p)
		PCLK = HCLK>>1;
	else
		PCLK = HCLK;
	
	if(s&0x10)
		cpu_freq = HCLK;
	else
		cpu_freq = FCLK;
		
	val = rUPLLCON;
	m = (val>>12)&0xff;
	p = (val>>4)&0x3f;
	s = val&3;
	UPLL = ((m+8)*FIN)/((p+2)*(1<<s));
	UCLK = (rCLKDIVN&8)?(UPLL>>1):UPLL;
}


/*void Temp_function() { Uart_Printf("\nPlease input 1-11 to select test!!!\n"); }

struct {
	void (*fun)(void);
	char *tip;
	}CmdTip[] = {
				{ Temp_function, "Please input 1-11 to select test" } ,
				{ BUZZER_PWM_Test, "Test PWM" } ,
				{ RTC_Display, "RTC time display" } ,
				{ Test_Adc, "Test ADC" } ,
				{ KeyScan_Test, "Test interrupt and key scan" } ,
				{ Test_Touchpanel, "Test Touchpanel" } ,
				{ Lcd_TFT_Test, "Test TFT LCD" } ,
				{ Test_Iic, "Test IIC EEPROM" } ,
				{ PlayMusicTest, "UDA1341 play music" } ,
				{ RecordTest, "UDA1341 record voice" } ,
				{ Test_SDI, "Test SD Card" } ,
				{ Camera_Test, "Test CMOS Camera"},
				{ 0, 0}						
			};
*/




void Main(void)
{
	char *mode;
	int i;
	U8 key;
	U32 mpll_val = 0 ;
	//U32 divn_upll = 0 ;
    U32 pix_x,pix_y;  
	#if ADS10   
//	__rt_lib_init(); //for ADS 1.0
	#endif

	Port_Init();
	
	Isr_Init();
	
	i = 2 ;	//don't use 100M!
	switch ( i ) {
	case 0:	//200
		key = 12;
		mpll_val = (92<<12)|(4<<4)|(1);
		break;
	case 1:	//300
		key = 13;
		mpll_val = (67<<12)|(1<<4)|(1);
		break;
	case 2:	//400
		key = 14;
		mpll_val = (92<<12)|(1<<4)|(1);
		break;
	case 3:	//440!!!
		key = 14;
		mpll_val = (102<<12)|(1<<4)|(1);
		break;
	default:
		key = 14;
		mpll_val = (92<<12)|(1<<4)|(1);
		break;
	}
	
	//init FCLK=400M, so change MPLL first
	ChangeMPllValue((mpll_val>>12)&0xff, (mpll_val>>4)&0x3f, mpll_val&3);
	ChangeClockDivider(key, 12);
	cal_cpu_bus_clk();
	
	consoleNum = 0;	// Uart 1 select for debug.						//串口初始化
	Uart_Init( 0,115200 );
	Uart_Select( consoleNum );
	
	

									
	
	Uart_SendByte('\n');
	Uart_Printf("<***************************************>\n");
	Uart_Printf("               TQ2440 Test Program\n");
	Uart_Printf("                www.embedsky.net\n");
//	Uart_Printf("      Build time is: %s  %s\n", __DATE__ , __TIME__  );
	Uart_Printf("<***************************************>\n");

	rMISCCR=rMISCCR&~(1<<3); // USBD is selected instead of USBH1 
	rMISCCR=rMISCCR&~(1<<13); // USB port 1 is enabled.


	rDSC0 = 0x2aa;
	rDSC1 = 0x2aaaaaaa;
	//Enable NAND, USBD, PWM TImer, UART0,1 and GPIO clock,
	//the others must be enabled in OS!!!
	rCLKCON = 0xfffff0;

	MMU_Init();	

	pISR_SWI=(_ISR_STARTADDRESS+0xf0);	//for pSOS

	Led_Display(0x66);

	mode="DMA";

	Clk0_Disable();
	Clk1_Disable();
	
	mpll_val = rMPLLCON;

//**************************************************************************************//
	RTC_Time_Set();		//时钟初始化
	Lcd_TFT_Init();		// LCD 初始化
	
	download_run=1; //The default menu is the Download & Run mode.
/*按键部分ADC初始化*/	
	rADCDLY=50000;                  //Normal conversion mode delay about (1/3.6864M)*50000=13.56ms
	rADCCON=(1<<14)+(9<<6);   //ADCPRS En, ADCPRS Value

//	Uart_Printf("\nTouch Screen test\n");

	rADCTSC=0xd3;  //Wfait,XP_PU,XP_Dis,XM_Dis,YP_Dis,YM_En

	pISR_ADC = (int)AdcTsAuto;
	rINTMSK=~BIT_ADC;       //ADC Touch Screen Mask bit clear
	rINTSUBMSK=~(BIT_SUB_TC);

//开机画面
	Paint_Bmp(0, 0, 480, 272, h5);		//早教机开机画面
	Lcd_printf(195,250, 0x0000,(0x1c<<11) | (0x1f<<5) | (0),1, "  鸿蒙系统  ");
	music_play(SONG5 ,16 );			//开机音乐
	Buzzer_Stop();
	Delay(3000);
	mode_my=0;
	while(1)
	{
		while(mode_my==0){						//等待画面
		
			Paint_Bmp(0, 0, 480, 272, h3);		//等待屏保
			
			rRTCCON = 1 ;		//RTC read and write enable
			year = 0x2000+rBCDYEAR  ;		//年
			month = rBCDMON  ;		//月
			day = rBCDDATE  ;		//日	
			hour = rBCDHOUR  ;		//小时
			minute = rBCDMIN  ;		//分
			second = rBCDSEC  ;		//秒
			rRTCCON &= ~1 ;		//RTC read and write disable
			
			// 动态显示时间
			if(i_time<12)
				Lcd_printf(0+(i_time++)*40,0+(i_time)*23, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),1,"%04x-%02x-%02x %02x:%02x:%02x\n", year, month, day, hour, minute, second );
			if(i_time>=12){
				Lcd_printf(0+((i_time++)-12)*40,272-(i_time-11)*23, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),1,"%04x-%02x-%02x %02x:%02x:%02x\n", year, month, day, hour, minute, second );
				if(i_time>=26) i_time=0;
			}
			Delay(1000);
			//检测状态变化
			if(xdata!=x_old){
				mode_my=1;
				b=0;xdata=0;ydata=0;
				
			}
			x_old=xdata;
		}
		
		if(mode_my==1){
			if(b==0){
				xdata=0;		//清鼠标位置
				ydata=0;
				//显示各个功能选项图片和解释
				Beep(2000,200);
				delay_time=0;
				Paint_Bmp(0, 0, 480, 272, P1);//田野
				Paint_Bmp(105 , 25, 165, 85 , P4);//钢琴
				Paint_Bmp(200, 85, 260, 145, P3);//书
				Paint_Bmp(200, 25, 260, 85 , P6);//五子棋
				Paint_Bmp(105 , 85, 165, 145, P5);//打地鼠
				Paint_Bmp(15 , 85, 75, 145, musics);//音乐
				Paint_Bmp(15 , 25, 75, 85, picture);//相册
				
				
				b=1;
			}
												//等待按下
				if(xdata<440&&xdata>200&&ydata<316&&ydata>0)	//左下  最大X=900 Y=950
			{	mode_my=2;//五子棋
				Uart_Printf("\nmode2\n");
				Beep(2000,200);
				b=0;xdata=0;ydata=0;
			}
			if(xdata>440&&xdata<880&&ydata<316&&ydata>0)	//左上
			{	mode_my=3;//音乐诗
				Uart_Printf("\nmode3\n");
				Beep(2000,200);
				b=0;xdata=0;ydata=0;
			}
			if(xdata<440&&xdata>0&&ydata>317&&ydata<633)	//中下
			{	mode_my=4;//钢琴
				Uart_Printf("\nmode4\n");
				Beep(2000,200);
				b=0;xdata=0;ydata=0;
			}
			if(xdata>440&&xdata<880&&ydata>317&&ydata<633)	//中上
			{	mode_my=5;//游戏
				Uart_Printf("\nmode5\n");
				Beep(2000,200);
				b=1;xdata=0;ydata=0;number=1;
			}
			
			
			
			if(xdata<440&&xdata>0&&ydata>634&&ydata<950)	//右下
			{	mode_my=6;//相册
				Uart_Printf("\nmode7\n");
				Beep(2000,200);
				b=1;xdata=0;ydata=0;number=1;
			}
			if(xdata>440&&xdata<880&&ydata>634&&ydata<950)	//右上
			{	mode_my=7;//音乐
				Uart_Printf("\nmode7\n");
				Beep(2000,200);
				b=1;xdata=0;ydata=0;number=1;
			}

			
			delay_time++;
			if(delay_time>=999999999){		//无操作时间
				mode_my=0;
				delay_time=0;
			}

		}
		
		if(mode_my==2){			//五子棋
			if(b==0){
			Glib_FilledRectangle(0,0,480,272,0xf0fff011);		//填充
			Paint_Bmp( 52 , 0 , 272+52, 272, pan);		//棋盘
			Paint_Bmp(225, 0, 255, 30, P15);		//返回键
			number=0;
			xdata=0;
			b=1;
			wite_out=0;
			}
			//                    0    1   2   3   4   5   6   7   8   9   10  11  12  13  14
//int qipan_TOUCHX[15]={175,225,275,325,375,425,475,525,575,625,675,725,775,825,875};  //50
//int qipan_TOUCHY[15]={755,721,687,653,619,585,551,517,483,449,415,381,347,313,279};  //34
//23×23  (x,y)=(14,14)  棋子18×18

//int qipan_TOUCHX[15]={175,225,275,325,375,425,475,525,575,625,675,725,775,825,875};  //50
//int qipan_TOUCHY[15]={755,721,687,653,619,585,551,517,483,449,415,381,347,313,279};  //34
//23×23  (x,y)=(14,14)  棋子18×18
//int qipanX=0,qipanY=0,qipanXget=0,qipanYget=0;
			if(xdata>50&&xdata<800&&ydata>50&&ydata<800){						//有效区域内可以下棋
				while(qipanXget==0&&number<=15){
					if(xdata>(qipan_TOUCHX[number]-25)&&xdata<(qipan_TOUCHX[number]+25)){
						qipanY=qipan_Y[number];
						Uart_Printf("Xnumber=%03d\n",number);    //X-position Conversion data            
						number=0;
						qipanXget=1;
						break;
					}
					else number++;
				}
				while(qipanYget==0&&number<=15){
					if(ydata>(qipan_TOUCHY[number]-18)&&ydata<(qipan_TOUCHY[number]+18)){
						qipanX=qipan_X[number];
						Uart_Printf("Ynumber=%03d\n",number);    //X-position Conversion data 
						number=0;
						qipanYget=1;
						break;
					}
					else number++;
				}

				if(qipanXget==1&&qipanYget==1&&wite_out==1){
					Paint_Bmp( qipanX ,qipanY , qipanX+18, qipanY+18, white);		//棋子白色
					wite_out=0;
					qipanXget=0;
					qipanYget=0;
					xdata=0;
					ydata=0;	
				}
				
				if(qipanXget==1&&qipanYget==1&&wite_out==0){	
					Paint_Bmp( qipanX ,qipanY , qipanX+18, qipanY+18, black);		//棋子黑色
					wite_out=1;
					qipanXget=0;
					qipanYget=0;
					xdata=0;
					ydata=0;	
				}
				
				number=0;
				qipanXget=0;
				qipanYget=0;
				xdata=0;
				ydata=0;
				
			}
			number=0;
			if(xdata>800&&xdata<880&&ydata>880&&ydata<940)		//刷新
			{
				b=0;
				xdata=0;
				ydata=0;
			}
			
			
			if(xdata>10&&xdata<200&&ydata>10&&ydata<200)		//退出
			{
				mode_my=1;
				b=0;
				xdata=0;
				ydata=0;
			}
			
		}
		
		if(mode_my==3){			//音乐诗
			Paint_Bmp(225, 0, 255, 30, P15);		//返回键
			KeyScan_Test();	
			
			if(xdata>10&&xdata<200&&ydata>10&&ydata<200)		//退出
			{
				Uart_Printf("\n mode out\n");
				mode_my=1;
				mode_poem=4;
				b=0;
				xdata=0;
				ydata=0;
			}
			
			//if((ydata>475&&ydata<950)||key_my==1)	//左滑
			if(ydata>475&&ydata<950)	//左滑
			{
				mode_poem++;
				Uart_Printf("\n mode+\n");
				if(mode_poem>=3)
					mode_poem=3;
			}
			//if((ydata<475&&ydata>100)||key_my==4)	//右滑
			if(ydata<475&&ydata>200)	//右滑
			{
				mode_poem--;
				Uart_Printf("\n mode-\n");
				if(mode_poem<=0)
					mode_poem=0;
			}
			ydata=0;
			switch(mode_poem){
				case 0:
					Paint_Bmp(0, 0, 480, 272, P1);								//背景图
					Paint_Bmp(225, 0, 255, 30, P15);							//返回键
					Lcd_printf(70,50, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0, "  《春天》");
					Lcd_printf(50,70, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0, "         穆旦");
					Lcd_printf(50,90, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0, "春天是人间的保姆、");
					Lcd_printf(50,110, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0,"带领一切到秋天成熟、");
					Lcd_printf(50,130, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0,"用风和雨，使土地重复。");
					Lcd_printf(50,150, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0,"林间的群鸟于是欢叫，");
					Lcd_printf(50,170, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0,"村外的小河也开始忙碌。");
					music_play(SONG4 ,60 );									//春天在哪里
					if(xdata>10&&xdata<200&&ydata>10&&ydata<200)		//退出
					{
						Uart_Printf("\n mode out\n");
						mode_my=1;
						mode_poem=4;
						b=0;
						xdata=0;
						ydata=0;
						break;
					}	
					xdata==0;
					while(xdata==0)												//等待按键
					break;
				case 1:
					Paint_Bmp(0, 0, 480, 272, P7);								//背景图
					Paint_Bmp(225, 0, 255, 30, P15);		//返回键
					Lcd_printf(70,50, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0, "  《童话》");
					Lcd_printf(50,70, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0, "       　郭风");
					Lcd_printf(50,90, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0, "小野菊坐在篱笆的后面，");
					Lcd_printf(50,110, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0,"侧着头，想到：");
					Lcd_printf(50,130, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0,"我长大了，");
					Lcd_printf(50,150, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0,"要有一把蓝色的遮阳伞；");
					Lcd_printf(50,170, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0,"那时候，我会很好看，");
					Lcd_printf(50,190, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0, "我要和蜜蜂谈话！");
					Lcd_printf(50,210, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0,"站在她旁边的蒲公英，插嘴道：");
					Lcd_printf(50,230, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0,"可是，那有什么好呢？");
					Delay(500);
					music_play(SONG2 ,146 );								//枕边童话
					if(xdata>10&&xdata<200&&ydata>10&&ydata<200)		//退出
					{
						Uart_Printf("\n mode out\n");
						mode_my=1;
						mode_poem=4;
						b=0;
						xdata=0;
						ydata=0;
						break;
					}
					xdata==0;
					while(xdata==0)												//等待按键
					break;
				case 2:
					Paint_Bmp(0, 0, 480, 272, P8);								//背景图
					Paint_Bmp(225, 0, 255, 30, P15);		//返回键
					Lcd_printf(70,50, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0, "  《纸船》");
					Lcd_printf(50,70, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0, "       　冰心");
					Lcd_printf(50,90, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0, "我从不肯妄弃了一张纸，");
					Lcd_printf(50,110, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0,"总是留着--留着，");
					Lcd_printf(50,130, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0,"叠成一只一只很小的船，");
					Lcd_printf(50,150, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0,"在舟上抛下在海里。");
					Lcd_printf(50,170, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0,"有的被天风吹卷到舟中的窗里，");
					Lcd_printf(50,190, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0,"有的被海浪打湿，沾在船头上。");
					Lcd_printf(50,210, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0,"我仍是不灰心的每天的叠着，");
					Lcd_printf(50,230, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0,"总希望有一只能流到我要它到的地方去。");
					Delay(500);
					music_play(SONG3 ,68 );									//世上只有妈妈好
					if(xdata>10&&xdata<200&&ydata>10&&ydata<200)		//退出
					{
						Uart_Printf("\n mode out\n");
						mode_my=1;
						mode_poem=4;
						b=0;
						xdata=0;
						ydata=0;
						break;
					}
					xdata==0;
					while(xdata==0)												//等待按键
					break;
				case 3:
					Paint_Bmp(0, 0, 480, 272, P19);								//背景图
					Paint_Bmp(225, 0, 255, 30, P15);		//返回键
					Lcd_printf(70,50, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0, "                 《兰花草》");
					Lcd_printf(50,70, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0, "                             　胡适");
					Lcd_printf(50,90, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0, "我从山中来，带着兰花草。种在小园中，希望花开早。");
					Lcd_printf(50,110, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0,"一日看三回，看得花时过。兰花却依然，苞也无一个。");
					Lcd_printf(50,130, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0,"转眼秋天到，移兰入暖房。朝朝频顾惜，夜夜不相忘。");
					Lcd_printf(50,150, 0x0000,(0x1f<<11) | (0x3f<<5) | (0),0,"期待春花开，能将夙愿偿。满庭花簇簇，添得许多香。");
					Delay(500);
					music_play(SONG1 ,58 );									//兰花草
					if(xdata>10&&xdata<200&&ydata>10&&ydata<200)		//退出
					{
						Uart_Printf("\n mode out\n");
						mode_my=1;
						mode_poem=4;
						b=0;
						xdata=0;
						ydata=0;
						break;
					}
					xdata==0;
					while(xdata==0)												//等待按键
					break;
				case 4:
					break;
			}
			

		}
		
		if(mode_my==4){			//钢琴
			if(b==0){
			Glib_FilledRectangle(0,0,480,272,0xffffffff);		//白色填充
			Paint_Bmp( 0 , 0 , 480, 272, P10);		//钢琴按键
			Paint_Bmp(225, 0, 255, 30, P15);		//返回键
			xdata=0;
			b=1;
			}
										
			if(xdata>450&&xdata<900){
				U32 freq=25000/gangqing[ydata/45];			
	
				rGPBCON &= ~3;			//set GPB0 as tout0, pwm output
				rGPBCON |= 2;
				rTCFG0 &= ~0xff;
				rTCFG0 |= 15;			//prescaler = 15+1
				rTCFG1 &= ~0xf;
				rTCFG1 |= 2;			//mux = 1/8
				rTCNTB0 = (PCLK>>7)/freq;						//改频率
				rTCMPB0 = rTCNTB0*0.03;							//改占空比
				rTCON &= ~0x1f;
				rTCON |= 0xb;			//disable deadzone, auto-reload, inv-off, update TCNTB0&TCMPB0, start timer 0
				rTCON &= ~2;			//clear manual update bit
				Delay(12*0x10);	
				Buzzer_Stop();
				xdata=0;
			}			
				
			if(xdata>10&&xdata<200&&ydata>10&&ydata<200)		//退出
			{
				mode_my=1;
				b=0;
				xdata=0;
				ydata=0;
			}
		}
		
		if(mode_my==5){			//游戏
			Paint_Bmp( 0 , 0 , 480, 272, P11);		//地鼠背景
			Paint_Bmp(225, 0, 255, 30, P15);		//返回键
			Paint_Bmp( dishu_placeX[number] , dishu_placeY[number] ,dishu_placeX[number]+80, dishu_placeY[number]+45, P14);		//地鼠
			xdata=0;
			while(xdata==0){
				if(xdata>dishu_fanweiXA[number]&&xdata<dishu_fanweiXB[number]
				&&ydata>dishu_fanweiYA[number]&&ydata<dishu_fanweiYB[number]){
					Paint_Bmp( dishu_placeX[number] , dishu_placeY[number] , dishu_placeX[number]+80, dishu_placeY[number]+45, P13);		//被打地鼠
					Delay(800);
					break;
				}
				if(xdata>10&&xdata<200&&ydata>10&&ydata<200)		//退出
				{
					Uart_Printf("\n mode out\n");
					mode_my=1;
					b=-1;
					xdata=0;
					ydata=0;
					break;
				}
				else xdata=0;
			}
			number=dishu_number[b++];
			if(b>=24) b=0;
		}
	
 if(mode_my==6){
	  
	  U8 g_type;
	  int n=1;	
	  g_type=get_pix(&pix_x,&pix_y);
	  Lcd_ClearScr(0);
	  while(n){
	  Lcd_ClearScr(0);
				Paint_Bmp(0, 0, 480, 272,bmp1);
				
				Paint_Bmp(225, 0, 255, 30, P15);		//返回键
				xdata=0;
				ydata=0;
		while(xdata==0&&ydata==0);
if(xdata>10&&xdata<200&&ydata>10&&ydata<200)		//退出
				{
					Uart_Printf("\n mode out\n");
					mode_my=1;
					b=0;
					xdata=0;
					ydata=0;
					n=0;
					break;
				}
				Lcd_ClearScr(0);
				Paint_Bmp(0, 0, 480, 272,bmp2);
					Paint_Bmp(225, 0, 255, 30, P15);		//返回键
				xdata=0;
				ydata=0;
		while(xdata==0&&ydata==0);
if(xdata>10&&xdata<200&&ydata>10&&ydata<200)		//退出
				{
					Uart_Printf("\n mode out\n");
					mode_my=1;
					b=0;
					xdata=0;
					ydata=0;
					n=0;
					break;
				}
		Lcd_ClearScr(0);
			Paint_Bmp(0, 0, 480, 272,bmp3);
					Paint_Bmp(225, 0, 255, 30, P15);		//返回键
				xdata=0;
				ydata=0;
		while(xdata==0&&ydata==0);
if(xdata>10&&xdata<200&&ydata>10&&ydata<200)		//退出
				{
					Uart_Printf("\n mode out\n");
					mode_my=1;
					b=0;
					xdata=0;
					ydata=0;
					n=0;
					break;
				}
		Lcd_ClearScr(0);
			Paint_Bmp(0, 0, 480, 272,bmp4);
				
					Paint_Bmp(225, 0, 255, 30, P15);		//返回键
				xdata=0;
				ydata=0;
		while(xdata==0&&ydata==0);
		if(xdata>10&&xdata<200&&ydata>10&&ydata<200)		//退出
				{
					Uart_Printf("\n mode out\n");
					mode_my=1;
					b=0;
					xdata=0;
					ydata=0;
					n=0;
					break;
				}
				Lcd_ClearScr(0);
			Paint_Bmp(0, 0, 480, 272,bmp5);
				
					Paint_Bmp(225, 0, 255, 30, P15);		//返回键
				xdata=0;
				ydata=0;
		while(xdata==0&&ydata==0);
		if(xdata>10&&xdata<200&&ydata>10&&ydata<200)		//退出
				{
					Uart_Printf("\n mode out\n");
					mode_my=1;
					b=0;
					xdata=0;
					ydata=0;
					n=0;
					break;
				}
				Lcd_ClearScr(0);
			Paint_Bmp(0, 0, 480, 272,bmp6);
				
					Paint_Bmp(225, 0, 255, 30, P15);		//返回键
				xdata=0;
				ydata=0;
		while(xdata==0&&ydata==0);
	  if(xdata>10&&xdata<200&&ydata>10&&ydata<200)		//退出
				{
					Uart_Printf("\n mode out\n");
					mode_my=1;
					b=0;
					xdata=0;
					ydata=0;
					n=0;
					break;
				}
	  
	    }
		
		
		
	   }	
		
	    
	    
	    
	    
	    
	    
	    
	    if(mode_my==7){			//音乐
	        
			Paint_Bmp(225, 0, 255, 30, P15);		//返回键
			KeyScan_Test();	
			
	    
			if(xdata>10&&xdata<200&&ydata>10&&ydata<200)		//退出
			{
				Uart_Printf("\n mode out\n");
				mode_my=1;
				mode_poem=4;
				b=0;
				xdata=0;
				ydata=0;
			}
			
			//if((ydata>475&&ydata<950)||key_my==1)	//左滑
			if(ydata>475&&ydata<950)	//左滑
			{
				mode_poem++;
				Uart_Printf("\n mode+\n");
				if(mode_poem>=3)
					mode_poem=3;
			}
			//if((ydata<475&&ydata>100)||key_my==4)	//右滑
			if(ydata<475&&ydata>200)	//右滑
			{
				mode_poem--;
				Uart_Printf("\n mode-\n");
				if(mode_poem<=0)
					mode_poem=0;
			}
			ydata=0;
			switch(mode_poem){
				case 0:
					Paint_Bmp(0, 0, 480, 272,ctznl);
					Paint_Bmp(225, 0, 255, 30, P15);	
					music_play(SONG4 ,58 );									
					if(xdata>10&&xdata<200&&ydata>10&&ydata<200)		//退出
					{
						Uart_Printf("\n mode out\n");
						mode_my=1;
						mode_poem=4;
						b=0;
						xdata=0;
						ydata=0;
						break;
					}	
					xdata==0;
					while(xdata==0)												//等待按键
					break;
				case 1:
					Paint_Bmp(0, 0, 480, 272,zbth);
					Paint_Bmp(225, 0, 255, 30, P15);	
					music_play(SONG2 ,146 );								
					if(xdata>10&&xdata<200&&ydata>10&&ydata<200)		//退出
					{
						Uart_Printf("\n mode out\n");
						mode_my=1;
						mode_poem=4;
						b=0;
						xdata=0;
						ydata=0;
						break;
					}
					xdata==0;
					while(xdata==0)												//等待按键
					break;
				case 2:
					Paint_Bmp(0, 0, 480, 272,znpa);
					Paint_Bmp(225, 0, 255, 30, P15);	
					music_play(SONG8 ,216 );									//世上只有妈妈好
					if(xdata>10&&xdata<200&&ydata>10&&ydata<200)		//退出
					{
						Uart_Printf("\n mode out\n");
						mode_my=1;
						mode_poem=4;
						b=0;
						xdata=0;
						ydata=0;
						break;
					}
					xdata==0;
					while(xdata==0)												//等待按键
					break;
			
				case 3:
					break;
				case 4:
					break;
			}
			

		}
	    
	    
	    
	    
	 
		
		
		
	}	//while(1)结尾	  	


}//MAIN结尾


void __irq AdcTsAuto(void)								//中断中返回按键位置
{
	U32 saveAdcdly;

	if(rADCDAT0&0x8000)
	{
		//Uart_Printf("\nStylus Up!!\n");
		rADCTSC&=0xff;	// Set stylus down interrupt bit
	}
	//else 
		//Uart_Printf("\nStylus Down!!\n");

	rADCTSC=(1<<3)|(1<<2);         //Pull-up disable, Seq. X,Y postion measure.
	saveAdcdly=rADCDLY;
	rADCDLY=40000;                 //Normal conversion mode delay about (1/50M)*40000=0.8ms

	rADCCON|=0x1;                   //start ADC

	while(rADCCON & 0x1);		//check if Enable_start is low
	while(!(rADCCON & 0x8000));        //check if EC(End of Conversion) flag is high, This line is necessary~!!
		
	while(!(rSRCPND & (BIT_ADC)));  //check if ADC is finished with interrupt bit

	xdata=(rADCDAT0&0x3ff);			//X的值 880
 	ydata=(rADCDAT1&0x3ff);			//Y的值 940

	//check Stylus Up Interrupt.
	rSUBSRCPND|=BIT_SUB_TC;
	ClearPending(BIT_ADC);
	rINTSUBMSK=~(BIT_SUB_TC);
	rINTMSK=~(BIT_ADC);
			 
	rADCTSC =0xd3;    //Waiting for interrupt
	rADCTSC=rADCTSC|(1<<8); // Detect stylus up interrupt signal.

	while(1)		//to check Pen-up state
	{
		if(rSUBSRCPND & (BIT_SUB_TC))	//check if ADC is finished with interrupt bit
		{
			//Uart_Printf("Stylus Up Interrupt~!\n");
			break;	//if Stylus is up(1) state
		}
	}	

	Uart_Printf("count=%03d  XP=%04d, YP=%04d\n", count++, xdata, ydata);    //X-position Conversion data            

	rADCDLY=saveAdcdly; 
	rADCTSC=rADCTSC&~(1<<8); // Detect stylus Down interrupt signal.
	rSUBSRCPND|=BIT_SUB_TC;
	rINTSUBMSK=~(BIT_SUB_TC);	// Unmask sub interrupt (TC)     
	ClearPending(BIT_ADC);
}

static void __irq Key_ISR(void)				//按键读取中断函数
{

	U32 r;

	EnterCritical(&r);
	if(rINTPND==BIT_EINT1)
	{
		//Uart_Printf("eint1\n");
		ClearPending(BIT_EINT1);
	}
	if(rINTPND==BIT_EINT4_7)
	{
		ClearPending(BIT_EINT4_7);
		if(rEINTPEND&(1<<4))
		{
			//Uart_Printf("eint4\n");
			rEINTPEND |= 1<< 4;
		}
	}
	if(rINTPND==BIT_EINT0)
	{
		//Uart_Printf("eint0\n");
		ClearPending(BIT_EINT0);
	}
	if(rINTPND==BIT_EINT2)
	{
		//Uart_Printf("eint2\n");
		ClearPending(BIT_EINT2);
	}

	key=Key_Scan();
	if( key == 0xff )
		Uart_Printf( "Interrupt occur... Key is released!\n") ;
	else
		Uart_Printf( "Interrupt occur... K%d is pressed!\n", key) ;

	ExitCritical(&r);
}




void music_play(unsigned char * music ,int a )		//放歌 歌的数组 歌的数量
{
	int Addr=0;
	x_old=xdata;
	while(1){
 		//Temp1=SONG1[Addr++];	    		//频率
		//Temp2=SONG1[Addr++];    	    	//延长时间	    
		U32 freq=25000/music[Addr++];	
	
		rGPBCON &= ~3;			//set GPB0 as tout0, pwm output
		rGPBCON |= 2;
		
		rTCFG0 &= ~0xff;
		rTCFG0 |= 15;			//prescaler = 15+1
		rTCFG1 &= ~0xf;
		rTCFG1 |= 2;			//mux = 1/8

		rTCNTB0 = (PCLK>>7)/freq;						//改频率
		rTCMPB0 = rTCNTB0*0.03;							//改占空比
	
		rTCON &= ~0x1f;
		rTCON |= 0xb;			//disable deadzone, auto-reload, inv-off, update TCNTB0&TCMPB0, start timer 0
		rTCON &= ~2;			//clear manual update bit
						
		Delay(12*music[Addr++]);	
		if(Addr==a||xdata!=x_old){			//触碰自动跳出
			Buzzer_Stop();
			break;
		}
	}	    
		    
}

void Isr_Init(void)
{
	pISR_UNDEF=(unsigned)HaltUndef;
	pISR_SWI  =(unsigned)HaltSwi;
	pISR_PABORT=(unsigned)HaltPabort;
	pISR_DABORT=(unsigned)HaltDabort;
	rINTMOD=0x0;	  // All=IRQ mode
	rINTMSK=BIT_ALLMSK;	  // All interrupt is masked.
}


void HaltUndef(void)
{
	Uart_Printf("Undefined instruction exception!!!\n");
	while(1);
}

void HaltSwi(void)
{
	Uart_Printf("SWI exception!!!\n");
	while(1);
}

void HaltPabort(void)
{
	Uart_Printf("Pabort exception!!!\n");
	while(1);
}

void HaltDabort(void)
{
	Uart_Printf("Dabort exception!!!\n");
	while(1);
}


void ClearMemory(void)
{
	int memError=0;
	U32 *pt;
	
	Uart_Printf("Clear Memory (%xh-%xh):WR",_RAM_STARTADDRESS,HEAPEND);

	pt=(U32 *)_RAM_STARTADDRESS;
	while((U32)pt < HEAPEND)
	{
		*pt=(U32)0x0;
		pt++;
	}
	
	if(memError==0)Uart_Printf("\b\bO.K.\n");
}

void Clk0_Enable(int clock_sel)	
{	// 0:MPLLin, 1:UPLL, 2:FCLK, 3:HCLK, 4:PCLK, 5:DCLK0
	rMISCCR = rMISCCR&~(7<<4) | (clock_sel<<4);
	rGPHCON = rGPHCON&~(3<<18) | (2<<18);
}
void Clk1_Enable(int clock_sel)
{	// 0:MPLLout, 1:UPLL, 2:RTC, 3:HCLK, 4:PCLK, 5:DCLK1	
	rMISCCR = rMISCCR&~(7<<8) | (clock_sel<<8);
	rGPHCON = rGPHCON&~(3<<20) | (2<<20);
}
void Clk0_Disable(void)
{
	rGPHCON = rGPHCON&~(3<<18);	// GPH9 Input
}
void Clk1_Disable(void)
{
	rGPHCON = rGPHCON&~(3<<20);	// GPH10 Input
}

