'---------------------------------------------
'SUPCON
'
'Created:2025-06-09	Creator:
'---------------------------------------------


'----------------------------------------------------------------
Sub Button2_OnLButtonUp(nFlag, x, y)
	dim username
dim usepwd
dim bsuc
username= name.GetCurText
userpwd= pwd.GetCurText
bsuc=App.login(username,userpwd,"Team0001")
if bsuc=0 then
App.MsgBox "login failed","warning",1
end if
End Sub
