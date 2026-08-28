#include "untitled_restored_from_autosave.h"
#include "rtwtypes.h"
#include "mwmathutil.h"
#include <string.h>
#include "untitled_restored_from_autosave_private.h"
#include "rt_logging_mmi.h"
#include "untitled_restored_from_autosave_capi.h"
#include "untitled_restored_from_autosave_dt.h"
extern void * CreateDiagnosticAsVoidPtr_wrapper ( const char * id , int nargs
, ... ) ; extern ssExecutionInfo gblExecutionInfo ; RTWExtModeInfo *
gblRTWExtModeInfo = NULL ; void raccelForceExtModeShutdown ( boolean_T
extModeStartPktReceived ) { if ( ! extModeStartPktReceived ) { boolean_T
stopRequested = false ; rtExtModeWaitForStartPkt ( gblRTWExtModeInfo , 3 , &
stopRequested ) ; } rtExtModeShutdown ( 3 ) ; }
#include "slsv_diagnostic_codegen_c_api.h"
#include "slsa_sim_engine.h"
#ifdef RSIM_WITH_SOLVER_MULTITASKING
boolean_T gbl_raccel_isMultitasking = 1 ;
#else
boolean_T gbl_raccel_isMultitasking = 0 ;
#endif
boolean_T gbl_raccel_tid01eq = 0 ; int_T gbl_raccel_NumST = 4 ; const char_T
* gbl_raccel_Version = "23.2 (R2023b) 01-Aug-2023" ; void
raccel_setup_MMIStateLog ( SimStruct * S ) {
#ifdef UseMMIDataLogging
rt_FillStateSigInfoFromMMI ( ssGetRTWLogInfo ( S ) , & ssGetErrorStatus ( S )
) ;
#else
UNUSED_PARAMETER ( S ) ;
#endif
} static DataMapInfo rt_dataMapInfo ; DataMapInfo * rt_dataMapInfoPtr = &
rt_dataMapInfo ; rtwCAPI_ModelMappingInfo * rt_modelMapInfoPtr = & (
rt_dataMapInfo . mmi ) ; int_T enableFcnCallFlag [ ] = { 1 , 1 , 1 , 1 } ;
const char * raccelLoadInputsAndAperiodicHitTimes ( SimStruct * S , const
char * inportFileName , int * matFileFormat ) { return
rt_RAccelReadInportsMatFile ( S , inportFileName , matFileFormat ) ; }
#include "simstruc.h"
#include "fixedpoint.h"
#include "slsa_sim_engine.h"
#include "simtarget/slSimTgtSLExecSimBridge.h"
#define mjkpdxujec (-1)
B rtB ; X rtX ; DW rtDW ; static SimStruct model_S ; SimStruct * const rtS =
& model_S ; static real_T a54shjc2qk ( real_T x , const real_T params [ 4 ] )
; static void olxmzggnsh ( const real_T x [ 101 ] , const real_T params [ 3 ]
, real_T y [ 101 ] ) ; static real_T a54shjc2qk ( real_T x , const real_T
params [ 4 ] ) { real_T a ; real_T b_a ; boolean_T c1Index ; boolean_T
c2Index ; c1Index = ( x <= params [ 1 ] ) ; c2Index = ( x >= params [ 3 ] ) ;
a = x - params [ 1 ] ; b_a = x - params [ 3 ] ; return ( muDoubleScalarExp (
- ( a * a ) / 0.51958818000000007 ) * ( real_T ) c1Index + ( 1.0 - ( real_T )
c1Index ) ) * ( muDoubleScalarExp ( - ( b_a * b_a ) / 0.51958818000000007 ) *
( real_T ) c2Index + ( 1.0 - ( real_T ) c2Index ) ) ; } static void
olxmzggnsh ( const real_T x [ 101 ] , const real_T params [ 3 ] , real_T y [
101 ] ) { real_T a ; real_T b ; real_T c ; real_T x_p ; int32_T i ; a =
params [ 0 ] ; b = params [ 1 ] ; c = params [ 2 ] ; for ( i = 0 ; i < 101 ;
i ++ ) { y [ i ] = 0.0 ; if ( a != b ) { x_p = x [ i ] ; if ( ( a < x_p ) &&
( x_p < b ) ) { y [ i ] = 1.0 / ( b - a ) * ( x_p - a ) ; } } if ( b != c ) {
x_p = x [ i ] ; if ( ( b < x_p ) && ( x_p < c ) ) { y [ i ] = 1.0 / ( c - b )
* ( c - x_p ) ; } } if ( x [ i ] == b ) { y [ i ] = 1.0 ; } } } void
MdlInitialize ( void ) { rtX . h3syypil3x [ 0 ] = 0.0 ; rtX . jd3u31j0d4 [ 0
] = 0.0 ; rtX . h3syypil3x [ 1 ] = 0.0 ; rtX . jd3u31j0d4 [ 1 ] = 0.0 ; rtX .
mps1g4qw5x = rtP . PIDController_InitialConditionForIntegrator ; rtX .
ho51nuolf0 = rtP . PIDController_InitialConditionForFilter ; rtDW .
kzfexk543o = ( rtInf ) ; rtDW . a22apqi3ai = ( rtInf ) ; rtX . l1swib0cik =
rtP . Integrator_IC ; rtDW . c1lxfslze5 = false ; rtDW . dxhtw3ep3w =
mjkpdxujec ; rtDW . p2hjggzkmk = false ; rtDW . lj0mic5juo = mjkpdxujec ;
rtDW . i3nm41lwbv = false ; rtDW . oikqjribe0 = mjkpdxujec ; } void MdlStart
( void ) { { bool externalInputIsInDatasetFormat = false ; void *
pISigstreamManager = rt_GetISigstreamManager ( rtS ) ;
rtwISigstreamManagerGetInputIsInDatasetFormat ( pISigstreamManager , &
externalInputIsInDatasetFormat ) ; if ( externalInputIsInDatasetFormat ) { }
} MdlInitialize ( ) ; } void MdlOutputs ( int_T tid ) { real_T ga2132no51 [
303 ] ; real_T tmp [ 101 ] ; real_T tmp_e [ 101 ] ; real_T dcxrbn5u5m [ 25 ]
; real_T inputMFCache [ 10 ] ; real_T tmp_p [ 3 ] ; real_T area ; real_T
f0z5aaasyi_idx_0 ; real_T f0z5aaasyi_idx_1 ; real_T * lastU ; int32_T ruleID
; int32_T sampleID ; int_T iy ; static const real_T b [ 4 ] = { 0.5097 , -
3.15 , 0.5097 , - 2.85 } ; static const real_T c [ 4 ] = { 0.5097 , - 1.65 ,
0.5097 , - 1.35 } ; static const real_T d [ 4 ] = { 0.5097 , - 0.1627 ,
0.5097 , 0.1373 } ; static const real_T e [ 4 ] = { 0.5097 , 1.35 , 0.5097 ,
1.65 } ; static const real_T f [ 4 ] = { 0.5097 , 2.85 , 0.5097 , 3.15 } ;
static const real_T g [ 4 ] = { 0.5097 , - 0.15 , 0.5097 , 0.15 } ; static
const int8_T h [ 50 ] = { 1 , 1 , 1 , 1 , 1 , 2 , 2 , 2 , 2 , 2 , 3 , 3 , 3 ,
3 , 3 , 4 , 4 , 4 , 4 , 4 , 5 , 5 , 5 , 5 , 5 , 1 , 2 , 3 , 4 , 5 , 1 , 2 , 3
, 4 , 5 , 1 , 2 , 3 , 4 , 5 , 1 , 2 , 3 , 4 , 5 , 1 , 2 , 3 , 4 , 5 } ;
static const real_T b_p [ 3 ] = { - 0.0255 , 1.476 , 2.976 } ; static const
int8_T c_p [ 75 ] = { 5 , 4 , 4 , 4 , 3 , 4 , 4 , 4 , 3 , 2 , 4 , 4 , 3 , 2 ,
2 , 4 , 3 , 4 , 2 , 2 , 3 , 2 , 2 , 2 , 1 , 1 , 2 , 2 , 2 , 3 , 1 , 2 , 2 , 3
, 4 , 2 , 2 , 3 , 4 , 4 , 2 , 3 , 4 , 4 , 5 , 3 , 4 , 4 , 4 , 5 , 4 , 1 , 1 ,
1 , 4 , 3 , 2 , 2 , 2 , 3 , 3 , 2 , 2 , 2 , 3 , 3 , 3 , 3 , 3 , 3 , 5 , 4 , 4
, 4 , 5 } ; rtB . jsclw05yf0 = 0.0 ; rtB . jsclw05yf0 += rtP . TransferFcn_C
[ 0 ] * rtX . h3syypil3x [ 0 ] ; rtB . jsclw05yf0 += rtP . TransferFcn_C [ 1
] * rtX . h3syypil3x [ 1 ] ; if ( ssIsSampleHit ( rtS , 1 , 0 ) ) { rtDW .
jhwgseoyer = ( ssGetTaskTime ( rtS , 1 ) >= rtP . Step_Time ) ; if ( rtDW .
jhwgseoyer == 1 ) { rtB . drymzmemf4 = rtP . Step_YFinal ; } else { rtB .
drymzmemf4 = rtP . Step_Y0 ; } } rtB . ltrb204k1w = muDoubleScalarSin ( rtP .
SignalGenerator_Frequency * ssGetT ( rtS ) ) * rtP .
SignalGenerator_Amplitude + rtB . drymzmemf4 ; rtB . ldwwyo3o25 = rtB .
ltrb204k1w - rtB . jsclw05yf0 ; rtB . mtvvtdqwk5 = 0.0 ; rtB . mtvvtdqwk5 +=
rtP . TransferFcn1_C [ 0 ] * rtX . jd3u31j0d4 [ 0 ] ; rtB . mtvvtdqwk5 += rtP
. TransferFcn1_C [ 1 ] * rtX . jd3u31j0d4 [ 1 ] ; rtB . gpdvvyaby1 = rtB .
ltrb204k1w - rtB . mtvvtdqwk5 ; rtB . hz2wgwxoa5 = rtP . Gain3_Gain * rtB .
gpdvvyaby1 ; rtB . etz5njaqfp = rtP . PIDController_P * rtB . hz2wgwxoa5 ;
rtB . hngztjhkol = rtX . mps1g4qw5x ; rtB . elrthksloo = rtP .
PIDController_D * rtB . hz2wgwxoa5 ; rtB . i41r53b3ju = rtX . ho51nuolf0 ;
rtB . eh4nyf5bdn = rtB . elrthksloo - rtB . i41r53b3ju ; rtB . pvogxpbsih =
rtP . PIDController_N * rtB . eh4nyf5bdn ; rtB . k2bfjvueof = ( rtB .
etz5njaqfp + rtB . hngztjhkol ) + rtB . pvogxpbsih ; rtB . pb3vqurutu = rtP .
Gain_Gain * rtB . ldwwyo3o25 ; if ( ( rtDW . kzfexk543o >= ssGetT ( rtS ) )
&& ( rtDW . a22apqi3ai >= ssGetT ( rtS ) ) ) { rtB . fs1dio0yp4 = 0.0 ; }
else { area = rtDW . kzfexk543o ; lastU = & rtDW . d5ovpgbbxe ; if ( rtDW .
kzfexk543o < rtDW . a22apqi3ai ) { if ( rtDW . a22apqi3ai < ssGetT ( rtS ) )
{ area = rtDW . a22apqi3ai ; lastU = & rtDW . ghz0qro33b ; } } else if ( rtDW
. kzfexk543o >= ssGetT ( rtS ) ) { area = rtDW . a22apqi3ai ; lastU = & rtDW
. ghz0qro33b ; } rtB . fs1dio0yp4 = ( rtB . pb3vqurutu - * lastU ) / ( ssGetT
( rtS ) - area ) ; } rtB . eor4kmm2nl = rtP . Gain1_Gain * rtB . fs1dio0yp4 ;
if ( ssIsSampleHit ( rtS , 2 , 0 ) ) { if ( ssIsSampleHit ( rtS , 2 , 0 ) ) {
rtDW . dxhtw3ep3w = mjkpdxujec ; area = 0.0 ; inputMFCache [ 0 ] = a54shjc2qk
( rtB . pb3vqurutu , b ) ; inputMFCache [ 1 ] = a54shjc2qk ( rtB . pb3vqurutu
, c ) ; inputMFCache [ 2 ] = a54shjc2qk ( rtB . pb3vqurutu , d ) ;
inputMFCache [ 3 ] = a54shjc2qk ( rtB . pb3vqurutu , e ) ; inputMFCache [ 4 ]
= a54shjc2qk ( rtB . pb3vqurutu , f ) ; inputMFCache [ 5 ] = a54shjc2qk ( rtB
. eor4kmm2nl , b ) ; inputMFCache [ 6 ] = a54shjc2qk ( rtB . eor4kmm2nl , c )
; inputMFCache [ 7 ] = a54shjc2qk ( rtB . eor4kmm2nl , g ) ; inputMFCache [ 8
] = a54shjc2qk ( rtB . eor4kmm2nl , e ) ; inputMFCache [ 9 ] = a54shjc2qk (
rtB . eor4kmm2nl , f ) ; for ( ruleID = 0 ; ruleID < 25 ; ruleID ++ ) {
f0z5aaasyi_idx_0 = 1.0 ; for ( iy = 0 ; iy < 2 ; iy ++ ) { f0z5aaasyi_idx_1 =
inputMFCache [ ( h [ 25 * iy + ruleID ] + 5 * iy ) - 1 ] ; if ( (
f0z5aaasyi_idx_0 > f0z5aaasyi_idx_1 ) || ( muDoubleScalarIsNaN (
f0z5aaasyi_idx_0 ) && ( ! muDoubleScalarIsNaN ( f0z5aaasyi_idx_1 ) ) ) ) {
f0z5aaasyi_idx_0 = f0z5aaasyi_idx_1 ; } } dcxrbn5u5m [ ruleID ] =
f0z5aaasyi_idx_0 ; area += f0z5aaasyi_idx_0 ; } rtDW . lj0mic5juo =
mjkpdxujec ; memset ( & ga2132no51 [ 0 ] , 0 , 303U * sizeof ( real_T ) ) ;
for ( ruleID = 0 ; ruleID < 101 ; ruleID ++ ) { tmp [ ruleID ] = rtP .
OutputSamplePoints_Value [ 3 * ruleID ] ; } tmp_p [ 0 ] = - 4.5 ; tmp_p [ 1 ]
= - 3.0 ; tmp_p [ 2 ] = - 1.5 ; olxmzggnsh ( tmp , tmp_p , tmp_e ) ; for (
ruleID = 0 ; ruleID < 101 ; ruleID ++ ) { rtB . outputMFCache [ 15 * ruleID ]
= tmp_e [ ruleID ] ; } for ( ruleID = 0 ; ruleID < 101 ; ruleID ++ ) { tmp [
ruleID ] = rtP . OutputSamplePoints_Value [ 3 * ruleID ] ; } tmp_p [ 0 ] = -
3.0 ; tmp_p [ 1 ] = - 1.5 ; tmp_p [ 2 ] = 0.0 ; olxmzggnsh ( tmp , tmp_p ,
tmp_e ) ; for ( ruleID = 0 ; ruleID < 101 ; ruleID ++ ) { rtB . outputMFCache
[ 15 * ruleID + 1 ] = tmp_e [ ruleID ] ; } for ( ruleID = 0 ; ruleID < 101 ;
ruleID ++ ) { tmp [ ruleID ] = rtP . OutputSamplePoints_Value [ 3 * ruleID ]
; } tmp_p [ 0 ] = - 1.5 ; tmp_p [ 1 ] = 0.0 ; tmp_p [ 2 ] = 1.5 ; olxmzggnsh
( tmp , tmp_p , tmp_e ) ; for ( ruleID = 0 ; ruleID < 101 ; ruleID ++ ) { rtB
. outputMFCache [ 15 * ruleID + 2 ] = tmp_e [ ruleID ] ; } for ( ruleID = 0 ;
ruleID < 101 ; ruleID ++ ) { tmp [ ruleID ] = rtP . OutputSamplePoints_Value
[ 3 * ruleID ] ; } tmp_p [ 0 ] = 0.0 ; tmp_p [ 1 ] = 1.5 ; tmp_p [ 2 ] = 3.0
; olxmzggnsh ( tmp , tmp_p , tmp_e ) ; for ( ruleID = 0 ; ruleID < 101 ;
ruleID ++ ) { rtB . outputMFCache [ 15 * ruleID + 3 ] = tmp_e [ ruleID ] ; }
for ( ruleID = 0 ; ruleID < 101 ; ruleID ++ ) { tmp [ ruleID ] = rtP .
OutputSamplePoints_Value [ 3 * ruleID ] ; } tmp_p [ 0 ] = 1.5 ; tmp_p [ 1 ] =
3.0 ; tmp_p [ 2 ] = 4.5 ; olxmzggnsh ( tmp , tmp_p , tmp_e ) ; for ( ruleID =
0 ; ruleID < 101 ; ruleID ++ ) { rtB . outputMFCache [ 15 * ruleID + 4 ] =
tmp_e [ ruleID ] ; } for ( ruleID = 0 ; ruleID < 101 ; ruleID ++ ) { tmp [
ruleID ] = rtP . OutputSamplePoints_Value [ 3 * ruleID + 1 ] ; } tmp_p [ 0 ]
= - 4.5 ; tmp_p [ 1 ] = - 3.0 ; tmp_p [ 2 ] = - 1.5 ; olxmzggnsh ( tmp ,
tmp_p , tmp_e ) ; for ( ruleID = 0 ; ruleID < 101 ; ruleID ++ ) { rtB .
outputMFCache [ 15 * ruleID + 5 ] = tmp_e [ ruleID ] ; } for ( ruleID = 0 ;
ruleID < 101 ; ruleID ++ ) { tmp [ ruleID ] = rtP . OutputSamplePoints_Value
[ 3 * ruleID + 1 ] ; } tmp_p [ 0 ] = - 3.0 ; tmp_p [ 1 ] = - 1.5 ; tmp_p [ 2
] = 0.0 ; olxmzggnsh ( tmp , tmp_p , tmp_e ) ; for ( ruleID = 0 ; ruleID <
101 ; ruleID ++ ) { rtB . outputMFCache [ 15 * ruleID + 6 ] = tmp_e [ ruleID
] ; } for ( ruleID = 0 ; ruleID < 101 ; ruleID ++ ) { tmp [ ruleID ] = rtP .
OutputSamplePoints_Value [ 3 * ruleID + 1 ] ; } tmp_p [ 0 ] = - 1.5 ; tmp_p [
1 ] = 0.0 ; tmp_p [ 2 ] = 1.5 ; olxmzggnsh ( tmp , tmp_p , tmp_e ) ; for (
ruleID = 0 ; ruleID < 101 ; ruleID ++ ) { rtB . outputMFCache [ 15 * ruleID +
7 ] = tmp_e [ ruleID ] ; } for ( ruleID = 0 ; ruleID < 101 ; ruleID ++ ) {
tmp [ ruleID ] = rtP . OutputSamplePoints_Value [ 3 * ruleID + 1 ] ; }
olxmzggnsh ( tmp , b_p , tmp_e ) ; for ( ruleID = 0 ; ruleID < 101 ; ruleID
++ ) { rtB . outputMFCache [ 15 * ruleID + 8 ] = tmp_e [ ruleID ] ; } for (
ruleID = 0 ; ruleID < 101 ; ruleID ++ ) { tmp [ ruleID ] = rtP .
OutputSamplePoints_Value [ 3 * ruleID + 1 ] ; } tmp_p [ 0 ] = 1.5 ; tmp_p [ 1
] = 3.0 ; tmp_p [ 2 ] = 4.5 ; olxmzggnsh ( tmp , tmp_p , tmp_e ) ; for (
ruleID = 0 ; ruleID < 101 ; ruleID ++ ) { rtB . outputMFCache [ 15 * ruleID +
9 ] = tmp_e [ ruleID ] ; } for ( ruleID = 0 ; ruleID < 101 ; ruleID ++ ) {
tmp [ ruleID ] = rtP . OutputSamplePoints_Value [ 3 * ruleID + 2 ] ; } tmp_p
[ 0 ] = - 4.5 ; tmp_p [ 1 ] = - 3.0 ; tmp_p [ 2 ] = - 1.5 ; olxmzggnsh ( tmp
, tmp_p , tmp_e ) ; for ( ruleID = 0 ; ruleID < 101 ; ruleID ++ ) { rtB .
outputMFCache [ 15 * ruleID + 10 ] = tmp_e [ ruleID ] ; } for ( ruleID = 0 ;
ruleID < 101 ; ruleID ++ ) { tmp [ ruleID ] = rtP . OutputSamplePoints_Value
[ 3 * ruleID + 2 ] ; } tmp_p [ 0 ] = - 3.0 ; tmp_p [ 1 ] = - 1.5 ; tmp_p [ 2
] = 0.0 ; olxmzggnsh ( tmp , tmp_p , tmp_e ) ; for ( ruleID = 0 ; ruleID <
101 ; ruleID ++ ) { rtB . outputMFCache [ 15 * ruleID + 11 ] = tmp_e [ ruleID
] ; } for ( ruleID = 0 ; ruleID < 101 ; ruleID ++ ) { tmp [ ruleID ] = rtP .
OutputSamplePoints_Value [ 3 * ruleID + 2 ] ; } tmp_p [ 0 ] = - 1.5 ; tmp_p [
1 ] = 0.0 ; tmp_p [ 2 ] = 1.5 ; olxmzggnsh ( tmp , tmp_p , tmp_e ) ; for (
ruleID = 0 ; ruleID < 101 ; ruleID ++ ) { rtB . outputMFCache [ 15 * ruleID +
12 ] = tmp_e [ ruleID ] ; } for ( ruleID = 0 ; ruleID < 101 ; ruleID ++ ) {
tmp [ ruleID ] = rtP . OutputSamplePoints_Value [ 3 * ruleID + 2 ] ; } tmp_p
[ 0 ] = 0.012 ; tmp_p [ 1 ] = 1.512 ; tmp_p [ 2 ] = 3.012 ; olxmzggnsh ( tmp
, tmp_p , tmp_e ) ; for ( ruleID = 0 ; ruleID < 101 ; ruleID ++ ) { rtB .
outputMFCache [ 15 * ruleID + 13 ] = tmp_e [ ruleID ] ; } for ( ruleID = 0 ;
ruleID < 101 ; ruleID ++ ) { tmp [ ruleID ] = rtP . OutputSamplePoints_Value
[ 3 * ruleID + 2 ] ; } tmp_p [ 0 ] = 1.5 ; tmp_p [ 1 ] = 3.0 ; tmp_p [ 2 ] =
4.5 ; olxmzggnsh ( tmp , tmp_p , tmp_e ) ; for ( ruleID = 0 ; ruleID < 101 ;
ruleID ++ ) { rtB . outputMFCache [ 15 * ruleID + 14 ] = tmp_e [ ruleID ] ; }
for ( iy = 0 ; iy < 3 ; iy ++ ) { for ( ruleID = 0 ; ruleID < 25 ; ruleID ++
) { f0z5aaasyi_idx_1 = dcxrbn5u5m [ ruleID ] ; for ( sampleID = 0 ; sampleID
< 101 ; sampleID ++ ) { f0z5aaasyi_idx_0 = rtB . outputMFCache [ ( ( c_p [ 25
* iy + ruleID ] + 5 * iy ) + 15 * sampleID ) - 1 ] ; if ( ( f0z5aaasyi_idx_0
> f0z5aaasyi_idx_1 ) || ( muDoubleScalarIsNaN ( f0z5aaasyi_idx_0 ) && ( !
muDoubleScalarIsNaN ( f0z5aaasyi_idx_1 ) ) ) ) { f0z5aaasyi_idx_0 =
f0z5aaasyi_idx_1 ; } if ( ga2132no51 [ 101 * iy + sampleID ] <
f0z5aaasyi_idx_0 ) { ga2132no51 [ sampleID + 101 * iy ] = f0z5aaasyi_idx_0 ;
} } } } rtDW . oikqjribe0 = mjkpdxujec ; if ( area == 0.0 ) { rtB .
fr4h5dj54d [ 0 ] = 0.0 ; rtB . fr4h5dj54d [ 1 ] = 0.0 ; rtB . fr4h5dj54d [ 2
] = 0.0 ; } else { for ( iy = 0 ; iy < 3 ; iy ++ ) { f0z5aaasyi_idx_0 = 0.0 ;
area = 0.0 ; for ( ruleID = 0 ; ruleID < 101 ; ruleID ++ ) { area +=
ga2132no51 [ 101 * iy + ruleID ] ; } if ( area == 0.0 ) { rtB . fr4h5dj54d [
iy ] = ( rtP . OutputSamplePoints_Value [ iy + 300 ] + rtP .
OutputSamplePoints_Value [ iy ] ) / 2.0 ; } else { for ( ruleID = 0 ; ruleID
< 101 ; ruleID ++ ) { f0z5aaasyi_idx_0 += rtP . OutputSamplePoints_Value [ 3
* ruleID + iy ] * ga2132no51 [ 101 * iy + ruleID ] ; } rtB . fr4h5dj54d [ iy
] = 1.0 / area * f0z5aaasyi_idx_0 ; } } } } rtB . o4fpfrvjxs = rtP .
Constant_Value + rtB . fr4h5dj54d [ 0 ] ; rtB . imnnlx3wl2 = rtP .
Constant1_Value + rtB . fr4h5dj54d [ 1 ] ; } rtB . ox0hoywkvi = rtB .
o4fpfrvjxs * rtB . ldwwyo3o25 ; rtB . at0xdo0olv = rtX . l1swib0cik ; rtB .
cs0wy2j3td = rtB . imnnlx3wl2 * rtB . at0xdo0olv ; if ( ssIsSampleHit ( rtS ,
2 , 0 ) ) { rtB . i4argl4jpf = rtB . fr4h5dj54d [ 2 ] + rtP . Constant2_Value
; } rtB . cggo2h024o = rtB . i4argl4jpf * rtB . fs1dio0yp4 ; rtB . cdc0sw135r
= ( rtB . ox0hoywkvi + rtB . cs0wy2j3td ) + rtB . cggo2h024o ; rtB .
epmjk4quew = rtP . Gain2_Gain * rtB . cdc0sw135r ; rtB . nuk1jkczgb = rtP .
Gain5_Gain * rtB . k2bfjvueof ; rtB . mhvkogj2rx = rtP . PIDController_I *
rtB . hz2wgwxoa5 ; UNUSED_PARAMETER ( tid ) ; } void MdlOutputsTID3 ( int_T
tid ) { UNUSED_PARAMETER ( tid ) ; } void MdlUpdate ( int_T tid ) { real_T *
lastU ; if ( rtDW . kzfexk543o == ( rtInf ) ) { rtDW . kzfexk543o = ssGetT (
rtS ) ; lastU = & rtDW . d5ovpgbbxe ; } else if ( rtDW . a22apqi3ai == (
rtInf ) ) { rtDW . a22apqi3ai = ssGetT ( rtS ) ; lastU = & rtDW . ghz0qro33b
; } else if ( rtDW . kzfexk543o < rtDW . a22apqi3ai ) { rtDW . kzfexk543o =
ssGetT ( rtS ) ; lastU = & rtDW . d5ovpgbbxe ; } else { rtDW . a22apqi3ai =
ssGetT ( rtS ) ; lastU = & rtDW . ghz0qro33b ; } * lastU = rtB . pb3vqurutu ;
UNUSED_PARAMETER ( tid ) ; } void MdlUpdateTID3 ( int_T tid ) {
UNUSED_PARAMETER ( tid ) ; } void MdlDerivatives ( void ) { XDot * _rtXdot ;
_rtXdot = ( ( XDot * ) ssGetdX ( rtS ) ) ; _rtXdot -> h3syypil3x [ 0 ] = rtP
. TransferFcn_A [ 0 ] * rtX . h3syypil3x [ 0 ] ; _rtXdot -> h3syypil3x [ 0 ]
+= rtP . TransferFcn_A [ 1 ] * rtX . h3syypil3x [ 1 ] ; _rtXdot -> h3syypil3x
[ 1 ] = rtX . h3syypil3x [ 0 ] ; _rtXdot -> h3syypil3x [ 0 ] += rtB .
epmjk4quew ; _rtXdot -> jd3u31j0d4 [ 0 ] = rtP . TransferFcn1_A [ 0 ] * rtX .
jd3u31j0d4 [ 0 ] ; _rtXdot -> jd3u31j0d4 [ 0 ] += rtP . TransferFcn1_A [ 1 ]
* rtX . jd3u31j0d4 [ 1 ] ; _rtXdot -> jd3u31j0d4 [ 1 ] = rtX . jd3u31j0d4 [ 0
] ; _rtXdot -> jd3u31j0d4 [ 0 ] += rtB . nuk1jkczgb ; _rtXdot -> mps1g4qw5x =
rtB . mhvkogj2rx ; _rtXdot -> ho51nuolf0 = rtB . pvogxpbsih ; _rtXdot ->
l1swib0cik = rtB . pb3vqurutu ; } void MdlProjection ( void ) { } void
MdlZeroCrossings ( void ) { ZCV * _rtZCSV ; _rtZCSV = ( ( ZCV * )
ssGetSolverZcSignalVector ( rtS ) ) ; _rtZCSV -> nupjifqa2e = ssGetT ( rtS )
- rtP . Step_Time ; } void MdlTerminate ( void ) { } static void
mr_untitled_restored_from_autosave_cacheDataAsMxArray ( mxArray * destArray ,
mwIndex i , int j , const void * srcData , size_t numBytes ) ; static void
mr_untitled_restored_from_autosave_cacheDataAsMxArray ( mxArray * destArray ,
mwIndex i , int j , const void * srcData , size_t numBytes ) { mxArray *
newArray = mxCreateUninitNumericMatrix ( ( size_t ) 1 , numBytes ,
mxUINT8_CLASS , mxREAL ) ; memcpy ( ( uint8_T * ) mxGetData ( newArray ) , (
const uint8_T * ) srcData , numBytes ) ; mxSetFieldByNumber ( destArray , i ,
j , newArray ) ; } static void
mr_untitled_restored_from_autosave_restoreDataFromMxArray ( void * destData ,
const mxArray * srcArray , mwIndex i , int j , size_t numBytes ) ; static
void mr_untitled_restored_from_autosave_restoreDataFromMxArray ( void *
destData , const mxArray * srcArray , mwIndex i , int j , size_t numBytes ) {
memcpy ( ( uint8_T * ) destData , ( const uint8_T * ) mxGetData (
mxGetFieldByNumber ( srcArray , i , j ) ) , numBytes ) ; } static void
mr_untitled_restored_from_autosave_cacheBitFieldToMxArray ( mxArray *
destArray , mwIndex i , int j , uint_T bitVal ) ; static void
mr_untitled_restored_from_autosave_cacheBitFieldToMxArray ( mxArray *
destArray , mwIndex i , int j , uint_T bitVal ) { mxSetFieldByNumber (
destArray , i , j , mxCreateDoubleScalar ( ( real_T ) bitVal ) ) ; } static
uint_T mr_untitled_restored_from_autosave_extractBitFieldFromMxArray ( const
mxArray * srcArray , mwIndex i , int j , uint_T numBits ) ; static uint_T
mr_untitled_restored_from_autosave_extractBitFieldFromMxArray ( const mxArray
* srcArray , mwIndex i , int j , uint_T numBits ) { const uint_T varVal = (
uint_T ) mxGetScalar ( mxGetFieldByNumber ( srcArray , i , j ) ) ; return
varVal & ( ( 1u << numBits ) - 1u ) ; } static void
mr_untitled_restored_from_autosave_cacheDataToMxArrayWithOffset ( mxArray *
destArray , mwIndex i , int j , mwIndex offset , const void * srcData ,
size_t numBytes ) ; static void
mr_untitled_restored_from_autosave_cacheDataToMxArrayWithOffset ( mxArray *
destArray , mwIndex i , int j , mwIndex offset , const void * srcData ,
size_t numBytes ) { uint8_T * varData = ( uint8_T * ) mxGetData (
mxGetFieldByNumber ( destArray , i , j ) ) ; memcpy ( ( uint8_T * ) & varData
[ offset * numBytes ] , ( const uint8_T * ) srcData , numBytes ) ; } static
void mr_untitled_restored_from_autosave_restoreDataFromMxArrayWithOffset (
void * destData , const mxArray * srcArray , mwIndex i , int j , mwIndex
offset , size_t numBytes ) ; static void
mr_untitled_restored_from_autosave_restoreDataFromMxArrayWithOffset ( void *
destData , const mxArray * srcArray , mwIndex i , int j , mwIndex offset ,
size_t numBytes ) { const uint8_T * varData = ( const uint8_T * ) mxGetData (
mxGetFieldByNumber ( srcArray , i , j ) ) ; memcpy ( ( uint8_T * ) destData ,
( const uint8_T * ) & varData [ offset * numBytes ] , numBytes ) ; } static
void mr_untitled_restored_from_autosave_cacheBitFieldToCellArrayWithOffset (
mxArray * destArray , mwIndex i , int j , mwIndex offset , uint_T fieldVal )
; static void
mr_untitled_restored_from_autosave_cacheBitFieldToCellArrayWithOffset (
mxArray * destArray , mwIndex i , int j , mwIndex offset , uint_T fieldVal )
{ mxSetCell ( mxGetFieldByNumber ( destArray , i , j ) , offset ,
mxCreateDoubleScalar ( ( real_T ) fieldVal ) ) ; } static uint_T
mr_untitled_restored_from_autosave_extractBitFieldFromCellArrayWithOffset (
const mxArray * srcArray , mwIndex i , int j , mwIndex offset , uint_T
numBits ) ; static uint_T
mr_untitled_restored_from_autosave_extractBitFieldFromCellArrayWithOffset (
const mxArray * srcArray , mwIndex i , int j , mwIndex offset , uint_T
numBits ) { const uint_T fieldVal = ( uint_T ) mxGetScalar ( mxGetCell (
mxGetFieldByNumber ( srcArray , i , j ) , offset ) ) ; return fieldVal & ( (
1u << numBits ) - 1u ) ; } mxArray *
mr_untitled_restored_from_autosave_GetDWork ( ) { static const char_T *
ssDWFieldNames [ 3 ] = { "rtB" , "rtDW" , "NULL_PrevZCX" , } ; mxArray * ssDW
= mxCreateStructMatrix ( 1 , 1 , 3 , ssDWFieldNames ) ;
mr_untitled_restored_from_autosave_cacheDataAsMxArray ( ssDW , 0 , 0 , (
const void * ) & ( rtB ) , sizeof ( rtB ) ) ; { static const char_T *
rtdwDataFieldNames [ 14 ] = { "rtDW.kzfexk543o" , "rtDW.d5ovpgbbxe" ,
"rtDW.a22apqi3ai" , "rtDW.ghz0qro33b" , "rtDW.lj0mic5juo" , "rtDW.dxhtw3ep3w"
, "rtDW.oikqjribe0" , "rtDW.jhwgseoyer" , "rtDW.iop4i2vmt2" ,
"rtDW.k5ym2fb3nr" , "rtDW.mogdnovftd" , "rtDW.p2hjggzkmk" , "rtDW.c1lxfslze5"
, "rtDW.i3nm41lwbv" , } ; mxArray * rtdwData = mxCreateStructMatrix ( 1 , 1 ,
14 , rtdwDataFieldNames ) ;
mr_untitled_restored_from_autosave_cacheDataAsMxArray ( rtdwData , 0 , 0 , (
const void * ) & ( rtDW . kzfexk543o ) , sizeof ( rtDW . kzfexk543o ) ) ;
mr_untitled_restored_from_autosave_cacheDataAsMxArray ( rtdwData , 0 , 1 , (
const void * ) & ( rtDW . d5ovpgbbxe ) , sizeof ( rtDW . d5ovpgbbxe ) ) ;
mr_untitled_restored_from_autosave_cacheDataAsMxArray ( rtdwData , 0 , 2 , (
const void * ) & ( rtDW . a22apqi3ai ) , sizeof ( rtDW . a22apqi3ai ) ) ;
mr_untitled_restored_from_autosave_cacheDataAsMxArray ( rtdwData , 0 , 3 , (
const void * ) & ( rtDW . ghz0qro33b ) , sizeof ( rtDW . ghz0qro33b ) ) ;
mr_untitled_restored_from_autosave_cacheDataAsMxArray ( rtdwData , 0 , 4 , (
const void * ) & ( rtDW . lj0mic5juo ) , sizeof ( rtDW . lj0mic5juo ) ) ;
mr_untitled_restored_from_autosave_cacheDataAsMxArray ( rtdwData , 0 , 5 , (
const void * ) & ( rtDW . dxhtw3ep3w ) , sizeof ( rtDW . dxhtw3ep3w ) ) ;
mr_untitled_restored_from_autosave_cacheDataAsMxArray ( rtdwData , 0 , 6 , (
const void * ) & ( rtDW . oikqjribe0 ) , sizeof ( rtDW . oikqjribe0 ) ) ;
mr_untitled_restored_from_autosave_cacheDataAsMxArray ( rtdwData , 0 , 7 , (
const void * ) & ( rtDW . jhwgseoyer ) , sizeof ( rtDW . jhwgseoyer ) ) ;
mr_untitled_restored_from_autosave_cacheDataAsMxArray ( rtdwData , 0 , 8 , (
const void * ) & ( rtDW . iop4i2vmt2 ) , sizeof ( rtDW . iop4i2vmt2 ) ) ;
mr_untitled_restored_from_autosave_cacheDataAsMxArray ( rtdwData , 0 , 9 , (
const void * ) & ( rtDW . k5ym2fb3nr ) , sizeof ( rtDW . k5ym2fb3nr ) ) ;
mr_untitled_restored_from_autosave_cacheDataAsMxArray ( rtdwData , 0 , 10 , (
const void * ) & ( rtDW . mogdnovftd ) , sizeof ( rtDW . mogdnovftd ) ) ;
mr_untitled_restored_from_autosave_cacheDataAsMxArray ( rtdwData , 0 , 11 , (
const void * ) & ( rtDW . p2hjggzkmk ) , sizeof ( rtDW . p2hjggzkmk ) ) ;
mr_untitled_restored_from_autosave_cacheDataAsMxArray ( rtdwData , 0 , 12 , (
const void * ) & ( rtDW . c1lxfslze5 ) , sizeof ( rtDW . c1lxfslze5 ) ) ;
mr_untitled_restored_from_autosave_cacheDataAsMxArray ( rtdwData , 0 , 13 , (
const void * ) & ( rtDW . i3nm41lwbv ) , sizeof ( rtDW . i3nm41lwbv ) ) ;
mxSetFieldByNumber ( ssDW , 0 , 1 , rtdwData ) ; } return ssDW ; } void
mr_untitled_restored_from_autosave_SetDWork ( const mxArray * ssDW ) { ( void
) ssDW ; mr_untitled_restored_from_autosave_restoreDataFromMxArray ( ( void *
) & ( rtB ) , ssDW , 0 , 0 , sizeof ( rtB ) ) ; { const mxArray * rtdwData =
mxGetFieldByNumber ( ssDW , 0 , 1 ) ;
mr_untitled_restored_from_autosave_restoreDataFromMxArray ( ( void * ) & (
rtDW . kzfexk543o ) , rtdwData , 0 , 0 , sizeof ( rtDW . kzfexk543o ) ) ;
mr_untitled_restored_from_autosave_restoreDataFromMxArray ( ( void * ) & (
rtDW . d5ovpgbbxe ) , rtdwData , 0 , 1 , sizeof ( rtDW . d5ovpgbbxe ) ) ;
mr_untitled_restored_from_autosave_restoreDataFromMxArray ( ( void * ) & (
rtDW . a22apqi3ai ) , rtdwData , 0 , 2 , sizeof ( rtDW . a22apqi3ai ) ) ;
mr_untitled_restored_from_autosave_restoreDataFromMxArray ( ( void * ) & (
rtDW . ghz0qro33b ) , rtdwData , 0 , 3 , sizeof ( rtDW . ghz0qro33b ) ) ;
mr_untitled_restored_from_autosave_restoreDataFromMxArray ( ( void * ) & (
rtDW . lj0mic5juo ) , rtdwData , 0 , 4 , sizeof ( rtDW . lj0mic5juo ) ) ;
mr_untitled_restored_from_autosave_restoreDataFromMxArray ( ( void * ) & (
rtDW . dxhtw3ep3w ) , rtdwData , 0 , 5 , sizeof ( rtDW . dxhtw3ep3w ) ) ;
mr_untitled_restored_from_autosave_restoreDataFromMxArray ( ( void * ) & (
rtDW . oikqjribe0 ) , rtdwData , 0 , 6 , sizeof ( rtDW . oikqjribe0 ) ) ;
mr_untitled_restored_from_autosave_restoreDataFromMxArray ( ( void * ) & (
rtDW . jhwgseoyer ) , rtdwData , 0 , 7 , sizeof ( rtDW . jhwgseoyer ) ) ;
mr_untitled_restored_from_autosave_restoreDataFromMxArray ( ( void * ) & (
rtDW . iop4i2vmt2 ) , rtdwData , 0 , 8 , sizeof ( rtDW . iop4i2vmt2 ) ) ;
mr_untitled_restored_from_autosave_restoreDataFromMxArray ( ( void * ) & (
rtDW . k5ym2fb3nr ) , rtdwData , 0 , 9 , sizeof ( rtDW . k5ym2fb3nr ) ) ;
mr_untitled_restored_from_autosave_restoreDataFromMxArray ( ( void * ) & (
rtDW . mogdnovftd ) , rtdwData , 0 , 10 , sizeof ( rtDW . mogdnovftd ) ) ;
mr_untitled_restored_from_autosave_restoreDataFromMxArray ( ( void * ) & (
rtDW . p2hjggzkmk ) , rtdwData , 0 , 11 , sizeof ( rtDW . p2hjggzkmk ) ) ;
mr_untitled_restored_from_autosave_restoreDataFromMxArray ( ( void * ) & (
rtDW . c1lxfslze5 ) , rtdwData , 0 , 12 , sizeof ( rtDW . c1lxfslze5 ) ) ;
mr_untitled_restored_from_autosave_restoreDataFromMxArray ( ( void * ) & (
rtDW . i3nm41lwbv ) , rtdwData , 0 , 13 , sizeof ( rtDW . i3nm41lwbv ) ) ; }
} mxArray * mr_untitled_restored_from_autosave_GetSimStateDisallowedBlocks (
) { mxArray * data = mxCreateCellMatrix ( 6 , 3 ) ; mwIndex subs [ 2 ] ,
offset ; { static const char_T * blockType [ 6 ] = { "Scope" , "Scope" ,
"Scope" , "Scope" , "Scope" , "Scope" , } ; static const char_T * blockPath [
6 ] = { "untitled_restored_from_autosave/Scope" ,
"untitled_restored_from_autosave/Scope2" ,
"untitled_restored_from_autosave/Scope3" ,
"untitled_restored_from_autosave/Scope4" ,
"untitled_restored_from_autosave/Scope5" ,
"untitled_restored_from_autosave/Scope6" , } ; static const int reason [ 6 ]
= { 0 , 0 , 0 , 0 , 0 , 0 , } ; for ( subs [ 0 ] = 0 ; subs [ 0 ] < 6 ; ++ (
subs [ 0 ] ) ) { subs [ 1 ] = 0 ; offset = mxCalcSingleSubscript ( data , 2 ,
subs ) ; mxSetCell ( data , offset , mxCreateString ( blockType [ subs [ 0 ]
] ) ) ; subs [ 1 ] = 1 ; offset = mxCalcSingleSubscript ( data , 2 , subs ) ;
mxSetCell ( data , offset , mxCreateString ( blockPath [ subs [ 0 ] ] ) ) ;
subs [ 1 ] = 2 ; offset = mxCalcSingleSubscript ( data , 2 , subs ) ;
mxSetCell ( data , offset , mxCreateDoubleScalar ( ( real_T ) reason [ subs [
0 ] ] ) ) ; } } return data ; } void MdlInitializeSizes ( void ) {
ssSetNumContStates ( rtS , 7 ) ; ssSetNumPeriodicContStates ( rtS , 0 ) ;
ssSetNumY ( rtS , 0 ) ; ssSetNumU ( rtS , 0 ) ; ssSetDirectFeedThrough ( rtS
, 0 ) ; ssSetNumSampleTimes ( rtS , 3 ) ; ssSetNumBlocks ( rtS , 47 ) ;
ssSetNumBlockIO ( rtS , 32 ) ; ssSetNumBlockParams ( rtS , 331 ) ; } void
MdlInitializeSampleTimes ( void ) { ssSetSampleTime ( rtS , 0 , 0.0 ) ;
ssSetSampleTime ( rtS , 1 , 0.0 ) ; ssSetSampleTime ( rtS , 2 , 0.1 ) ;
ssSetOffsetTime ( rtS , 0 , 0.0 ) ; ssSetOffsetTime ( rtS , 1 , 1.0 ) ;
ssSetOffsetTime ( rtS , 2 , 0.0 ) ; } void raccel_set_checksum ( ) {
ssSetChecksumVal ( rtS , 0 , 3774017578U ) ; ssSetChecksumVal ( rtS , 1 ,
1901943471U ) ; ssSetChecksumVal ( rtS , 2 , 1607172169U ) ; ssSetChecksumVal
( rtS , 3 , 2576689990U ) ; }
#if defined(_MSC_VER)
#pragma optimize( "", off )
#endif
SimStruct * raccel_register_model ( ssExecutionInfo * executionInfo ) {
static struct _ssMdlInfo mdlInfo ; static struct _ssBlkInfo2 blkInfo2 ;
static struct _ssBlkInfoSLSize blkInfoSLSize ; rt_modelMapInfoPtr = & (
rt_dataMapInfo . mmi ) ; executionInfo -> gblObjects_ . numToFiles = 0 ;
executionInfo -> gblObjects_ . numFrFiles = 0 ; executionInfo -> gblObjects_
. numFrWksBlocks = 0 ; executionInfo -> gblObjects_ . numModelInputs = 0 ;
executionInfo -> gblObjects_ . numRootInportBlks = 0 ; executionInfo ->
gblObjects_ . inportDataTypeIdx = NULL ; executionInfo -> gblObjects_ .
inportDims = NULL ; executionInfo -> gblObjects_ . inportComplex = NULL ;
executionInfo -> gblObjects_ . inportInterpoFlag = NULL ; executionInfo ->
gblObjects_ . inportContinuous = NULL ; ( void ) memset ( ( char_T * ) rtS ,
0 , sizeof ( SimStruct ) ) ; ( void ) memset ( ( char_T * ) & mdlInfo , 0 ,
sizeof ( struct _ssMdlInfo ) ) ; ( void ) memset ( ( char_T * ) & blkInfo2 ,
0 , sizeof ( struct _ssBlkInfo2 ) ) ; ( void ) memset ( ( char_T * ) &
blkInfoSLSize , 0 , sizeof ( struct _ssBlkInfoSLSize ) ) ; ssSetBlkInfo2Ptr (
rtS , & blkInfo2 ) ; ssSetBlkInfoSLSizePtr ( rtS , & blkInfoSLSize ) ;
ssSetMdlInfoPtr ( rtS , & mdlInfo ) ; ssSetExecutionInfo ( rtS ,
executionInfo ) ; slsaAllocOPModelData ( rtS ) ; { static time_T mdlPeriod [
NSAMPLE_TIMES ] ; static time_T mdlOffset [ NSAMPLE_TIMES ] ; static time_T
mdlTaskTimes [ NSAMPLE_TIMES ] ; static int_T mdlTsMap [ NSAMPLE_TIMES ] ;
static int_T mdlSampleHits [ NSAMPLE_TIMES ] ; static boolean_T
mdlTNextWasAdjustedPtr [ NSAMPLE_TIMES ] ; static int_T mdlPerTaskSampleHits
[ NSAMPLE_TIMES * NSAMPLE_TIMES ] ; static time_T mdlTimeOfNextSampleHit [
NSAMPLE_TIMES ] ; { int_T i ; for ( i = 0 ; i < NSAMPLE_TIMES ; i ++ ) {
mdlPeriod [ i ] = 0.0 ; mdlOffset [ i ] = 0.0 ; mdlTaskTimes [ i ] = 0.0 ;
mdlTsMap [ i ] = i ; mdlSampleHits [ i ] = 1 ; } } ssSetSampleTimePtr ( rtS ,
& mdlPeriod [ 0 ] ) ; ssSetOffsetTimePtr ( rtS , & mdlOffset [ 0 ] ) ;
ssSetSampleTimeTaskIDPtr ( rtS , & mdlTsMap [ 0 ] ) ; ssSetTPtr ( rtS , &
mdlTaskTimes [ 0 ] ) ; ssSetSampleHitPtr ( rtS , & mdlSampleHits [ 0 ] ) ;
ssSetTNextWasAdjustedPtr ( rtS , & mdlTNextWasAdjustedPtr [ 0 ] ) ;
ssSetPerTaskSampleHitsPtr ( rtS , & mdlPerTaskSampleHits [ 0 ] ) ;
ssSetTimeOfNextSampleHitPtr ( rtS , & mdlTimeOfNextSampleHit [ 0 ] ) ; }
ssSetSolverMode ( rtS , SOLVER_MODE_SINGLETASKING ) ; { ssSetBlockIO ( rtS ,
( ( void * ) & rtB ) ) ; ( void ) memset ( ( ( void * ) & rtB ) , 0 , sizeof
( B ) ) ; } { real_T * x = ( real_T * ) & rtX ; ssSetContStates ( rtS , x ) ;
( void ) memset ( ( void * ) x , 0 , sizeof ( X ) ) ; } { void * dwork = (
void * ) & rtDW ; ssSetRootDWork ( rtS , dwork ) ; ( void ) memset ( dwork ,
0 , sizeof ( DW ) ) ; } { static DataTypeTransInfo dtInfo ; ( void ) memset (
( char_T * ) & dtInfo , 0 , sizeof ( dtInfo ) ) ; ssSetModelMappingInfo ( rtS
, & dtInfo ) ; dtInfo . numDataTypes = 29 ; dtInfo . dataTypeSizes = &
rtDataTypeSizes [ 0 ] ; dtInfo . dataTypeNames = & rtDataTypeNames [ 0 ] ;
dtInfo . BTransTable = & rtBTransTable ; dtInfo . PTransTable = &
rtPTransTable ; dtInfo . dataTypeInfoTable = rtDataTypeInfoTable ; }
untitled_restored_from_autosave_InitializeDataMapInfo ( ) ;
ssSetIsRapidAcceleratorActive ( rtS , true ) ; ssSetRootSS ( rtS , rtS ) ;
ssSetVersion ( rtS , SIMSTRUCT_VERSION_LEVEL2 ) ; ssSetModelName ( rtS ,
"untitled_restored_from_autosave" ) ; ssSetPath ( rtS ,
"untitled_restored_from_autosave" ) ; ssSetTStart ( rtS , 0.0 ) ; ssSetTFinal
( rtS , 5.0 ) ; { static RTWLogInfo rt_DataLoggingInfo ; rt_DataLoggingInfo .
loggingInterval = ( NULL ) ; ssSetRTWLogInfo ( rtS , & rt_DataLoggingInfo ) ;
} { { static int_T rt_LoggedStateWidths [ ] = { 2 , 2 , 1 , 1 , 1 } ; static
int_T rt_LoggedStateNumDimensions [ ] = { 1 , 1 , 1 , 1 , 1 } ; static int_T
rt_LoggedStateDimensions [ ] = { 2 , 2 , 1 , 1 , 1 } ; static boolean_T
rt_LoggedStateIsVarDims [ ] = { 0 , 0 , 0 , 0 , 0 } ; static BuiltInDTypeId
rt_LoggedStateDataTypeIds [ ] = { SS_DOUBLE , SS_DOUBLE , SS_DOUBLE ,
SS_DOUBLE , SS_DOUBLE } ; static int_T rt_LoggedStateComplexSignals [ ] = { 0
, 0 , 0 , 0 , 0 } ; static RTWPreprocessingFcnPtr
rt_LoggingStatePreprocessingFcnPtrs [ ] = { ( NULL ) , ( NULL ) , ( NULL ) ,
( NULL ) , ( NULL ) } ; static const char_T * rt_LoggedStateLabels [ ] = {
"CSTATE" , "CSTATE" , "CSTATE" , "CSTATE" , "CSTATE" } ; static const char_T
* rt_LoggedStateBlockNames [ ] = {
"untitled_restored_from_autosave/Transfer Fcn" ,
"untitled_restored_from_autosave/Transfer Fcn1" ,
 "untitled_restored_from_autosave/PID Controller/Integrator/Continuous/Integrator"
, "untitled_restored_from_autosave/PID Controller/Filter/Cont. Filter/Filter"
, "untitled_restored_from_autosave/Integrator" } ; static const char_T *
rt_LoggedStateNames [ ] = { "" , "" , "" , "" , "" } ; static boolean_T
rt_LoggedStateCrossMdlRef [ ] = { 0 , 0 , 0 , 0 , 0 } ; static
RTWLogDataTypeConvert rt_RTWLogDataTypeConvert [ ] = { { 0 , SS_DOUBLE ,
SS_DOUBLE , 0 , 0 , 0 , 1.0 , 0 , 0.0 } , { 0 , SS_DOUBLE , SS_DOUBLE , 0 , 0
, 0 , 1.0 , 0 , 0.0 } , { 0 , SS_DOUBLE , SS_DOUBLE , 0 , 0 , 0 , 1.0 , 0 ,
0.0 } , { 0 , SS_DOUBLE , SS_DOUBLE , 0 , 0 , 0 , 1.0 , 0 , 0.0 } , { 0 ,
SS_DOUBLE , SS_DOUBLE , 0 , 0 , 0 , 1.0 , 0 , 0.0 } } ; static int_T
rt_LoggedStateIdxList [ ] = { 0 , 1 , 2 , 3 , 4 } ; static RTWLogSignalInfo
rt_LoggedStateSignalInfo = { 5 , rt_LoggedStateWidths ,
rt_LoggedStateNumDimensions , rt_LoggedStateDimensions ,
rt_LoggedStateIsVarDims , ( NULL ) , ( NULL ) , rt_LoggedStateDataTypeIds ,
rt_LoggedStateComplexSignals , ( NULL ) , rt_LoggingStatePreprocessingFcnPtrs
, { rt_LoggedStateLabels } , ( NULL ) , ( NULL ) , ( NULL ) , {
rt_LoggedStateBlockNames } , { rt_LoggedStateNames } ,
rt_LoggedStateCrossMdlRef , rt_RTWLogDataTypeConvert , rt_LoggedStateIdxList
} ; static void * rt_LoggedStateSignalPtrs [ 5 ] ; rtliSetLogXSignalPtrs (
ssGetRTWLogInfo ( rtS ) , ( LogSignalPtrsType ) rt_LoggedStateSignalPtrs ) ;
rtliSetLogXSignalInfo ( ssGetRTWLogInfo ( rtS ) , & rt_LoggedStateSignalInfo
) ; rt_LoggedStateSignalPtrs [ 0 ] = ( void * ) & rtX . h3syypil3x [ 0 ] ;
rt_LoggedStateSignalPtrs [ 1 ] = ( void * ) & rtX . jd3u31j0d4 [ 0 ] ;
rt_LoggedStateSignalPtrs [ 2 ] = ( void * ) & rtX . mps1g4qw5x ;
rt_LoggedStateSignalPtrs [ 3 ] = ( void * ) & rtX . ho51nuolf0 ;
rt_LoggedStateSignalPtrs [ 4 ] = ( void * ) & rtX . l1swib0cik ; }
rtliSetLogT ( ssGetRTWLogInfo ( rtS ) , "tout" ) ; rtliSetLogX (
ssGetRTWLogInfo ( rtS ) , "" ) ; rtliSetLogXFinal ( ssGetRTWLogInfo ( rtS ) ,
"xFinal" ) ; rtliSetLogVarNameModifier ( ssGetRTWLogInfo ( rtS ) , "none" ) ;
rtliSetLogFormat ( ssGetRTWLogInfo ( rtS ) , 4 ) ; rtliSetLogMaxRows (
ssGetRTWLogInfo ( rtS ) , 0 ) ; rtliSetLogDecimation ( ssGetRTWLogInfo ( rtS
) , 1 ) ; rtliSetLogY ( ssGetRTWLogInfo ( rtS ) , "" ) ;
rtliSetLogYSignalInfo ( ssGetRTWLogInfo ( rtS ) , ( NULL ) ) ;
rtliSetLogYSignalPtrs ( ssGetRTWLogInfo ( rtS ) , ( NULL ) ) ; } { static
struct _ssStatesInfo2 statesInfo2 ; ssSetStatesInfo2 ( rtS , & statesInfo2 )
; } { static ssPeriodicStatesInfo periodicStatesInfo ;
ssSetPeriodicStatesInfo ( rtS , & periodicStatesInfo ) ; } { static
ssJacobianPerturbationBounds jacobianPerturbationBounds ;
ssSetJacobianPerturbationBounds ( rtS , & jacobianPerturbationBounds ) ; } {
static ssSolverInfo slvrInfo ; static boolean_T contStatesDisabled [ 7 ] ;
static real_T absTol [ 7 ] = { 1.0E-6 , 1.0E-6 , 1.0E-6 , 1.0E-6 , 1.0E-6 ,
1.0E-6 , 1.0E-6 } ; static uint8_T absTolControl [ 7 ] = { 0U , 0U , 0U , 0U
, 0U , 0U , 0U } ; static real_T contStateJacPerturbBoundMinVec [ 7 ] ;
static real_T contStateJacPerturbBoundMaxVec [ 7 ] ; static uint8_T
zcAttributes [ 1 ] = { ( ZC_EVENT_ALL_UP ) } ; static ssNonContDerivSigInfo
nonContDerivSigInfo [ 4 ] = { { 1 * sizeof ( real_T ) , ( char * ) ( & rtB .
i4argl4jpf ) , ( NULL ) } , { 1 * sizeof ( real_T ) , ( char * ) ( & rtB .
imnnlx3wl2 ) , ( NULL ) } , { 1 * sizeof ( real_T ) , ( char * ) ( & rtB .
o4fpfrvjxs ) , ( NULL ) } , { 1 * sizeof ( real_T ) , ( char * ) ( & rtB .
drymzmemf4 ) , ( NULL ) } } ; { int i ; for ( i = 0 ; i < 7 ; ++ i ) {
contStateJacPerturbBoundMinVec [ i ] = 0 ; contStateJacPerturbBoundMaxVec [ i
] = rtGetInf ( ) ; } } ssSetSolverRelTol ( rtS , 0.001 ) ; ssSetStepSize (
rtS , 0.0 ) ; ssSetMinStepSize ( rtS , 0.0 ) ; ssSetMaxNumMinSteps ( rtS , -
1 ) ; ssSetMinStepViolatedError ( rtS , 0 ) ; ssSetMaxStepSize ( rtS , 0.1 )
; ssSetSolverMaxOrder ( rtS , - 1 ) ; ssSetSolverRefineFactor ( rtS , 1 ) ;
ssSetOutputTimes ( rtS , ( NULL ) ) ; ssSetNumOutputTimes ( rtS , 0 ) ;
ssSetOutputTimesOnly ( rtS , 0 ) ; ssSetOutputTimesIndex ( rtS , 0 ) ;
ssSetZCCacheNeedsReset ( rtS , 0 ) ; ssSetDerivCacheNeedsReset ( rtS , 0 ) ;
ssSetNumNonContDerivSigInfos ( rtS , 4 ) ; ssSetNonContDerivSigInfos ( rtS ,
nonContDerivSigInfo ) ; ssSetSolverInfo ( rtS , & slvrInfo ) ;
ssSetSolverName ( rtS , "VariableStepAuto" ) ; ssSetVariableStepSolver ( rtS
, 1 ) ; ssSetSolverConsistencyChecking ( rtS , 0 ) ;
ssSetSolverAdaptiveZcDetection ( rtS , 0 ) ; ssSetSolverRobustResetMethod (
rtS , 0 ) ; ssSetAbsTolVector ( rtS , absTol ) ; ssSetAbsTolControlVector (
rtS , absTolControl ) ; ssSetSolverAbsTol_Obsolete ( rtS , absTol ) ;
ssSetSolverAbsTolControl_Obsolete ( rtS , absTolControl ) ;
ssSetJacobianPerturbationBoundsMinVec ( rtS , contStateJacPerturbBoundMinVec
) ; ssSetJacobianPerturbationBoundsMaxVec ( rtS ,
contStateJacPerturbBoundMaxVec ) ; ssSetSolverStateProjection ( rtS , 0 ) ;
ssSetSolverMassMatrixType ( rtS , ( ssMatrixType ) 0 ) ;
ssSetSolverMassMatrixNzMax ( rtS , 0 ) ; ssSetModelOutputs ( rtS , MdlOutputs
) ; ssSetModelUpdate ( rtS , MdlUpdate ) ; ssSetModelDerivatives ( rtS ,
MdlDerivatives ) ; ssSetSolverZcSignalAttrib ( rtS , zcAttributes ) ;
ssSetSolverNumZcSignals ( rtS , 1 ) ; ssSetModelZeroCrossings ( rtS ,
MdlZeroCrossings ) ; ssSetSolverConsecutiveZCsStepRelTol ( rtS ,
2.8421709430404007E-13 ) ; ssSetSolverMaxConsecutiveZCs ( rtS , 1000 ) ;
ssSetSolverConsecutiveZCsError ( rtS , 2 ) ; ssSetSolverMaskedZcDiagnostic (
rtS , 1 ) ; ssSetSolverIgnoredZcDiagnostic ( rtS , 1 ) ;
ssSetSolverMaxConsecutiveMinStep ( rtS , 1 ) ;
ssSetSolverShapePreserveControl ( rtS , 2 ) ; ssSetTNextTid ( rtS , INT_MIN )
; ssSetTNext ( rtS , rtMinusInf ) ; ssSetSolverNeedsReset ( rtS ) ;
ssSetNumNonsampledZCs ( rtS , 1 ) ; ssSetContStateDisabled ( rtS ,
contStatesDisabled ) ; ssSetSolverMaxConsecutiveMinStep ( rtS , 1 ) ; }
ssSetChecksumVal ( rtS , 0 , 3774017578U ) ; ssSetChecksumVal ( rtS , 1 ,
1901943471U ) ; ssSetChecksumVal ( rtS , 2 , 1607172169U ) ; ssSetChecksumVal
( rtS , 3 , 2576689990U ) ; { static const sysRanDType rtAlwaysEnabled =
SUBSYS_RAN_BC_ENABLE ; static RTWExtModeInfo rt_ExtModeInfo ; static const
sysRanDType * systemRan [ 5 ] ; gblRTWExtModeInfo = & rt_ExtModeInfo ;
ssSetRTWExtModeInfo ( rtS , & rt_ExtModeInfo ) ;
rteiSetSubSystemActiveVectorAddresses ( & rt_ExtModeInfo , systemRan ) ;
systemRan [ 0 ] = & rtAlwaysEnabled ; systemRan [ 1 ] = & rtAlwaysEnabled ;
systemRan [ 2 ] = & rtAlwaysEnabled ; systemRan [ 3 ] = & rtAlwaysEnabled ;
systemRan [ 4 ] = & rtAlwaysEnabled ; rteiSetModelMappingInfoPtr (
ssGetRTWExtModeInfo ( rtS ) , & ssGetModelMappingInfo ( rtS ) ) ;
rteiSetChecksumsPtr ( ssGetRTWExtModeInfo ( rtS ) , ssGetChecksums ( rtS ) )
; rteiSetTPtr ( ssGetRTWExtModeInfo ( rtS ) , ssGetTPtr ( rtS ) ) ; }
slsaDisallowedBlocksForSimTargetOP ( rtS ,
mr_untitled_restored_from_autosave_GetSimStateDisallowedBlocks ) ;
slsaGetWorkFcnForSimTargetOP ( rtS ,
mr_untitled_restored_from_autosave_GetDWork ) ; slsaSetWorkFcnForSimTargetOP
( rtS , mr_untitled_restored_from_autosave_SetDWork ) ;
rt_RapidReadMatFileAndUpdateParams ( rtS ) ; if ( ssGetErrorStatus ( rtS ) )
{ return rtS ; } return rtS ; }
#if defined(_MSC_VER)
#pragma optimize( "", on )
#endif
void MdlOutputsParameterSampleTime ( int_T tid ) { MdlOutputsTID3 ( tid ) ; }
