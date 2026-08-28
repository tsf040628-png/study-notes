
PROGRAM _INIT
	(* Insert code here *)
	 
END_PROGRAM

PROGRAM _CYCLIC
	(* Insert code here *)
	bb:=NOT bb;
	
	PIDpara.Gain:=3;
	MTBasicsPID_0(Enable :=1 , PIDParameters := PIDpara, MinOut := 0, MaxOut := 100,  Update :=bb , SetValue :=20 , ActValue := 5);
	x:=MTBasicsPID_0.Out;
	
END_PROGRAM

PROGRAM _EXIT
	(* Insert code here *)
	 
END_PROGRAM

