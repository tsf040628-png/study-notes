
function voice_analysis_gui
    % 创建主界面
    fig = figure('Name', '语音信号分析系统', 'NumberTitle', 'off', ...
                'Position', [100, 100, 1200, 750], 'MenuBar', 'none', ...
                'Color', [0.96, 0.96, 0.96], 'Resize', 'on');
  
    
    % 创建控制面板
    panel_controls = uipanel('Title', '控制面板', 'FontSize', 11, ...
                           'Position', [0.03, 0.85, 0.94, 0.12], ...
                           'BackgroundColor', [0.94, 0.94, 0.94], ...
                           'ShadowColor', [0.5, 0.5, 0.5]);
    
    % 创建分析结果显示面板
    panel_results = uipanel('Title', '分析结果', 'FontSize', 11, ...
                          'Position', [0.03, 0.08, 0.3, 0.75], ...
                          'BackgroundColor', [0.94, 0.94, 0.94], ...
                          'ShadowColor', [0.5, 0.5, 0.5]);
    
    % 创建波形显示面板
    panel_waveform = uipanel('Title', '波形显示', 'FontSize', 11, ...
                            'Position', [0.35, 0.08, 0.62, 0.75], ...
                            'BackgroundColor', [0.94, 0.94, 0.94], ...
                            'ShadowColor', [0.5, 0.5, 0.5]);
    
    % 在控制面板中添加控件
    button_width = 120;
    button_height = 40;
    button_spacing = 30;
    
    uicontrol('Parent', panel_controls, 'Style', 'pushbutton', ...
              'String', '加载音频文件', 'Position', [button_spacing, 15, button_width, button_height], ...
              'Callback', @load_audio, 'FontSize', 10, ...
              'BackgroundColor', [0.85, 0.85, 1], 'ForegroundColor', [0, 0, 0.5], ...
              'Tag', 'load_button');
    
    uicontrol('Parent', panel_controls, 'Style', 'pushbutton', ...
              'String', '开始录音', 'Position', [2*button_spacing+button_width, 15, button_width, button_height], ...
              'Callback', @start_recording, 'FontSize', 10, ...
              'BackgroundColor', [0.85, 1, 0.85], 'ForegroundColor', [0, 0.5, 0], ...
              'Tag', 'record_button');
    
    uicontrol('Parent', panel_controls, 'Style', 'pushbutton', ...
              'String', '停止录音', 'Position', [3*button_spacing+2*button_width, 15, button_width, button_height], ...
              'Callback', @stop_recording, 'FontSize', 10, ...
              'BackgroundColor', [1, 0.85, 0.85], 'ForegroundColor', [0.5, 0, 0], ...
              'Enable', 'off', 'Tag', 'stop_button');
    
    uicontrol('Parent', panel_controls, 'Style', 'pushbutton', ...
              'String', '分析信号', 'Position', [4*button_spacing+3*button_width, 15, button_width, button_height], ...
              'Callback', @analyze_signal, 'FontSize', 10, ...
              'BackgroundColor', [1, 1, 0.85], 'ForegroundColor', [0.5, 0.5, 0], ...
              'Enable', 'off', 'Tag', 'analyze_button');
    
    uicontrol('Parent', panel_controls, 'Style', 'pushbutton', ...
              'String', '保存录音', 'Position', [5*button_spacing+4*button_width, 15, button_width, button_height], ...
              'Callback', @save_recording, 'FontSize', 10, ...
              'BackgroundColor', [0.85, 1, 1], 'ForegroundColor', [0, 0.5, 0.5], ...
              'Enable', 'off', 'Tag', 'save_button');
    
    % 在结果面板中添加结果显示区域
    result_text = uicontrol('Parent', panel_results, 'Style', 'text', ...
                           'String', '请加载音频文件或录制语音后进行分析', ...
                           'Position', [20, 20, 340, 400], 'FontSize', 10, ...
                           'HorizontalAlignment', 'left', 'BackgroundColor', 'white');
    
    % 创建波形显示坐标轴
    ax_time = axes('Parent', panel_waveform, 'Position', [0.1, 0.55, 0.85, 0.35]);
    title(ax_time, '时域波形');
    xlabel(ax_time, '时间 (s)');
    ylabel(ax_time, '幅值');
    grid(ax_time, 'on');
    set(ax_time, 'XColor', [0.2, 0.2, 0.2], 'YColor', [0.2, 0.2, 0.2], ...
        'GridColor', [0.5, 0.5, 0.5]);
    
    ax_freq = axes('Parent', panel_waveform, 'Position', [0.1, 0.1, 0.85, 0.35]);
    title(ax_freq, '频域特性');
    xlabel(ax_freq, '频率 (Hz)');
    ylabel(ax_freq, '幅值 (dB)');
    grid(ax_freq, 'on');
    set(ax_freq, 'XColor', [0.2, 0.2, 0.2], 'YColor', [0.2, 0.2, 0.2], ...
        'GridColor', [0.5, 0.5, 0.5]);
    
    % 全局变量
    audio_data = [];
    fs = 44100; % 默认采样率
    recorder = [];
    is_recording = false;
    recorded_audio = []; % 存储录制的音频数据
    
    % 回调函数 - 加载音频文件
    function load_audio(~, ~)
        [filename, pathname] = uigetfile({'*.wav;*.mp3;*.ogg', '音频文件 (*.wav, *.mp3, *.ogg)'}, ...
                                        '选择音频文件');
        if isequal(filename, 0)
            return;
        end
        
        fullpath = fullfile(pathname, filename);
        try
            [audio_data, fs] = audioread(fullpath);
            if size(audio_data, 2) > 1
                audio_data = mean(audio_data, 2); % 转换为单声道
            end
            
            % 显示时域波形
            plot_time_domain();
            set(findobj(fig, 'Tag', 'analyze_button'), 'Enable', 'on');
            set(findobj(fig, 'Tag', 'save_button'), 'Enable', 'off');
            set(result_text, 'String', '音频文件加载成功！点击"分析信号"按钮进行分析。');
        catch e
            set(result_text, 'String', ['加载音频文件失败: ' e.message]);
        end
    end
    
    % 回调函数 - 开始录音
    function start_recording(~, ~)
        if is_recording
            return;
        end
        
        fs = 44100; % 设置采样率
        n_bits = 16; % 16位音频
        n_channels = 1; % 单声道
        
        recorder = audiorecorder(fs, n_bits, n_channels);
        record(recorder);
        is_recording = true;
        
        set(findobj(fig, 'Tag', 'load_button'), 'Enable', 'off');
        set(findobj(fig, 'Tag', 'record_button'), 'Enable', 'off');
        set(findobj(fig, 'Tag', 'stop_button'), 'Enable', 'on');
        set(findobj(fig, 'Tag', 'analyze_button'), 'Enable', 'off');
        set(findobj(fig, 'Tag', 'save_button'), 'Enable', 'off');
        set(result_text, 'String', '正在录音...请点击"停止录音"按钮结束录音。');
    end
    
    % 回调函数 - 停止录音
    function stop_recording(~, ~)
        if ~is_recording
            return;
        end
        
        stop(recorder);
        is_recording = false;
        recorded_audio = getaudiodata(recorder);
        audio_data = recorded_audio;
        
        % 显示时域波形
        plot_time_domain();
        set(findobj(fig, 'Tag', 'load_button'), 'Enable', 'on');
        set(findobj(fig, 'Tag', 'record_button'), 'Enable', 'on');
        set(findobj(fig, 'Tag', 'stop_button'), 'Enable', 'off');
        set(findobj(fig, 'Tag', 'analyze_button'), 'Enable', 'on');
        set(findobj(fig, 'Tag', 'save_button'), 'Enable', 'on');
        set(result_text, 'String', '录音完成！您可以点击"分析信号"按钮进行分析或"保存录音"按钮保存录音文件。');
    end
    
    % 回调函数 - 保存录音
    function save_recording(~, ~)
        if isempty(recorded_audio)
            set(result_text, 'String', '没有可保存的录音数据！');
            return;
        end
        
        [filename, pathname] = uiputfile({'*.wav', 'WAV音频文件 (*.wav)'}, ...
                                        '保存录音文件', 'my_recording.wav');
        if isequal(filename, 0)
            return; % 用户取消了保存
        end
        
        fullpath = fullfile(pathname, filename);
        try
            audiowrite(fullpath, recorded_audio, fs);
            set(result_text, 'String', sprintf('录音已成功保存到:\n%s', fullpath));
        catch e
            set(result_text, 'String', ['保存录音文件失败: ' e.message]);
        end
    end
    
    % 回调函数 - 分析信号
    function analyze_signal(~, ~)
        if isempty(audio_data)
            set(result_text, 'String', '没有可分析的音频数据！');
            return;
        end
        
        % 计算FFT
        N = length(audio_data);
        Y = fft(audio_data);
        P2 = abs(Y/N);
        P1 = P2(1:floor(N/2)+1);
        P1(2:end-1) = 2*P1(2:end-1);
        f = fs*(0:(N/2))/N;
        
        % 绘制频域图
        plot(ax_freq, f, 20*log10(P1), 'b', 'LineWidth', 1.5);
        xlim(ax_freq, [0, 5000]); % 限制频率范围到5kHz
        title(ax_freq, '频域特性');
        xlabel(ax_freq, '频率 (Hz)');
        ylabel(ax_freq, '幅值 (dB)');
        grid(ax_freq, 'on');
        
        % 音域分析
        analyze_vocal_range(f, P1);
    end
    
    % 绘制时域波形
    function plot_time_domain()
        t = (0:length(audio_data)-1)/fs;
        plot(ax_time, t, audio_data, 'b', 'LineWidth', 1.5);
        xlim(ax_time, [0, t(end)]);
        title(ax_time, '时域波形');
        xlabel(ax_time, '时间 (s)');
        ylabel(ax_time, '幅值');
        grid(ax_time, 'on');
    end
    
    % 音域分析函数
    function analyze_vocal_range(f, P)
        % 定义音域范围 (Hz)
        vocal_ranges = struct(...
            'male_bass', [82, 392], ...
            'male_baritone', [123, 493], ...
            'male_tenor', [164, 698], ...
            'female_alto', [82, 392], ...
            'female_mezzo', [123, 493], ...
            'female_soprano', [220, 1100]);
        
        % 找到主要频率成分
        [~, idx] = max(P);
        dominant_freq = f(idx);
        
        % 确定音域
        range_name = '';
        if dominant_freq >= vocal_ranges.male_bass(1) && dominant_freq <= vocal_ranges.male_bass(2)
            range_name = '男低音';
        elseif dominant_freq >= vocal_ranges.male_baritone(1) && dominant_freq <= vocal_ranges.male_baritone(2)
            range_name = '男中音';
        elseif dominant_freq >= vocal_ranges.male_tenor(1) && dominant_freq <= vocal_ranges.male_tenor(2)
            range_name = '男高音';
        elseif dominant_freq >= vocal_ranges.female_alto(1) && dominant_freq <= vocal_ranges.female_alto(2)
            range_name = '女低音';
        elseif dominant_freq >= vocal_ranges.female_mezzo(1) && dominant_freq <= vocal_ranges.female_mezzo(2)
            range_name = '女中音';
        elseif dominant_freq >= vocal_ranges.female_soprano(1) && dominant_freq <= vocal_ranges.female_soprano(2)
            range_name = '女高音';
        else
            range_name = '无法确定';
        end
        
        result_str = sprintf(['音域分析结果:\n\n' ...
                            '主要频率: %.2f Hz\n' ...
                            '音域类型: %s\n\n' ...
                            '参考音域范围:\n' ...
                            '------------------\n' ...
                            '男低音: 82-392Hz\n' ...
                            '男中音: 123-493Hz\n' ...
                            '男高音: 164-698Hz\n' ...
                            '女低音: 82-392Hz\n' ...
                            '女中音: 123-493Hz\n' ...
                            '女高音: 220-1100Hz'], ...
                            dominant_freq, range_name);
        
        set(result_text, 'String', result_str);
        
        % 在频域图上标记主要频率
        hold(ax_freq, 'on');
        plot(ax_freq, dominant_freq, 20*log10(P(idx)), 'ro', 'MarkerSize', 8, 'LineWidth', 2);
        text(ax_freq, dominant_freq, 20*log10(P(idx))+5, ...
            sprintf('%.1f Hz', dominant_freq), 'Color', 'r', 'FontSize', 10);
        hold(ax_freq, 'off');
    end
end