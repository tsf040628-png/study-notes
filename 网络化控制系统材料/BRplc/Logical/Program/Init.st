

PROGRAM _INIT
	(* Insert code here *)
	ai3;
	ai2;
	ai4;
	ai5;
	ai6;
	ai7;
	ao1;
	ao2;	
	do1:=1;
	kp_base := 12.0;  // 基础Kp参数
	ki_base := 5.0;  // 基础Ki参数
	kd_base := 0.5;  // 基础Kd参数
	lastError := 0.0;
	ParaPID1.Gain :=12.0;
	ParaPID1.IntegrationTime :=5.0;
	ParaPID1.DerivativeTime :=0.5;
	ParaPID2.Gain :=3.0;
	ParaPID2.IntegrationTime :=2.7;
	ParaPID2.DerivativeTime :=0.1;
	ParaPID3.Gain :=8.0;
	ParaPID3.IntegrationTime :=20.0;
	ParaPID3.DerivativeTime :=0;
	ParaPID4.Gain :=3.0;
	ParaPID4.IntegrationTime :=5.0;
	ParaPID4.DerivativeTime :=0.2;
END_PROGRAM