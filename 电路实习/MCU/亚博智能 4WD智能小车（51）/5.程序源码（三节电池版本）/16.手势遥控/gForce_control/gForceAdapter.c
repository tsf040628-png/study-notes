#include "gForceAdapter.h"

enum GF_Gesture g_enumGesture;

void gForceAdapter(unsigned char * Date)
{
	if( *(Date+2) == 0x8f )	 //´øPackage ID
	{
		g_enumGesture = (*(Date+5));	
	}
	else if( *(Date+2) == 0x0f ) // ²»´ø
	{
		g_enumGesture = (*(Date+4));
	}	
}