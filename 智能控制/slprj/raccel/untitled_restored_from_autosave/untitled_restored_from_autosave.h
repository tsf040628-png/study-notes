#ifndef RTW_HEADER_untitled_restored_from_autosave_h_
#define RTW_HEADER_untitled_restored_from_autosave_h_
#ifndef untitled_restored_from_autosave_COMMON_INCLUDES_
#define untitled_restored_from_autosave_COMMON_INCLUDES_
#include <stdlib.h>
#include "rtwtypes.h"
#include "sigstream_rtw.h"
#include "simtarget/slSimTgtSigstreamRTW.h"
#include "simtarget/slSimTgtSlioCoreRTW.h"
#include "simtarget/slSimTgtSlioClientsRTW.h"
#include "simtarget/slSimTgtSlioSdiRTW.h"
#include "simstruc.h"
#include "fixedpoint.h"
#include "raccel.h"
#include "slsv_diagnostic_codegen_c_api.h"
#include "rt_logging_simtarget.h"
#include "dt_info.h"
#include "ext_work.h"
#endif
#include "untitled_restored_from_autosave_types.h"
#include "rt_nonfinite.h"
#include "rtGetInf.h"
#include <stddef.h>
#include "rtw_modelmap_simtarget.h"
#include "rt_defines.h"
#include <string.h>
#define MODEL_NAME untitled_restored_from_autosave
#define NSAMPLE_TIMES (4) 
#define NINPUTS (0)       
#define NOUTPUTS (0)     
#define NBLOCKIO (32) 
#define NUM_ZC_EVENTS (0) 
#ifndef NCSTATES
#define NCSTATES (7)   
#elif NCSTATES != 7
#error Invalid specification of NCSTATES defined in compiler command
#endif
#ifndef rtmGetDataMapInfo
#define rtmGetDataMapInfo(rtm) (*rt_dataMapInfoPtr)
#endif
#ifndef rtmSetDataMapInfo
#define rtmSetDataMapInfo(rtm, val) (rt_dataMapInfoPtr = &val)
#endif
#ifndef IN_RACCEL_MAIN
#endif
typedef struct { real_T outputMFCache [ 1515 ] ; real_T jsclw05yf0 ; real_T
drymzmemf4 ; real_T ltrb204k1w ; real_T ldwwyo3o25 ; real_T mtvvtdqwk5 ;
real_T gpdvvyaby1 ; real_T hz2wgwxoa5 ; real_T etz5njaqfp ; real_T hngztjhkol
; real_T elrthksloo ; real_T i41r53b3ju ; real_T eh4nyf5bdn ; real_T
pvogxpbsih ; real_T k2bfjvueof ; real_T pb3vqurutu ; real_T fs1dio0yp4 ;
real_T eor4kmm2nl ; real_T o4fpfrvjxs ; real_T ox0hoywkvi ; real_T imnnlx3wl2
; real_T at0xdo0olv ; real_T cs0wy2j3td ; real_T i4argl4jpf ; real_T
cggo2h024o ; real_T cdc0sw135r ; real_T epmjk4quew ; real_T nuk1jkczgb ;
real_T mhvkogj2rx ; real_T fr4h5dj54d [ 3 ] ; } B ; typedef struct { real_T
kzfexk543o ; real_T d5ovpgbbxe ; real_T a22apqi3ai ; real_T ghz0qro33b ;
struct { void * LoggedData [ 2 ] ; } imd2oqrndn ; struct { void * LoggedData
; } j2bw4bp2vk ; struct { void * LoggedData ; } evevfvdzf5 ; struct { void *
LoggedData ; } lzw1sxfrv3 ; struct { void * LoggedData ; } oi0knss4le ;
struct { void * LoggedData [ 3 ] ; } lvqgqcs4ge ; int32_T lj0mic5juo ;
int32_T dxhtw3ep3w ; int32_T oikqjribe0 ; int_T jhwgseoyer ; uint8_T
iop4i2vmt2 ; uint8_T k5ym2fb3nr ; uint8_T mogdnovftd ; boolean_T p2hjggzkmk ;
boolean_T c1lxfslze5 ; boolean_T i3nm41lwbv ; } DW ; typedef struct { real_T
h3syypil3x [ 2 ] ; real_T jd3u31j0d4 [ 2 ] ; real_T mps1g4qw5x ; real_T
ho51nuolf0 ; real_T l1swib0cik ; } X ; typedef struct { real_T h3syypil3x [ 2
] ; real_T jd3u31j0d4 [ 2 ] ; real_T mps1g4qw5x ; real_T ho51nuolf0 ; real_T
l1swib0cik ; } XDot ; typedef struct { boolean_T h3syypil3x [ 2 ] ; boolean_T
jd3u31j0d4 [ 2 ] ; boolean_T mps1g4qw5x ; boolean_T ho51nuolf0 ; boolean_T
l1swib0cik ; } XDis ; typedef struct { real_T h3syypil3x [ 2 ] ; real_T
jd3u31j0d4 [ 2 ] ; real_T mps1g4qw5x ; real_T ho51nuolf0 ; real_T l1swib0cik
; } CStateAbsTol ; typedef struct { real_T h3syypil3x [ 2 ] ; real_T
jd3u31j0d4 [ 2 ] ; real_T mps1g4qw5x ; real_T ho51nuolf0 ; real_T l1swib0cik
; } CXPtMin ; typedef struct { real_T h3syypil3x [ 2 ] ; real_T jd3u31j0d4 [
2 ] ; real_T mps1g4qw5x ; real_T ho51nuolf0 ; real_T l1swib0cik ; } CXPtMax ;
typedef struct { real_T nupjifqa2e ; } ZCV ; typedef struct {
rtwCAPI_ModelMappingInfo mmi ; } DataMapInfo ; struct P_ { real_T
PIDController_D ; real_T PIDController_I ; real_T
PIDController_InitialConditionForFilter ; real_T
PIDController_InitialConditionForIntegrator ; real_T PIDController_N ; real_T
PIDController_P ; real_T OutputSamplePoints_Value [ 303 ] ; real_T
TransferFcn_A [ 2 ] ; real_T TransferFcn_C [ 2 ] ; real_T Step_Time ; real_T
Step_Y0 ; real_T Step_YFinal ; real_T SignalGenerator_Amplitude ; real_T
SignalGenerator_Frequency ; real_T TransferFcn1_A [ 2 ] ; real_T
TransferFcn1_C [ 2 ] ; real_T Gain3_Gain ; real_T Gain_Gain ; real_T
Gain1_Gain ; real_T Integrator_IC ; real_T Gain2_Gain ; real_T Gain5_Gain ;
real_T Constant_Value ; real_T Constant1_Value ; real_T Constant2_Value ; } ;
extern const char_T * RT_MEMORY_ALLOCATION_ERROR ; extern B rtB ; extern X
rtX ; extern DW rtDW ; extern P rtP ; extern mxArray *
mr_untitled_restored_from_autosave_GetDWork ( ) ; extern void
mr_untitled_restored_from_autosave_SetDWork ( const mxArray * ssDW ) ; extern
mxArray * mr_untitled_restored_from_autosave_GetSimStateDisallowedBlocks ( )
; extern const rtwCAPI_ModelMappingStaticInfo *
untitled_restored_from_autosave_GetCAPIStaticMap ( void ) ; extern SimStruct
* const rtS ; extern DataMapInfo * rt_dataMapInfoPtr ; extern
rtwCAPI_ModelMappingInfo * rt_modelMapInfoPtr ; void MdlOutputs ( int_T tid )
; void MdlOutputsParameterSampleTime ( int_T tid ) ; void MdlUpdate ( int_T
tid ) ; void MdlTerminate ( void ) ; void MdlInitializeSizes ( void ) ; void
MdlInitializeSampleTimes ( void ) ; SimStruct * raccel_register_model (
ssExecutionInfo * executionInfo ) ;
#endif
