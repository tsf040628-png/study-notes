
PROGRAM _CYCLIC
	(* Insert code here *)
	aa:=NOT aa;
	rLiquidmeterC:=(INT_TO_REAL(ai7)-800)*100/13700;//变频器液位
	rFlowmeterC:=INT_TO_REAL(ai4)*10/32767;//变频器流量
	rFlowmeterP:=INT_TO_REAL(ai2)*10/32767;//工频器流量
	rLiquidmeterP:=(INT_TO_REAL(ai6)-450)*100/4130;//工频器液位
	
	intValue := REAL_TO_INT(rLiquidmeterC * 10); // 四舍五入到整数
	rLiquidmeterC:= INT_TO_REAL(intValue) / 10; // 转换回REAL并除以10
	intValue := REAL_TO_INT( rFlowmeterC* 10); // 四舍五入到整数
	rFlowmeterC:= INT_TO_REAL(intValue) / 10; // 转换回REAL并除以10
	intValue := REAL_TO_INT( rFlowmeterP* 10); // 四舍五入到整数
	rFlowmeterP:= INT_TO_REAL(intValue) / 10; // 转换回REAL并除以10
	intValue := REAL_TO_INT( rLiquidmeterP* 10); // 四舍五入到整数
	rLiquidmeterP:= INT_TO_REAL(intValue) / 10; // 转换回REAL并除以10

	//每次循环时，更新时间 
	time := time + 0.01;  // 假设时间步长为0.01秒 

	//计算正弦波值 
	sine_wave_value := 20* SIN(0.2 * 3.14159* time )+80;
	

	FOR i:=0 TO 1 DO
		MpDataRegParCon[i].MpLink	:=ADR(gDataRecorder);
		MpDataRegParCon[i].Enable   := TRUE;
		
		
	END_FOR;
	MpDataRegParCon[0].PVName		:=ADR('rSetConverter');
	MpDataRegParCon[1].PVName		:=ADR('rLiquidmeterC');
	MpDataRecorder_0.DeviceName		:=ADR('MyData');
	MpDataRecorder_0.MpLink			:=ADR(gDataRecorder);
	MpDataRecorder_0.Enable         :=TRUE;
	MpDataRecorder_0.SamplingTime	:=tSamplingTime;
	tSamplingTime:=T#1000ms;
	MpDataRecorder_0.RecordMode		:=mpDATA_RECORD_MODE_TIME;
	//执行数据收集功能
	MpDataRecorder_0();
	FOR i:=0 TO 1DO
		MpDataRegParCon[i]();
	END_FOR;

	//单回路，手自动切换，前馈
	IF single OR feedforward THEN // 变频单容PID
		MTBasicsPID_1.Enable := 1;
	
		MTBasicsPID_1.PIDParameters := ParaPID1;
		MTBasicsPID_1.SetValue := rLevelSettingC;
		
		MTBasicsPID_1.ActValue := rLiquidmeterC;
		MTBasicsPID_1.MinOut := 0;
		MTBasicsPID_1.MaxOut := 50;
		MTBasicsPID_1.Update:=aa;
		MTBasicsPID_1();
		rSetConverter := MTBasicsPID_1.Out;

		IF manual THEN
			
			MTBasicsPID_1.Enable := 0;
		END_IF

		IF feedforward THEN // 前馈
		
			out := (MTBasicsPID_1.Out - 2);
			IF (MTBasicsPID_1.Out - 2) < 0 THEN
				out := 0;
			END_IF
			rSetConverter := out;
		END_IF
	END_IF
	//串级
	IF cascade THEN // 变频流量串级
		MTBasicsPID_3.Enable := 1;
		MTBasicsPID_3.PIDParameters := ParaPID2;
		MTBasicsPID_3.SetValue := rLevelSettingC;
		MTBasicsPID_3.ActValue := rLiquidmeterC;
		MTBasicsPID_3.MinOut := 0;
		MTBasicsPID_3.MaxOut := 10;
		MTBasicsPID_3.Update:=aa;
		MTBasicsPID_3();

		MTBasicsPID_2.Enable := 1;
		MTBasicsPID_2.PIDParameters := ParaPID3;
		MTBasicsPID_2.SetValue := MTBasicsPID_3.Out;
		MTBasicsPID_2.ActValue := rFlowmeterC;
		
		MTBasicsPID_2.MinOut := 0;
		MTBasicsPID_2.MaxOut := 50;
		MTBasicsPID_2.Update:=aa;
		MTBasicsPID_2();
		rSetConverter := MTBasicsPID_2.Out;
	END_IF
	// 变频水箱 流量比例控制
	IF DOUBLE THEN
		// 主回路
		rSetValve := sine_wave_value;//阀门开度
		//副回路
		MTBasicsPID_0.Enable := 1;
		MTBasicsPID_0.PIDParameters := ParaPID4;
		MTBasicsPID_0.SetValue := 2 * rFlowmeterP;
		MTBasicsPID_0.ActValue := rFlowmeterC;
		MTBasicsPID_0.MinOut := 0;
		MTBasicsPID_0.MaxOut := 50;
		MTBasicsPID_0.Update:=aa;
		MTBasicsPID_0();
		rSetConverter := MTBasicsPID_0.Out;
	ELSIF DOUBLE = 0 THEN
		MTBasicsPID_0.Enable := 0;
	END_IF;
	IF single OR cascade OR feedforward OR DOUBLE OR OpenLoop   THEN
		
		do1:=1;
	ELSE 
		do1:=0;
	END_IF;
	IF DOUBLE=0  AND single=0 AND feedforward=0 THEN
		rSetValve := 0;
	END_IF;
	
	
	// ------ 模糊PID控制逻辑 ------
	IF fuzz_PID THEN
		// 1. 计算误差、误差变化率
		error:= rLevelSettingC - rLiquidmeterC;
		errorRate:= error - lastError; // 需定义lastError变量
		// 2. 保存当前误差用于下一周期计算变化率
		lastError := error;

		// 3. 简单模糊逻辑：根据误差和误差率直接计算参数修正
		// 误差大时增大P，减小I（避免超调），增大D（加快响应）
		kp_corr := ABS(error) * 0.1;  // 误差越大，P越大
		ki_corr := -ABS(error) * 0.005; // 误差越大，I越小
		kd_corr := ABS(errorRate) * 0.2; // 误差变化率越大，D越大

		// 4. 限制修正量范围（防止参数异常）
		IF kp_corr > 1.0 THEN kp_corr := 1.0; END_IF;
		IF ki_corr < -0.05 THEN ki_corr := -0.05; END_IF;
		IF kd_corr > 1.0 THEN kd_corr := 1.0; END_IF;

		// 5. 计算最终PID参数
		fuzz_PID_Params.Gain := kp_base + kp_corr;
		fuzz_PID_Params.IntegrationTime := MAX(0, ki_base + ki_corr); // 确保I≥0
		fuzz_PID_Params.DerivativeTime := kd_base + kd_corr;

		// 6. 调用PID功能块
		MTBasicsPID_4.Enable := 1;
		MTBasicsPID_4.PIDParameters := fuzz_PID_Params;
		MTBasicsPID_4.SetValue := rLevelSettingC;
		MTBasicsPID_4.ActValue := rLiquidmeterC;
		MTBasicsPID_4.MinOut := 0;
		MTBasicsPID_4.MaxOut := 50;
		MTBasicsPID_4.Update := aa;
		MTBasicsPID_4();
		rSetConverter := MTBasicsPID_4.Out;
		

		END_IF;
	
	ao2:=REAL_TO_INT(rSetConverter/50*32767);//变频器频率
	ao1:=REAL_TO_INT(rSetValve/100*32767);//工频阀门开度
		END_PROGRAM
    