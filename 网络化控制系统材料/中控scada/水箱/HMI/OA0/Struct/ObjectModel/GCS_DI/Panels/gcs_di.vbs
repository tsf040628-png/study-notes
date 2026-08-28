Text13.Text = Form.TagDescription("@THIS@")
Text7.Text = Form.TagName("@THIS@")
a = Tag("@THIS@.OUT")

onColor = Form.GetTagOnColor("@THIS@.OUT")
offColor = Form.GetTagOffColor("@THIS@.OUT")
defaultColor = 13160660
'----------------------------------------------------------------

Sub Timer1_OnTimer()
    dwQua = Form.Quality("@THIS@.OUT")
    IF CLng(dwQua)=0 Then
    	Ellipse2.BackgroundColor = vbGreen
    	IF Form.Alarm("@THIS@.OUT")=True THEN
    		Ellipse2.BackgroundColor = vbRed	
		END IF
    	Text8.Text = "NR"
    	If Form.Tag("@THIS@.OUT") <> 0 Then
			Button13.BackgroundColor = onColor
			Button14.BackgroundColor = defaultColor
		Else
			Button13.BackgroundColor = defaultColor
			Button14.BackgroundColor = offColor
		End If
    Else
        Ellipse2.BackgroundColor = vbBlack
        Text8.Text = "RTDATA_BAD"
        Button13.BackgroundColor = defaultColor
		Button14.BackgroundColor = defaultColor
    End If
    ShowAlarm()  
End Sub

Sub ShowAlarm()
dwQua = Form.Quality("@THIS@.OUT")
IF Form.Alarm("@THIS@.OUT")=True And CLng(dwQua)=0 THEN
	If Form.Tag("@THIS@.OUT") = True Then
		Text9.Text="ON"
	ELSE
		Text9.Text="OFF"
	End IF
ELSE
	Text9.Text=""	
END IF
End Sub

'----------------------------------------------------------------
