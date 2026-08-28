Text1.Text = Form.TagName("@THIS@")
Text7.Text = Form.TagDescription("@THIS@")

a = TAG("@THIS@.IN")
onColor = Form.GetTagOnColor("@THIS@.IN")
offColor = Form.GetTagOffColor("@THIS@.IN")
defaultColor = 13160660
'----------------------------------------------------------------
Sub Timer1_OnTimer()
    dwQua = Form.Quality("@THIS@.IN")
    IF CLng(dwQua)=0 Then
    	Ellipse1.BackgroundColor = vbGreen
    	IF Form.Alarm("@THIS@.IN")=True THEN
    		Ellipse1.BackgroundColor = vbRed	
		END IF
    	Text2.Text = "NR"
    	If Form.Tag("@THIS@.IN") <> 0 Then
			Button6.BackgroundColor = onColor
			Button7.BackgroundColor = defaultColor
		Else
			Button6.BackgroundColor = defaultColor
			Button7.BackgroundColor = offColor
		End If
    Else
        Ellipse1.BackgroundColor = vbBlack
        Text2.Text = "RTDATA_BAD"
        Button6.BackgroundColor = defaultColor
		Button7.BackgroundColor = defaultColor
    End If  
    ShowAlarm()  
End Sub

Sub ShowAlarm()
dwQua = Form.Quality("@THIS@.IN")
IF Form.Alarm("@THIS@.IN")=True And CLng(dwQua)=0 THEN
	If Form.Tag("@THIS@.IN") = True Then
		Text3.Text="ON"
	ELSE
		Text3.Text="OFF"
	End IF
ELSE
	Text3.Text=""	
END IF
End Sub