%% OPC UA实时监控系统 - 变频器频率与水位监控
clear; close all; clc;

% 配置参数
opcServerIP = '192.168.1.43';     % OPC服务器IP地址
opcServerPort = 18399;             % OPC服务器端口
updateInterval = 1;                % 数据更新间隔(秒)
maxDataPoints = 120;               % 图表显示的最大数据点数(2分钟数据)

% 节点名称配置（根据实际SCADA系统修改）
nodeNames = {
    '变频器频率1',    % 变频器频率节点
    '设定水位1',      % 设定水位节点  
    '实际水位1'       % 实际水位节点
};

% 初始化数据存储
timeStamps = NaT(maxDataPoints, 1);
frequencyData = nan(maxDataPoints, 1);
setLevelData = nan(maxDataPoints, 1);
actualLevelData = nan(maxDataPoints, 1);

%% 创建OPC UA连接
try
    % 建立连接
    opcUaClient = opcua(opcServerIP, opcServerPort);
    connect(opcUaClient);
    disp('OPC UA连接成功');
    
    % 查找节点
    freqNode = findNodeByName(opcUaClient.Namespace, nodeNames{1}, '-once');
    setLevelNode = findNodeByName(opcUaClient.Namespace, nodeNames{2}, '-once');
    actualLevelNode = findNodeByName(opcUaClient.Namespace, nodeNames{3}, '-once');
    
    % 验证节点
    if isempty(freqNode) || isempty(setLevelNode) || isempty(actualLevelNode)
        error('未找到所有必要节点，请检查节点名称');
    else
        disp('所有节点连接成功');
    end
    
    %% 创建实时监控图表
    fig = figure('Name', '水位与频率监控系统', 'NumberTitle', 'off', ...
                'Color', 'w', 'Position', [100 100 900 600]);
    
    % 水位监控子图
    subplot(2,1,1);
    hSetLevel = plot(NaT, nan, 'r-', 'LineWidth', 1.5, 'DisplayName', '设定水位');
    hold on;
    hActualLevel = plot(NaT, nan, 'b-', 'LineWidth', 1.5, 'DisplayName', '实际水位');
    hold off;
    title('水位监控');
    ylabel('水位 (mm)');
    legend('Location', 'northwest');
    grid on;
    set(gca, 'FontSize', 10);
    
    % 变频器频率子图
    subplot(2,1,2);
    hFrequency = plot(NaT, nan, 'g-', 'LineWidth', 1.5);
    title('变频器频率');
    ylabel('频率 (Hz)');
    xlabel('时间');
    grid on;
    set(gca, 'FontSize', 10);
    
    %% 实时数据采集循环
    disp('开始实时监控... (关闭窗口停止)');
    set(fig, 'CloseRequestFcn', @stopMonitoring);
    
    dataIndex = 1;
    while ishandle(fig)
        tic;
        currentTime = datetime('now');
        
        % 读取OPC UA节点数据
        try
            currentFreq = readValue(freqNode);
            currentSetLevel = readValue(setLevelNode);
            currentActualLevel = readValue(actualLevelNode);
        catch ME
            disp(['数据读取错误: ' ME.message]);
            currentFreq = NaN;
            currentSetLevel = NaN;
            currentActualLevel = NaN;
        end
        
        % 更新数据缓冲区
        if dataIndex <= maxDataPoints
            timeStamps(dataIndex) = currentTime;
            frequencyData(dataIndex) = currentFreq;
            setLevelData(dataIndex) = currentSetLevel;
            actualLevelData(dataIndex) = currentActualLevel;
            dataIndex = dataIndex + 1;
        else
            % 滚动缓冲区
            timeStamps = [timeStamps(2:end); currentTime];
            frequencyData = [frequencyData(2:end); currentFreq];
            setLevelData = [setLevelData(2:end); currentSetLevel];
            actualLevelData = [actualLevelData(2:end); currentActualLevel];
        end
        
        % 更新水位图表
        validIdx = ~isnat(timeStamps);
        currentTimes = timeStamps(validIdx);
        
        set(hSetLevel, 'XData', currentTimes, 'YData', setLevelData(validIdx));
        set(hActualLevel, 'XData', currentTimes, 'YData', actualLevelData(validIdx));
        
        % 自动调整Y轴范围
        subplot(2,1,1);
        if ~all(isnan(setLevelData)) || ~all(isnan(actualLevelData))
            minLevel = min([setLevelData; actualLevelData], [], 'omitnan');
            maxLevel = max([setLevelData; actualLevelData], [], 'omitnan');
            buffer = max(1, (maxLevel-minLevel)*0.1); % 10%缓冲
            ylim([minLevel-buffer, maxLevel+buffer]);
        end
        
        % 更新频率图表
        set(hFrequency, 'XData', currentTimes, 'YData', frequencyData(validIdx));
        
        subplot(2,1,2);
        if ~all(isnan(frequencyData))
            minFreq = min(frequencyData, [], 'omitnan');
            maxFreq = max(frequencyData, [], 'omitnan');
            buffer = max(0.5, (maxFreq-minFreq)*0.1); % 10%缓冲
            ylim([max(0, minFreq-buffer), maxFreq+buffer]);
        end
        
        % 添加当前值标注
        subplot(2,1,1);
        title(sprintf('水位监控 [设定: %.1f mm | 实际: %.1f mm]', ...
             currentSetLevel, currentActualLevel));
        
        subplot(2,1,2);
        title(sprintf('变频器频率 [当前: %.1f Hz]', currentFreq));
        
        drawnow;
        
        % 控制更新速率
        elapsed = toc;
        if elapsed < updateInterval
            pause(updateInterval - elapsed);
        end
    end
    
catch ME
    disp('发生错误:');
    disp(getReport(ME));
end

%% 清理资源
if exist('opcUaClient', 'var') && isvalid(opcUaClient)
    disconnect(opcUaClient);
    disp('已断开OPC UA连接');
end

disp('监控已停止');

%% 回调函数
function stopMonitoring(src, ~)
    delete(src);
end