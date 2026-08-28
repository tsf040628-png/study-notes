% 语音信号分析软件
% 功能：
% 1. 读取音频文件并分析时域和频域特性
% 2. 录制音频并分析音域

% 清除变量和关闭所有图形窗口


% 创建GUI界面
function VoiceSignalAnalysisGUI()
    % 创建图形窗口
    fig = figure('Name', '语音信号分析软件', 'NumberTitle', 'off', 'MenuBar', 'none', 'Resize', 'off', 'Position', [100, 100, 800, 600]);
    
    % 添加按钮控件
    btnLoad = uicontrol('Style', 'pushbutton', 'String', '加载音频文件', 'Position', [50, 500, 150, 30], 'Callback', @loadAudioFile);
    btnRecord = uicontrol('Style', 'pushbutton', 'String', '录制音频', 'Position', [250, 500, 150, 30], 'Callback', @recordAudio);
    btnAnalyze = uicontrol('Style', 'pushbutton', 'String', '分析信号', 'Position', [450, 500, 150, 30], 'Callback', @analyzeSignal);
    
    % 添加显示区域
    axes1 = axes('Position', [0.1, 0.6, 0.8, 0.35]);
    title(axes1, '时域波形');
    axes2 = axes('Position', [0.1, 0.2, 0.8, 0.35]);
    title(axes2, '频域波形');
    
    % 初始化变量
    global y fs recorder;
    y = [];
    fs = [];
    recorder = [];
end

% 加载音频文件
function loadAudioFile(~, ~)
    global y fs;
    [y, fs] = audioread(uigetfile('*.wav'));
    disp('音频文件加载完成');
end

% 录制音频
function recordAudio(~, ~)
    global recorder fs y;
    fs = 8000; % 设置采样频率
    recorder = audiorecorder(fs, 16, 1); % 创建音频录制对象
    disp('开始录制音频，请说话...');
    recordblocking(recorder, 5); % 录制5秒音频
    y = getaudiodata(recorder); % 获取录制的音频数据
    disp('音频录制完成');
end

% 分析信号
function analyzeSignal(~, ~)
    global y fs;
    if isempty(y)
        disp('请先加载或录制音频');
        return;
    end
    
    % 时域分析
    figure;
    subplot(2, 1, 1);
    plot(y);
    title('时域波形');
    xlabel('样本点');
    ylabel('幅值');
    
    % 频域分析
    Y = fft(y);
    N = length(y);
    f = (0:N-1)*(fs/N);
    subplot(2, 1, 2);
    plot(f, abs(Y));
    title('频域波形');
    xlabel('频率 (Hz)');
    ylabel('幅值');
    
    % 分析音域
    [f0, f1] = analyzePitch(y, fs);
    disp(['音域范围：', num2str(f0), 'Hz 到 ', num2str(f1), 'Hz']);
end

% 分析音域
function [f0, f1] = analyzePitch(y, fs)
    % 使用自相关法估计基频
    r = xcorr(y);
    [~, peakIndex] = max(r);
    period = peakIndex - length(y);
    f0 = fs / period;
    
    % 假设音域范围为基频的1到2倍
    f1 = 2 * f0;
    
    % 返回音域范围
    f0 = round(f0);
    f1 = round(f1);
end