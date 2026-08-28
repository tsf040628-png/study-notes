#include "ext_types.h"
static DataTypeInfo rtDataTypeInfoTable [ ] = { { "real_T" , 0 , 8 } , {
"real32_T" , 1 , 4 } , { "int8_T" , 2 , 1 } , { "uint8_T" , 3 , 1 } , {
"int16_T" , 4 , 2 } , { "uint16_T" , 5 , 2 } , { "int32_T" , 6 , 4 } , {
"uint32_T" , 7 , 4 } , { "boolean_T" , 8 , 1 } , { "fcn_call_T" , 9 , 0 } , {
"int_T" , 10 , 4 } , { "pointer_T" , 11 , 8 } , { "action_T" , 12 , 8 } , {
"timer_uint32_pair_T" , 13 , 8 } , { "physical_connection" , 14 , 8 } , {
"int64_T" , 15 , 8 } , { "uint64_T" , 16 , 8 } , {
"struct_KSzUF3ZKX11R2nG5BR9DVE" , 17 , 96 } , {
"struct_nzio95uOTTdCwjTfdOIlUG" , 18 , 56 } , {
"struct_CkkyJlJR1tClO5r7TICQpH" , 19 , 288 } , {
"struct_RCP1oovUDF2zF6C9vcJmtG" , 20 , 48 } , {
"struct_FOoMlVQ4d9OgoZkrIa8vkE" , 21 , 248 } , {
"struct_99XE2S2bwAbmwGRM2FBzbH" , 22 , 5360 } , { "uint64_T" , 23 , 8 } , {
"int64_T" , 24 , 8 } , { "uint_T" , 25 , 32 } , { "char_T" , 26 , 8 } , {
"uchar_T" , 27 , 8 } , { "time_T" , 28 , 8 } } ; static uint_T
rtDataTypeSizes [ ] = { sizeof ( real_T ) , sizeof ( real32_T ) , sizeof (
int8_T ) , sizeof ( uint8_T ) , sizeof ( int16_T ) , sizeof ( uint16_T ) ,
sizeof ( int32_T ) , sizeof ( uint32_T ) , sizeof ( boolean_T ) , sizeof (
fcn_call_T ) , sizeof ( int_T ) , sizeof ( pointer_T ) , sizeof ( action_T )
, 2 * sizeof ( uint32_T ) , sizeof ( int32_T ) , sizeof ( int64_T ) , sizeof
( uint64_T ) , sizeof ( int32_T ) , sizeof ( int32_T ) , sizeof ( int32_T ) ,
sizeof ( int32_T ) , sizeof ( int32_T ) , sizeof ( int32_T ) , sizeof (
uint64_T ) , sizeof ( int64_T ) , sizeof ( uint_T ) , sizeof ( char_T ) ,
sizeof ( uchar_T ) , sizeof ( time_T ) } ; static const char_T *
rtDataTypeNames [ ] = { "real_T" , "real32_T" , "int8_T" , "uint8_T" ,
"int16_T" , "uint16_T" , "int32_T" , "uint32_T" , "boolean_T" , "fcn_call_T"
, "int_T" , "pointer_T" , "action_T" , "timer_uint32_pair_T" ,
"physical_connection" , "int64_T" , "uint64_T" ,
"struct_KSzUF3ZKX11R2nG5BR9DVE" , "struct_nzio95uOTTdCwjTfdOIlUG" ,
"struct_CkkyJlJR1tClO5r7TICQpH" , "struct_RCP1oovUDF2zF6C9vcJmtG" ,
"struct_FOoMlVQ4d9OgoZkrIa8vkE" , "struct_99XE2S2bwAbmwGRM2FBzbH" ,
"uint64_T" , "int64_T" , "uint_T" , "char_T" , "uchar_T" , "time_T" } ;
static DataTypeTransition rtBTransitions [ ] = { { ( char_T * ) ( & rtB .
jsclw05yf0 ) , 0 , 0 , 31 } , { ( char_T * ) ( & rtDW . kzfexk543o ) , 0 , 0
, 4 } , { ( char_T * ) ( & rtDW . imd2oqrndn . LoggedData [ 0 ] ) , 11 , 0 ,
9 } , { ( char_T * ) ( & rtDW . lj0mic5juo ) , 6 , 0 , 3 } , { ( char_T * ) (
& rtDW . jhwgseoyer ) , 10 , 0 , 1 } , { ( char_T * ) ( & rtDW . iop4i2vmt2 )
, 3 , 0 , 3 } , { ( char_T * ) ( & rtDW . p2hjggzkmk ) , 8 , 0 , 3 } } ;
static DataTypeTransitionTable rtBTransTable = { 7U , rtBTransitions } ;
static DataTypeTransition rtPTransitions [ ] = { { ( char_T * ) ( & rtP .
PIDController_D ) , 0 , 0 , 331 } } ; static DataTypeTransitionTable
rtPTransTable = { 1U , rtPTransitions } ;
