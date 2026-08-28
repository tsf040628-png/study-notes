% 读取CSV文件（跳过第一行注释）
data = dlmread('1.csv', ',', 1, 0);

% 提取时间和液位数据
time = data(:, 1);
level = data(:, 2);

% 创建图形
figure('Color', 'white', 'Position', [100, 100, 900, 500]);

% 绘制液位变化曲线
plot(time, level, 'b-', 'LineWidth', 1.8);
grid on;

% 设置坐标轴标签和标题
xlabel('时间 (UnitX)', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('液位高度 (UnitY)', 'FontSize', 12, 'FontWeight', 'bold');
title('液位高度随时间变化趋势', 'FontSize', 14, 'FontWeight', 'bold');

% 设置坐标轴范围
xlim([min(time), max(time)]);
ylim([0, max(level)*1.1]);

% 添加数据统计信息
mean_level = mean(level);
max_level = max(level);
min_level = min(level);
text(max(time)*0.6, max(level)*0.8, ...
    sprintf('平均值: %.2f UnitY\n最大值: %.2f UnitY\n最小值: %.2f UnitY', ...
    mean_level, max_level, min_level), ...
    'FontSize', 10, 'BackgroundColor', 'white');

% 设置图形美观参数
set(gca, 'FontSize', 10, 'LineWidth', 1.2);
box on;