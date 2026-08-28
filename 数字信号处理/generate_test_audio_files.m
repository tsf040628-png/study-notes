function voice_analysis_gui_optimized
    % 创建主界面
    fig = figure('Name', '语音信号分析系统', 'NumberTitle', 'off', ...
                'Position', [100, 100, 1200, 800], 'MenuBar', 'none', ...
                'Color', [0.96, 0.96, 0.96], 'Resize', 'on');
  
    % 创建控制面板 - 增大高度
    panel_controls = uipanel('Title', '控制面板', 'FontSize', 12, ...
                           'Position', [0.03, 0.88, 0.94, 0.11], ...
                           'BackgroundColor', [0.94, 0.94, 0.94], ...
                           'HighlightColor', [0.5, 0.5, 0.5]);
    
    % 创建分析结果显示面板 - 增大高度
    panel_results = uipanel('Title', '分析结果', 'FontSize', 12, ...
                          'Position', [0.03, 0.08, 0.3, 0.78], ...
                          'BackgroundColor', [0.94, 0.94, 0.94], ...
                          'HighlightColor', [0.5, 0.5, 0.5]);
    
    % 创建波形显示面板 - 增大高度
    panel_waveform = uipanel('Title', '波形显示', 'FontSize', 12, ...
                            'Position', [0.35, 0.08, 0.62, 0.78], ...
                            'BackgroundColor', [0.94, 0.94, 0.94], ...
                            'HighlightColor', [0.5, 0.5, 0.5]);
    
    % 在控制面板中添加控件 - 调整按钮大小和间距
    button_width = 130;
    button_height = 30;
    button_spacing = 20;
    start_x = 20;
    
    uicontrol('Parent', panel_controls, 'Style', 'pushbutton', ...
              'String', '加载音频文件', 'Position', [start_x, 10, button_width, button_height], ...
              'Callback', @load_audio, 'FontSize', 10, ...
              'BackgroundColor', [0.85, 0.85, 1], 'ForegroundColor', [0, 0, 0.5], ...
              'Tag', 'load_button');
    
    uicontrol('Parent', panel_controls, 'Style', 'pushbutton', ...
              'String', '开始录音', 'Position', [start_x+button_width+button_spacing, 10, button_width, button_height], ...
              'Callback', @start_recording, 'FontSize', 10, ...
              'BackgroundColor', [0.85, 1, 0.85], 'ForegroundColor', [0, 0.5, 0], ...
              'Tag', 'record_button');
    
    uicontrol('Parent', panel_controls, 'Style', 'pushbutton', ...
              'String', '停止录音', 'Position', [start_x+2*(button_width+button_spacing), 10, button_width, button_height], ...
              'Callback', @stop_recording, 'FontSize', 10, ...
              'BackgroundColor', [1, 0.85, 0.85], 'ForegroundColor', [0.5, 0, 0], ...
              'Enable', 'off', 'Tag', 'stop_button');
    
    uicontrol('Parent', panel_controls, 'Style', 'pushbutton', ...
              'String', '分析信号', 'Position', [start_x+3*(button_width+button_spacing), 10, button_width, button_height], ...
              'Callback', @analyze_signal, 'FontSize', 10, ...
              'BackgroundColor', [1, 1, 0.85], 'ForegroundColor', [0.5, 0.5, 0], ...
              'Enable', 'off', 'Tag', 'analyze_button');
    
    uicontrol('Parent', panel_controls, 'Style', 'pushbutton', ...
              'String', '保存录音', 'Position', [start_x+4*(button_width+button_spacing), 10, button_width, button_height], ...
              'Callback', @save_recording, 'FontSize', 10, ...
              'BackgroundColor', [0.85, 1, 1], 'ForegroundColor', [0, 0.5, 0.5], ...
              'Enable', 'off', 'Tag', 'save_button');
    
    % 在结果面板中添加结果显示区域 
    result_text = uicontrol('Parent', panel_results, 'Style', 'text', ...
                           'String', '请加载音频文件或录制语音后进行分析', ...
                           'Position', [20, 20, 340, 500], 'FontSize', 11, ...
                           'HorizontalAlignment', 'left', 'BackgroundColor', 'white', ...
                           'Max', 100); % Max属性允许自动换行
    
    % 创建波形显示坐标轴 - 重新分配空间
    ax_time = axes('Parent', panel_waveform, 'Position', [0.1, 0.68, 0.85, 0.25]);
    title(ax_time, '时域波形', 'FontSize', 11);
    xlabel(ax_time, '时间 (s)', 'FontSize', 10);
    ylabel(ax_time, '幅值', 'FontSize', 10);
    grid(ax_time, 'on');
    set(ax_time, 'FontSize', 9, 'XColor', [0.2, 0.2, 0.2], 'YColor', [0.2, 0.2, 0.2], ...
        'GridColor', [0.5, 0.5, 0.5]);
    
    ax_freq = axes('Parent', panel_waveform, 'Position', [0.1, 0.36, 0.85, 0.25]);
    title(ax_freq, '频域幅值特性', 'FontSize', 11);
    xlabel(ax_freq, '频率 (Hz)', 'FontSize', 10);
    ylabel(ax_freq, '幅值 (dB)', 'FontSize', 10);
    grid(ax_freq, 'on');
    set(ax_freq, 'FontSize', 9, 'XColor', [0.2, 0.2, 0.2], 'YColor', [0.2, 0.2, 0.2], ...
        'GridColor', [0.5, 0.5, 0.5]);
    
    ax_phase = axes('Parent', panel_waveform, 'Position', [0.1, 0.04, 0.85, 0.25]);
    title(ax_phase, '相频特性', 'FontSize', 11);
    xlabel(ax_phase, '频率 (Hz)', 'FontSize', 10);
    ylabel(ax_phase, '相位 (rad)', 'FontSize', 10);
    grid(ax_phase, 'on');
    set(ax_phase, 'FontSize', 9, 'XColor', [0.2, 0.2, 0.2], 'YColor', [0.2, 0.2, 0.2], ...
        'GridColor', [0.5, 0.5, 0.5]);
    
    % 全局变量
    audio_data = [];
    fs = 44100;
    recorder = [];
    is_recording = false;
    recorded_audio = [];
    
    % 回调函数保持不变...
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
                audio_data = mean(audio_data, 2);
            end
            
            plot_time_domain();
            set(findobj(fig, 'Tag', 'analyze_button'), 'Enable', 'on');
            set(findobj(fig, 'Tag', 'save_button'), 'Enable', 'off');
            set(result_text, 'String', '音频文件加载成功！点击"分析信号"按钮进行分析。');
        catch e
            set(result_text, 'String', ['加载音频文件失败: ' e.message]);
        end
    end
    
    function start_recording(~, ~)
        if is_recording
            return;
        end
        
        fs = 44100;
        n_bits = 16;
        n_channels = 1;
        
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
    
    function stop_recording(~, ~)
        if ~is_recording
            return;
        end
        
        stop(recorder);
        is_recording = false;
        recorded_audio = getaudiodata(recorder);
        audio_data = recorded_audio;
        
        plot_time_domain();
        set(findobj(fig, 'Tag', 'load_button'), 'Enable', 'on');
        set(findobj(fig, 'Tag', 'record_button'), 'Enable', 'on');
        set(findobj(fig, 'Tag', 'stop_button'), 'Enable', 'off');
        set(findobj(fig, 'Tag', 'analyze_button'), 'Enable', 'on');
        set(findobj(fig, 'Tag', 'save_button'), 'Enable', 'on');
        set(result_text, 'String', '录音完成！您可以点击"分析信号"按钮进行分析或"保存录音"按钮保存录音文件。');
    end
    
    function save_recording(~, ~)
        if isempty(recorded_audio)
            set(result_text, 'String', '没有可保存的录音数据！');
            return;
        end
        
        [filename, pathname] = uiputfile({'*.wav', 'WAV音频文件 (*.wav)'}, ...
                                        '保存录音文件', 'my_recording.wav');
        if isequal(filename, 0)
            return;
        end
        
        fullpath = fullfile(pathname, filename);
        try
            audiowrite(fullpath, recorded_audio, fs);
            set(result_text, 'String', sprintf('录音已成功保存到:\n%s', fullpath));
        catch e
            set(result_text, 'String', ['保存录音文件失败: ' e.message]);
        end
    end
    
    function analyze_signal(~, ~)
        if isempty(audio_data)
            set(result_text, 'String', '没有可分析的音频数据！');
            return;
        end
        
        N = length(audio_data);
        Y = fft(audio_data);
        P2 = abs(Y/N);
        P1 = P2(1:floor(N/2)+1);
        P1(2:end-1) = 2*P1(2:end-1);
        f = fs*(0:(N/2))/N;
        
        phase = angle(Y(1:floor(N/2)+1));
        phase_unwrapped = unwrap(phase);
        
        % 绘制频域幅值特性
        plot(ax_freq, f, 20*log10(P1), 'b', 'LineWidth', 1.5);
        xlim(ax_freq, [0, 5000]);
        title(ax_freq, '频域幅值特性', 'FontSize', 11);
        xlabel(ax_freq, '频率 (Hz)', 'FontSize', 10);
        ylabel(ax_freq, '幅值 (dB)', 'FontSize', 10);
        grid(ax_freq, 'on');
        
        % 绘制相频特性
        plot(ax_phase, f, phase_unwrapped, 'm', 'LineWidth', 1.5);
        xlim(ax_phase, [0, 5000]);
        title(ax_phase, '相频特性', 'FontSize', 11);
        xlabel(ax_phase, '频率 (Hz)', 'FontSize', 10);
        ylabel(ax_phase, '相位 (rad)', 'FontSize', 10);
        grid(ax_phase, 'on');
        
        analyze_vocal_range(f, P1);
    end
    
    function plot_time_domain()
        t = (0:length(audio_data)-1)/fs;
        plot(ax_time, t, audio_data, 'b', 'LineWidth', 1.5);
        xlim(ax_time, [0, t(end)]);
        title(ax_time, '时域波形', 'FontSize', 11);
        xlabel(ax_time, '时间 (s)', 'FontSize', 10);
        ylabel(ax_time, '幅值', 'FontSize', 10);
        grid(ax_time, 'on');
    end
    
    function analyze_vocal_range(f, P)
        vocal_ranges = struct(...
            'male_bass', [82, 392], ...
            'male_baritone', [123, 493], ...
            'male_tenor', [164, 698], ...
            'female_alto', [82, 392], ...
            'female_mezzo', [123, 493], ...
            'female_soprano', [220, 1100]);
        
        [~, idx] = max(P);
        dominant_freq = f(idx);
        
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
        
        hold(ax_freq, 'on');
        plot(ax_freq, dominant_freq, 20*log10(P(idx)), 'ro', 'MarkerSize', 8, 'LineWidth', 2);
        text(ax_freq, dominant_freq, 20*log10(P(idx))+5, ...
            sprintf('%.1f Hz', dominant_freq), 'Color', 'r', 'FontSize', 10);
        hold(ax_freq, 'off');
        
        hold(ax_phase, 'on');
        plot(ax_phase, dominant_freq, 0, 'ro', 'MarkerSize', 8, 'LineWidth', 2);
        text(ax_phase, dominant_freq, 0+0.5, ...
            sprintf('%.1f Hz', dominant_freq), 'Color', 'r', 'FontSize', 10);
        hold(ax_phase, 'off');
    end
end