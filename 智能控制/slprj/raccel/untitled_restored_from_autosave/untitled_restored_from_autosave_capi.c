#include "rtw_capi.h"
#ifdef HOST_CAPI_BUILD
#include "untitled_restored_from_autosave_capi_host.h"
#define sizeof(s) ((size_t)(0xFFFF))
#undef rt_offsetof
#define rt_offsetof(s,el) ((uint16_T)(0xFFFF))
#define TARGET_CONST
#define TARGET_STRING(s) (s)
#ifndef SS_UINT64
#define SS_UINT64 23
#endif
#ifndef SS_INT64
#define SS_INT64 24
#endif
#else
#include "builtin_typeid_types.h"
#include "untitled_restored_from_autosave.h"
#include "untitled_restored_from_autosave_capi.h"
#include "untitled_restored_from_autosave_private.h"
#ifdef LIGHT_WEIGHT_CAPI
#define TARGET_CONST
#define TARGET_STRING(s)               ((NULL))
#else
#define TARGET_CONST                   const
#define TARGET_STRING(s)               (s)
#endif
#endif
static const rtwCAPI_Signals rtBlockSignals [ ] = { { 0 , 1 , TARGET_STRING (
"untitled_restored_from_autosave/Fuzzy Logic  Controller" ) , TARGET_STRING (
"" ) , 0 , 0 , 0 , 0 , 0 } , { 1 , 0 , TARGET_STRING (
"untitled_restored_from_autosave/Derivative" ) , TARGET_STRING ( "" ) , 0 , 0
, 1 , 0 , 1 } , { 2 , 0 , TARGET_STRING (
"untitled_restored_from_autosave/Gain" ) , TARGET_STRING ( "" ) , 0 , 0 , 1 ,
0 , 1 } , { 3 , 0 , TARGET_STRING ( "untitled_restored_from_autosave/Gain1" )
, TARGET_STRING ( "" ) , 0 , 0 , 1 , 0 , 1 } , { 4 , 0 , TARGET_STRING (
"untitled_restored_from_autosave/Gain2" ) , TARGET_STRING ( "" ) , 0 , 0 , 1
, 0 , 1 } , { 5 , 0 , TARGET_STRING ( "untitled_restored_from_autosave/Gain3"
) , TARGET_STRING ( "" ) , 0 , 0 , 1 , 0 , 1 } , { 6 , 0 , TARGET_STRING (
"untitled_restored_from_autosave/Gain5" ) , TARGET_STRING ( "" ) , 0 , 0 , 1
, 0 , 1 } , { 7 , 0 , TARGET_STRING (
"untitled_restored_from_autosave/Integrator" ) , TARGET_STRING ( "" ) , 0 , 0
, 1 , 0 , 1 } , { 8 , 0 , TARGET_STRING (
"untitled_restored_from_autosave/Product" ) , TARGET_STRING ( "" ) , 0 , 0 ,
1 , 0 , 1 } , { 9 , 0 , TARGET_STRING (
"untitled_restored_from_autosave/Product1" ) , TARGET_STRING ( "" ) , 0 , 0 ,
1 , 0 , 1 } , { 10 , 0 , TARGET_STRING (
"untitled_restored_from_autosave/Product2" ) , TARGET_STRING ( "" ) , 0 , 0 ,
1 , 0 , 1 } , { 11 , 0 , TARGET_STRING (
"untitled_restored_from_autosave/Step" ) , TARGET_STRING ( "ÊäÈë" ) , 0 , 0 ,
1 , 0 , 2 } , { 12 , 0 , TARGET_STRING (
"untitled_restored_from_autosave/Add" ) , TARGET_STRING ( "" ) , 0 , 0 , 1 ,
0 , 1 } , { 13 , 0 , TARGET_STRING ( "untitled_restored_from_autosave/Add1" )
, TARGET_STRING ( "" ) , 0 , 0 , 1 , 0 , 0 } , { 14 , 0 , TARGET_STRING (
"untitled_restored_from_autosave/Add2" ) , TARGET_STRING ( "" ) , 0 , 0 , 1 ,
0 , 0 } , { 15 , 0 , TARGET_STRING ( "untitled_restored_from_autosave/Add3" )
, TARGET_STRING ( "" ) , 0 , 0 , 1 , 0 , 0 } , { 16 , 0 , TARGET_STRING (
"untitled_restored_from_autosave/Sum" ) , TARGET_STRING ( "" ) , 0 , 0 , 1 ,
0 , 1 } , { 17 , 0 , TARGET_STRING ( "untitled_restored_from_autosave/Sum1" )
, TARGET_STRING ( "" ) , 0 , 0 , 1 , 0 , 1 } , { 18 , 0 , TARGET_STRING (
"untitled_restored_from_autosave/Sum2" ) , TARGET_STRING ( "ÊäÈë" ) , 0 , 0 ,
1 , 0 , 1 } , { 19 , 0 , TARGET_STRING (
"untitled_restored_from_autosave/Transfer Fcn" ) , TARGET_STRING ( "Ä£ºýpid"
) , 0 , 0 , 1 , 0 , 1 } , { 20 , 0 , TARGET_STRING (
"untitled_restored_from_autosave/Transfer Fcn1" ) , TARGET_STRING ( "pid" ) ,
0 , 0 , 1 , 0 , 1 } , { 21 , 1 , TARGET_STRING (
"untitled_restored_from_autosave/Fuzzy Logic  Controller/Defuzzify Outputs" )
, TARGET_STRING ( "" ) , 0 , 0 , 0 , 0 , 0 } , { 22 , 0 , TARGET_STRING (
 "untitled_restored_from_autosave/Fuzzy Logic  Controller/Defuzzify Outputs/is_active_c14_fuzwiz"
) , TARGET_STRING ( "is_active_c14_fuzwiz" ) , 0 , 1 , 1 , 0 , 0 } , { 23 , 0
, TARGET_STRING (
 "untitled_restored_from_autosave/Fuzzy Logic  Controller/Evaluate Rule Antecedents/is_active_c11_fuzwiz"
) , TARGET_STRING ( "is_active_c11_fuzwiz" ) , 0 , 1 , 1 , 0 , 0 } , { 24 , 0
, TARGET_STRING (
 "untitled_restored_from_autosave/Fuzzy Logic  Controller/Evaluate Rule Consequents/is_active_c15_fuzwiz"
) , TARGET_STRING ( "is_active_c15_fuzwiz" ) , 0 , 1 , 1 , 0 , 0 } , { 25 , 0
, TARGET_STRING (
 "untitled_restored_from_autosave/PID Controller/D Gain/Internal Parameters/Derivative Gain"
) , TARGET_STRING ( "" ) , 0 , 0 , 1 , 0 , 1 } , { 26 , 0 , TARGET_STRING (
"untitled_restored_from_autosave/PID Controller/Filter/Cont. Filter/Filter" )
, TARGET_STRING ( "" ) , 0 , 0 , 1 , 0 , 1 } , { 27 , 0 , TARGET_STRING (
"untitled_restored_from_autosave/PID Controller/Filter/Cont. Filter/SumD" ) ,
TARGET_STRING ( "" ) , 0 , 0 , 1 , 0 , 1 } , { 28 , 0 , TARGET_STRING (
 "untitled_restored_from_autosave/PID Controller/I Gain/Internal Parameters/Integral Gain"
) , TARGET_STRING ( "" ) , 0 , 0 , 1 , 0 , 1 } , { 29 , 0 , TARGET_STRING (
 "untitled_restored_from_autosave/PID Controller/Integrator/Continuous/Integrator"
) , TARGET_STRING ( "" ) , 0 , 0 , 1 , 0 , 1 } , { 30 , 0 , TARGET_STRING (
 "untitled_restored_from_autosave/PID Controller/N Gain/Internal Parameters/Filter Coefficient"
) , TARGET_STRING ( "" ) , 0 , 0 , 1 , 0 , 1 } , { 31 , 0 , TARGET_STRING (
 "untitled_restored_from_autosave/PID Controller/Parallel P Gain/Internal Parameters/Proportional Gain"
) , TARGET_STRING ( "" ) , 0 , 0 , 1 , 0 , 1 } , { 32 , 0 , TARGET_STRING (
"untitled_restored_from_autosave/PID Controller/Sum/Sum_PID/Sum" ) ,
TARGET_STRING ( "" ) , 0 , 0 , 1 , 0 , 1 } , { 0 , 0 , ( NULL ) , ( NULL ) ,
0 , 0 , 0 , 0 , 0 } } ; static const rtwCAPI_BlockParameters
rtBlockParameters [ ] = { { 33 , TARGET_STRING (
"untitled_restored_from_autosave/PID Controller" ) , TARGET_STRING ( "P" ) ,
0 , 1 , 0 } , { 34 , TARGET_STRING (
"untitled_restored_from_autosave/PID Controller" ) , TARGET_STRING ( "I" ) ,
0 , 1 , 0 } , { 35 , TARGET_STRING (
"untitled_restored_from_autosave/PID Controller" ) , TARGET_STRING ( "D" ) ,
0 , 1 , 0 } , { 36 , TARGET_STRING (
"untitled_restored_from_autosave/PID Controller" ) , TARGET_STRING ( "N" ) ,
0 , 1 , 0 } , { 37 , TARGET_STRING (
"untitled_restored_from_autosave/PID Controller" ) , TARGET_STRING (
"InitialConditionForIntegrator" ) , 0 , 1 , 0 } , { 38 , TARGET_STRING (
"untitled_restored_from_autosave/PID Controller" ) , TARGET_STRING (
"InitialConditionForFilter" ) , 0 , 1 , 0 } , { 39 , TARGET_STRING (
"untitled_restored_from_autosave/Constant" ) , TARGET_STRING ( "Value" ) , 0
, 1 , 0 } , { 40 , TARGET_STRING (
"untitled_restored_from_autosave/Constant1" ) , TARGET_STRING ( "Value" ) , 0
, 1 , 0 } , { 41 , TARGET_STRING (
"untitled_restored_from_autosave/Constant2" ) , TARGET_STRING ( "Value" ) , 0
, 1 , 0 } , { 42 , TARGET_STRING ( "untitled_restored_from_autosave/Gain" ) ,
TARGET_STRING ( "Gain" ) , 0 , 1 , 0 } , { 43 , TARGET_STRING (
"untitled_restored_from_autosave/Gain1" ) , TARGET_STRING ( "Gain" ) , 0 , 1
, 0 } , { 44 , TARGET_STRING ( "untitled_restored_from_autosave/Gain2" ) ,
TARGET_STRING ( "Gain" ) , 0 , 1 , 0 } , { 45 , TARGET_STRING (
"untitled_restored_from_autosave/Gain3" ) , TARGET_STRING ( "Gain" ) , 0 , 1
, 0 } , { 46 , TARGET_STRING ( "untitled_restored_from_autosave/Gain5" ) ,
TARGET_STRING ( "Gain" ) , 0 , 1 , 0 } , { 47 , TARGET_STRING (
"untitled_restored_from_autosave/Integrator" ) , TARGET_STRING (
"InitialCondition" ) , 0 , 1 , 0 } , { 48 , TARGET_STRING (
"untitled_restored_from_autosave/Signal Generator" ) , TARGET_STRING (
"Amplitude" ) , 0 , 1 , 0 } , { 49 , TARGET_STRING (
"untitled_restored_from_autosave/Signal Generator" ) , TARGET_STRING (
"Frequency" ) , 0 , 1 , 0 } , { 50 , TARGET_STRING (
"untitled_restored_from_autosave/Step" ) , TARGET_STRING ( "Time" ) , 0 , 1 ,
0 } , { 51 , TARGET_STRING ( "untitled_restored_from_autosave/Step" ) ,
TARGET_STRING ( "Before" ) , 0 , 1 , 0 } , { 52 , TARGET_STRING (
"untitled_restored_from_autosave/Step" ) , TARGET_STRING ( "After" ) , 0 , 1
, 0 } , { 53 , TARGET_STRING ( "untitled_restored_from_autosave/Transfer Fcn"
) , TARGET_STRING ( "A" ) , 0 , 2 , 0 } , { 54 , TARGET_STRING (
"untitled_restored_from_autosave/Transfer Fcn" ) , TARGET_STRING ( "C" ) , 0
, 3 , 0 } , { 55 , TARGET_STRING (
"untitled_restored_from_autosave/Transfer Fcn1" ) , TARGET_STRING ( "A" ) , 0
, 2 , 0 } , { 56 , TARGET_STRING (
"untitled_restored_from_autosave/Transfer Fcn1" ) , TARGET_STRING ( "C" ) , 0
, 3 , 0 } , { 57 , TARGET_STRING (
"untitled_restored_from_autosave/Fuzzy Logic  Controller/Output Sample Points"
) , TARGET_STRING ( "Value" ) , 0 , 4 , 0 } , { 0 , ( NULL ) , ( NULL ) , 0 ,
0 , 0 } } ; static int_T rt_LoggedStateIdxList [ ] = { - 1 } ; static const
rtwCAPI_Signals rtRootInputs [ ] = { { 0 , 0 , ( NULL ) , ( NULL ) , 0 , 0 ,
0 , 0 , 0 } } ; static const rtwCAPI_Signals rtRootOutputs [ ] = { { 0 , 0 ,
( NULL ) , ( NULL ) , 0 , 0 , 0 , 0 , 0 } } ; static const
rtwCAPI_ModelParameters rtModelParameters [ ] = { { 0 , ( NULL ) , 0 , 0 , 0
} } ;
#ifndef HOST_CAPI_BUILD
static void * rtDataAddrMap [ ] = { & rtB . fr4h5dj54d [ 0 ] , & rtB .
fs1dio0yp4 , & rtB . pb3vqurutu , & rtB . eor4kmm2nl , & rtB . epmjk4quew , &
rtB . hz2wgwxoa5 , & rtB . nuk1jkczgb , & rtB . at0xdo0olv , & rtB .
cs0wy2j3td , & rtB . ox0hoywkvi , & rtB . cggo2h024o , & rtB . drymzmemf4 , &
rtB . cdc0sw135r , & rtB . o4fpfrvjxs , & rtB . i4argl4jpf , & rtB .
imnnlx3wl2 , & rtB . ldwwyo3o25 , & rtB . gpdvvyaby1 , & rtB . ltrb204k1w , &
rtB . jsclw05yf0 , & rtB . mtvvtdqwk5 , & rtB . fr4h5dj54d [ 0 ] , & rtDW .
mogdnovftd , & rtDW . k5ym2fb3nr , & rtDW . iop4i2vmt2 , & rtB . elrthksloo ,
& rtB . i41r53b3ju , & rtB . eh4nyf5bdn , & rtB . mhvkogj2rx , & rtB .
hngztjhkol , & rtB . pvogxpbsih , & rtB . etz5njaqfp , & rtB . k2bfjvueof , &
rtP . PIDController_P , & rtP . PIDController_I , & rtP . PIDController_D , &
rtP . PIDController_N , & rtP . PIDController_InitialConditionForIntegrator ,
& rtP . PIDController_InitialConditionForFilter , & rtP . Constant_Value , &
rtP . Constant1_Value , & rtP . Constant2_Value , & rtP . Gain_Gain , & rtP .
Gain1_Gain , & rtP . Gain2_Gain , & rtP . Gain3_Gain , & rtP . Gain5_Gain , &
rtP . Integrator_IC , & rtP . SignalGenerator_Amplitude , & rtP .
SignalGenerator_Frequency , & rtP . Step_Time , & rtP . Step_Y0 , & rtP .
Step_YFinal , & rtP . TransferFcn_A [ 0 ] , & rtP . TransferFcn_C [ 0 ] , &
rtP . TransferFcn1_A [ 0 ] , & rtP . TransferFcn1_C [ 0 ] , & rtP .
OutputSamplePoints_Value [ 0 ] , } ; static int32_T * rtVarDimsAddrMap [ ] =
{ ( NULL ) } ;
#endif
static TARGET_CONST rtwCAPI_DataTypeMap rtDataTypeMap [ ] = { { "double" ,
"real_T" , 0 , 0 , sizeof ( real_T ) , ( uint8_T ) SS_DOUBLE , 0 , 0 , 0 } ,
{ "unsigned char" , "uint8_T" , 0 , 0 , sizeof ( uint8_T ) , ( uint8_T )
SS_UINT8 , 0 , 0 , 0 } } ;
#ifdef HOST_CAPI_BUILD
#undef sizeof
#endif
static TARGET_CONST rtwCAPI_ElementMap rtElementMap [ ] = { { ( NULL ) , 0 ,
0 , 0 , 0 } , } ; static const rtwCAPI_DimensionMap rtDimensionMap [ ] = { {
rtwCAPI_VECTOR , 0 , 2 , 0 } , { rtwCAPI_SCALAR , 2 , 2 , 0 } , {
rtwCAPI_VECTOR , 4 , 2 , 0 } , { rtwCAPI_VECTOR , 6 , 2 , 0 } , {
rtwCAPI_MATRIX_COL_MAJOR , 8 , 2 , 0 } } ; static const uint_T
rtDimensionArray [ ] = { 3 , 1 , 1 , 1 , 2 , 1 , 1 , 2 , 3 , 101 } ; static
const real_T rtcapiStoredFloats [ ] = { 0.1 , 0.0 , 1.0 } ; static const
rtwCAPI_FixPtMap rtFixPtMap [ ] = { { ( NULL ) , ( NULL ) ,
rtwCAPI_FIX_RESERVED , 0 , 0 , ( boolean_T ) 0 } , } ; static const
rtwCAPI_SampleTimeMap rtSampleTimeMap [ ] = { { ( const void * ) &
rtcapiStoredFloats [ 0 ] , ( const void * ) & rtcapiStoredFloats [ 1 ] , (
int8_T ) 2 , ( uint8_T ) 0 } , { ( const void * ) & rtcapiStoredFloats [ 1 ]
, ( const void * ) & rtcapiStoredFloats [ 1 ] , ( int8_T ) 0 , ( uint8_T ) 0
} , { ( const void * ) & rtcapiStoredFloats [ 1 ] , ( const void * ) &
rtcapiStoredFloats [ 2 ] , ( int8_T ) 1 , ( uint8_T ) 0 } } ; static
rtwCAPI_ModelMappingStaticInfo mmiStatic = { { rtBlockSignals , 33 ,
rtRootInputs , 0 , rtRootOutputs , 0 } , { rtBlockParameters , 25 ,
rtModelParameters , 0 } , { ( NULL ) , 0 } , { rtDataTypeMap , rtDimensionMap
, rtFixPtMap , rtElementMap , rtSampleTimeMap , rtDimensionArray } , "float"
, { 3774017578U , 1901943471U , 1607172169U , 2576689990U } , ( NULL ) , 0 ,
( boolean_T ) 0 , rt_LoggedStateIdxList } ; const
rtwCAPI_ModelMappingStaticInfo *
untitled_restored_from_autosave_GetCAPIStaticMap ( void ) { return &
mmiStatic ; }
#ifndef HOST_CAPI_BUILD
void untitled_restored_from_autosave_InitializeDataMapInfo ( void ) {
rtwCAPI_SetVersion ( ( * rt_dataMapInfoPtr ) . mmi , 1 ) ;
rtwCAPI_SetStaticMap ( ( * rt_dataMapInfoPtr ) . mmi , & mmiStatic ) ;
rtwCAPI_SetLoggingStaticMap ( ( * rt_dataMapInfoPtr ) . mmi , ( NULL ) ) ;
rtwCAPI_SetDataAddressMap ( ( * rt_dataMapInfoPtr ) . mmi , rtDataAddrMap ) ;
rtwCAPI_SetVarDimsAddressMap ( ( * rt_dataMapInfoPtr ) . mmi ,
rtVarDimsAddrMap ) ; rtwCAPI_SetInstanceLoggingInfo ( ( * rt_dataMapInfoPtr )
. mmi , ( NULL ) ) ; rtwCAPI_SetChildMMIArray ( ( * rt_dataMapInfoPtr ) . mmi
, ( NULL ) ) ; rtwCAPI_SetChildMMIArrayLen ( ( * rt_dataMapInfoPtr ) . mmi ,
0 ) ; }
#else
#ifdef __cplusplus
extern "C" {
#endif
void untitled_restored_from_autosave_host_InitializeDataMapInfo (
untitled_restored_from_autosave_host_DataMapInfo_T * dataMap , const char *
path ) { rtwCAPI_SetVersion ( dataMap -> mmi , 1 ) ; rtwCAPI_SetStaticMap (
dataMap -> mmi , & mmiStatic ) ; rtwCAPI_SetDataAddressMap ( dataMap -> mmi ,
( NULL ) ) ; rtwCAPI_SetVarDimsAddressMap ( dataMap -> mmi , ( NULL ) ) ;
rtwCAPI_SetPath ( dataMap -> mmi , path ) ; rtwCAPI_SetFullPath ( dataMap ->
mmi , ( NULL ) ) ; rtwCAPI_SetChildMMIArray ( dataMap -> mmi , ( NULL ) ) ;
rtwCAPI_SetChildMMIArrayLen ( dataMap -> mmi , 0 ) ; }
#ifdef __cplusplus
}
#endif
#endif
