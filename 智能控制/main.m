clear;clc;close;
tipper.fis = readfis('fuzzy.fis');
sim('untitled_restored_from_autosave.slx');
tout = ans.tout;
signal_data_fuzzy_pid = ans.ScopeData6.signals(1).values;
signal_data_input = ans.ScopeData6.signals(2).values;
signal_data_pid = ans.ScopeData6.signals(3).values;

% 计算模糊pid的稳态值（取最后一部分数据的平均值）
steady_state_idx_fuzzy_pid = round(length(tout) * 0.9):length(tout);
steady_state_value_fuzzy_pid = mean(signal_data_fuzzy_pid(steady_state_idx_fuzzy_pid));
% 计算模糊pid的超调量
[peak_value_fuzzy_pid, peak_index_fuzzy_pid] = max(signal_data_fuzzy_pid);
overshoot_fuzzy_pid = (peak_value_fuzzy_pid - steady_state_value_fuzzy_pid) / steady_state_value_fuzzy_pid * 100;
% 计算模糊pid的调节时间（5%误差带） - 修正逻辑
error_band = 0.05;
in_band_fuzzy_pid = abs(signal_data_fuzzy_pid - steady_state_value_fuzzy_pid) <= error_band * steady_state_value_fuzzy_pid;
% 查找首次进入误差带并保持的位置
if any(in_band_fuzzy_pid)
    settling_candidates = find(in_band_fuzzy_pid);
    for i = 1:length(settling_candidates)
        if all(in_band_fuzzy_pid(settling_candidates(i):end))
            settling_index_fuzzy_pid = settling_candidates(i);
            break;
        end
    end
    settling_time_fuzzy_pid = tout(settling_index_fuzzy_pid);
else
    settling_time_fuzzy_pid = NaN;
    warning('模糊PID信号未在仿真时间内达到5%误差带');
end
% 计算模糊pid的上升时间（10%-90%）
rise_10_idx_fuzzy_pid = find(signal_data_fuzzy_pid >= 0.1 * steady_state_value_fuzzy_pid, 1);
rise_90_idx_fuzzy_pid = find(signal_data_fuzzy_pid >= 0.9 * steady_state_value_fuzzy_pid, 1);
if ~isempty(rise_10_idx_fuzzy_pid) && ~isempty(rise_90_idx_fuzzy_pid)
    rise_time_fuzzy_pid = tout(rise_90_idx_fuzzy_pid) - tout(rise_10_idx_fuzzy_pid);
else
    rise_time_fuzzy_pid = NaN;
    warning('模糊PID无法计算上升时间（未达到10%-90%范围）');
end
% 计算模糊pid的峰值时间
peak_time_fuzzy_pid = tout(peak_index_fuzzy_pid);
% 计算模糊pid的稳态误差
steady_state_error_fuzzy_pid = abs(signal_data_fuzzy_pid(end) - steady_state_value_fuzzy_pid) / steady_state_value_fuzzy_pid * 100;

% 计算pid的稳态值（取最后一部分数据的平均值）
steady_state_idx_pid = round(length(tout) * 0.9):length(tout);
steady_state_value_pid = mean(signal_data_pid(steady_state_idx_pid));
% 计算pid的超调量
[peak_value_pid, peak_index_pid] = max(signal_data_pid);
overshoot_pid = (peak_value_pid - steady_state_value_pid) / steady_state_value_pid * 100;
% 计算pid的调节时间（5%误差带） - 修正逻辑
in_band_pid = abs(signal_data_pid - steady_state_value_pid) <= error_band * steady_state_value_pid;
% 查找首次进入误差带并保持的位置
if any(in_band_pid)
    settling_candidates = find(in_band_pid);
    for i = 1:length(settling_candidates)
        if all(in_band_pid(settling_candidates(i):end))
            settling_index_pid = settling_candidates(i);
            break;
        end
    end
    settling_time_pid = tout(settling_index_pid);
else
    settling_time_pid = NaN;
    warning('PID信号未在仿真时间内达到5%误差带');
end
% 计算pid的上升时间（10%-90%）
rise_10_idx_pid = find(signal_data_pid >= 0.1 * steady_state_value_pid, 1);
rise_90_idx_pid = find(signal_data_pid >= 0.9 * steady_state_value_pid, 1);
if ~isempty(rise_10_idx_pid) && ~isempty(rise_90_idx_pid)
    rise_time_pid = tout(rise_90_idx_pid) - tout(rise_10_idx_pid);
else
    rise_time_pid = NaN;
    warning('PID无法计算上升时间（未达到10%-90%范围）');
end
% 计算pid的峰值时间
peak_time_pid = tout(peak_index_pid);
% 计算pid的稳态误差
steady_state_error_pid = abs(signal_data_pid(end) - steady_state_value_pid) / steady_state_value_pid * 100;

% 在命令行显示参数对比表格
fprintf('\n\n===== 模糊PID与传统PID性能参数对比 =====\n');
fprintf('%-15s\t%-15s\t%-15s\n', '性能指标', '模糊PID', '传统PID');
fprintf('%-15s\t%-15.4f\t%-15.4f\n', '稳态值', steady_state_value_fuzzy_pid, steady_state_value_pid);
fprintf('%-15s\t%-15.2f%%\t%-15.2f%%\n', '超调量', overshoot_fuzzy_pid, overshoot_pid);
fprintf('%-15s\t%-15.4f\t%-15.4f\n', '调节时间(秒)', settling_time_fuzzy_pid, settling_time_pid);
fprintf('%-15s\t%-15.4f\t%-15.4f\n', '上升时间(秒)', rise_time_fuzzy_pid, rise_time_pid);
fprintf('%-15s\t%-15.4f\t%-15.4f\n', '峰值时间(秒)', peak_time_fuzzy_pid, peak_time_pid);
fprintf('%-15s\t%-15.2f%%\t%-15.2f%%\n', '稳态误差', steady_state_error_fuzzy_pid, steady_state_error_pid);