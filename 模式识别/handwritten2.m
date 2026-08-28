
% 手写数字识别完整系统


clear; clc; close all;

fprintf('=== 手写数字识别系统 ===\n');
fprintf('训练集: MATLAB内置数据集\n');
fprintf('测试集: MNIST数据集\n');
fprintf('开始时间: %s\n', datestr(now));

%% 第一步：直接训练模型
fprintf('\n--- 第一步：模型训练 ---\n');
[net, results, train_imds, test_imds] = train_model();

if isempty(net)
    fprintf('模型训练失败，程序退出\n');
    return;
end

fprintf('\n✓ 模型训练完成！\n');
fprintf('测试准确率: %.2f%%\n', results.accuracy * 100);
fprintf('训练用时: %.2f 分钟\n', results.trainingTime / 60);

%% 第二步：测试菜单
while true
    fprintf('\n=== 测试菜单 ===\n');
    fprintf('1. 测试单张图片\n');
    fprintf('2. 批量测试\n');
    fprintf('3. 在MNIST测试集上评估\n');
    fprintf('4. 显示训练结果\n');
    fprintf('5. 退出系统\n');
    
    choice = input('请选择测试功能 (1-5): ');
    
    switch choice
        case 1
            test_single_image(net, results);
        case 2
            batch_test(net, results);
        case 3
            evaluate_on_mnist(net, results, test_imds);
        case 4
            show_training_results(results, train_imds, test_imds);
        case 5
            fprintf('谢谢使用手写数字识别系统！\n');
            break;
        otherwise
            fprintf('无效选择，请重新输入！\n');
    end
end



%% 训练模型函数
function [net, results, train_imds, test_imds] = train_model()
fprintf('\n开始训练CNN模型...\n');

%% 1. 加载数据集 (MATLAB内置数据集)
fprintf('1. 加载数据集 (MATLAB内置数据集)...\n');

imds = load_training_dataset();
fprintf('数据集加载完成: %d 张图像\n', numel(imds.Files));

% 显示数据集统计
labelCount = countEachLabel(imds);
fprintf('数据集分布:\n');
for i = 1:height(labelCount)
    fprintf('  数字 %s: %d 张\n', char(labelCount.Label(i)), labelCount.Count(i));
end

%% 2. 划分训练集和测试集
fprintf('\n2. 划分训练集和测试集...\n');

% 从内置数据集中按比例随机分配
[train_imds, test_imds] = splitEachLabel(imds, 0.7, 'randomized');
fprintf('训练集: %d 张图像\n', numel(train_imds.Files));
fprintf('测试集: %d 张图像\n', numel(test_imds.Files));

%% 3. 数据预处理
fprintf('\n3. 数据预处理...\n');

inputSize = [28 28 1];
augimdsTrain = augmentedImageDatastore(inputSize, train_imds, 'ColorPreprocessing', 'none');
augimdsTest = augmentedImageDatastore(inputSize, test_imds, 'ColorPreprocessing', 'none');

fprintf('数据预处理完成\n');
fprintf('训练集: %d 张图像\n', numel(train_imds.Files));
fprintf('测试集: %d 张图像\n', numel(test_imds.Files));

%% 4. 构建CNN模型
fprintf('\n4. 构建CNN模型...\n');

layers = [
    % 输入层：28×28灰度图像
    imageInputLayer(inputSize, 'Name', 'input')
    
    % 第一卷积块：32个3×3卷积核
    convolution2dLayer(3, 32, 'Padding', 'same', 'Name', 'conv1')
    batchNormalizationLayer('Name', 'bn1')      % 批归一化，加速训练
    reluLayer('Name', 'relu1')                  % ReLU激活函数
    maxPooling2dLayer(2, 'Stride', 2, 'Name', 'pool1')  % 2×2最大池化
    
    % 第二卷积块：64个3×3卷积核  
    convolution2dLayer(3, 64, 'Padding', 'same', 'Name', 'conv2')
    batchNormalizationLayer('Name', 'bn2')
    reluLayer('Name', 'relu2')
    maxPooling2dLayer(2, 'Stride', 2, 'Name', 'pool2')
    
    % 第三卷积块：64个3×3卷积核
    convolution2dLayer(3, 64, 'Padding', 'same', 'Name', 'conv3')
    batchNormalizationLayer('Name', 'bn3')
    reluLayer('Name', 'relu3')
    
    % 全连接层
    fullyConnectedLayer(128, 'Name', 'fc1')     % 128个神经元
    reluLayer('Name', 'relu4')
    dropoutLayer(0.5, 'Name', 'dropout')        % 50%丢弃率，防止过拟合
    
    % 输出层
    fullyConnectedLayer(10, 'Name', 'fc2')      % 10个数字类别
    softmaxLayer('Name', 'softmax')             % 输出概率分布
    classificationLayer('Name', 'output')       % 分类输出
];
fprintf('CNN网络结构构建完成\n');

%% 5. 训练选项设置
fprintf('\n5. 设置训练参数...\n');

options = trainingOptions('adam', ...
    'InitialLearnRate', 0.001, ...      % 初始学习率
    'MaxEpochs', 8, ...                 % 最大训练轮数
    'MiniBatchSize', 128, ...           % 批大小
    'Shuffle', 'every-epoch', ...       % 每轮打乱数据
    'ValidationData', augimdsTest, ...  % 验证集
    'ValidationFrequency', 30, ...      % 每30次迭代验证一次
    'Verbose', true, ...                % 显示训练进度
    'Plots', 'training-progress', ...   % 显示训练曲线
    'ExecutionEnvironment', 'auto');    % 自动选择CPU/GPU

fprintf('开始训练...\n');

%% 6. 训练模型
startTime = tic;
[net, trainInfo] = trainNetwork(augimdsTrain, layers, options);
trainingTime = toc(startTime);

%% 7. 模型评估
fprintf('\n6. 模型评估...\n');

YPred = classify(net, augimdsTest);
YTest = test_imds.Labels;

accuracy = sum(YPred == YTest) / numel(YTest);
fprintf('测试集准确率: %.2f%%\n', accuracy * 100);

% 计算每个类别的准确率
classAccuracy = zeros(10, 1);
classCount = zeros(10, 1);
for i = 0:9
    idx = (YTest == categorical(i));
    classCount(i+1) = sum(idx);
    if classCount(i+1) > 0
        classAccuracy(i+1) = sum(YPred(idx) == YTest(idx)) / classCount(i+1);
    end
end

%% 8. 保存结果
results.accuracy = accuracy;
results.classAccuracy = classAccuracy;
results.trainingTime = trainingTime;
results.trainInfo = trainInfo;
results.trainingDataset = 'MATLAB内置手写数字数据集';
results.testingDataset = 'MNIST手写数字数据集';
results.trainingSamples = numel(train_imds.Files);
results.testingSamples = numel(test_imds.Files);
results.timestamp = datestr(now);

% 保存模型
model_filename = 'trained_digit_model.mat';
save(model_filename, 'net', 'results', 'layers');
fprintf('模型已保存为: %s\n', model_filename);

end

%% 测试单张图像函数
function test_single_image(net, results)
fprintf('\n=== 测试单张图像 ===\n');

% 选择图像文件
[file, path] = uigetfile({'*.jpg;*.png;*.bmp;*.tif;*.jpeg', ...
    '图像文件 (*.jpg, *.png, *.bmp, *.tif, *.jpeg)'}, ...
    '选择手写数字图像');
if isequal(file, 0)
    fprintf('未选择图像文件\n');
    return;
end
imagePath = fullfile(path, file);

fprintf('处理图像: %s\n', imagePath);

try
    % 读取和预处理图像
    img_original = imread(imagePath);
    
    % 显示结果
    figure('Name', '手写数字识别结果', 'Position', [100, 100, 1000, 400]);
    
    % 原始图像
    subplot(1, 3, 1);
    imshow(img_original);
    title('原始图像', 'FontSize', 12);
    
    % 预处理后的图像
    subplot(1, 3, 2);
    img_processed = preprocess_image(img_original);
    imshow(img_processed);
    title('预处理后图像 (28x28)', 'FontSize', 12);
    
    % 预测
    [prediction, scores] = classify(net, img_processed);
    confidence = max(scores);
    
    % 显示预测结果
    subplot(1, 3, 3);
    bar(0:9, scores, 'FaceColor', [0.2, 0.6, 0.8], 'EdgeColor', 'black');
    xlabel('数字', 'FontSize', 12);
    ylabel('置信度', 'FontSize', 12);
    title('预测置信度分布', 'FontSize', 12);
    grid on;
    
    % 高亮预测结果
    hold on;
    pred_idx = str2double(char(prediction));
    bar(pred_idx, scores(pred_idx+1), 'FaceColor', [0.8, 0.2, 0.2], 'EdgeColor', 'black');
    hold off;
    
    set(gca, 'XTick', 0:9, 'FontSize', 10);
    ylim([0, 1]);
    
    % 在主图上显示结果
    sgtitle(sprintf('预测结果: 数字 %s (置信度: %.2f%%)', ...
        char(prediction), confidence * 100), 'FontSize', 16, 'Color', 'blue');
    
    fprintf('\n预测结果:\n');
    fprintf('  数字: %s\n', char(prediction));
    fprintf('  置信度: %.2f%%\n', confidence * 100);
    
    % 显示前3个最可能的预测
    [sorted_scores, sorted_idx] = sort(scores, 'descend');
    fprintf('\nTop 3 预测:\n');
    for i = 1:3
        fprintf('  %d. 数字 %d: %.2f%%\n', i, sorted_idx(i)-1, sorted_scores(i) * 100);
    end
    
catch ME
    fprintf('处理图像时出错: %s\n', ME.message);
end

end

%% 批量测试函数
function batch_test(net, results)
fprintf('\n=== 批量测试 ===\n');

% 选择文件夹
folder = uigetdir('', '选择包含手写数字图像的文件夹');
if isequal(folder, 0)
    fprintf('未选择文件夹\n');
    return;
end

% 查找图像文件
image_extensions = {'*.jpg', '*.png', '*.bmp', '*.tif', '*.jpeg'};
image_files = [];
for i = 1:length(image_extensions)
    files = dir(fullfile(folder, image_extensions{i}));
    image_files = [image_files; files];
end

if isempty(image_files)
    fprintf('在选定文件夹中未找到图像文件\n');
    return;
end

fprintf('找到 %d 个图像文件\n', length(image_files));

% 批量处理
results_table = table();
correct_count = 0;

fprintf('\n开始批量测试...\n');
fprintf('%-20s %-8s %-12s %s\n', '文件名', '预测', '置信度', '状态');

for i = 1:length(image_files)
    file_path = fullfile(folder, image_files(i).name);
    
    try
        % 读取和预处理图像
        img = imread(file_path);
        img_processed = preprocess_image(img);
        
        % 预测
        [prediction, scores] = classify(net, img_processed);
        confidence = max(scores);
        
        % 从文件名猜测真实标签
        filename = image_files(i).name;
        if ~isempty(regexp(filename(1), '\d', 'once'))
            true_label = filename(1);
            status = strcmp(char(prediction), true_label);
            status_str = '✓';
            if status
                correct_count = correct_count + 1;
            else
                status_str = '✗';
            end
        else
            true_label = '未知';
            status_str = '-';
        end
        
        % 记录结果
        new_row = table({filename}, {char(prediction)}, confidence, {status_str}, ...
            'VariableNames', {'文件名', '预测数字', '置信度', '状态'});
        results_table = [results_table; new_row];
        
        fprintf('%-20s %-8s %-12.2f %s\n', filename, char(prediction), confidence, status_str);
        
    catch ME
        fprintf('%-20s %-8s %-12s %s\n', filename, '错误', '-', '✗');
    end
end

% 显示统计结果
fprintf('\n=== 批量测试结果 ===\n');
fprintf('总测试图像: %d\n', length(image_files));
if correct_count > 0
    accuracy = correct_count / length(image_files) * 100;
    fprintf('正确识别: %d\n', correct_count);
    fprintf('准确率: %.2f%%\n', accuracy);
end

% 显示结果表格
figure('Name', '批量测试结果', 'Position', [200, 200, 600, 400]);
if ~isempty(results_table)
    uitable('Data', table2cell(results_table), ...
        'ColumnName', {'文件名', '预测数字', '置信度', '状态'}, ...
        'Position', [20, 20, 560, 360]);
end

end

%% 在MNIST测试集上评估函数
function evaluate_on_mnist(net, results, test_imds)
fprintf('\n=== 在MNIST测试集上评估 ===\n');

% 检查测试集是否可用
if nargin < 3 || isempty(test_imds)
    fprintf('MNIST测试集不可用\n');
    
    % 尝试重新加载MNIST测试集
    fprintf('尝试重新加载MNIST测试集...\n');
    test_imds = load_mnist_testset();
    
    if isempty(test_imds)
        fprintf('MNIST测试集加载失败\n');
        return;
    else
        fprintf('MNIST测试集重新加载成功: %d 张图像\n', numel(test_imds.Files));
    end
end

fprintf('在MNIST测试集上进行评估...\n');
fprintf('测试集大小: %d 张图像\n', numel(test_imds.Files));

% 创建测试数据存储
inputSize = [28 28 1];
augimdsTest = augmentedImageDatastore(inputSize, test_imds, 'ColorPreprocessing', 'none');

% 预测
fprintf('进行预测...\n');
YPred = classify(net, augimdsTest);
YTest = test_imds.Labels;

% 计算准确率
accuracy = sum(YPred == YTest) / numel(YTest);
fprintf('MNIST测试集准确率: %.2f%%\n', accuracy * 100);

% 计算每个类别的准确率
classAccuracy = zeros(10, 1);
classCount = zeros(10, 1);
for i = 0:9
    idx = (YTest == categorical(i));
    classCount(i+1) = sum(idx);
    if classCount(i+1) > 0
        classAccuracy(i+1) = sum(YPred(idx) == YTest(idx)) / classCount(i+1);
    end
end

% 显示详细结果
figure('Name', 'MNIST测试集评估结果', 'Position', [100, 100, 1400, 700]);

% 混淆矩阵
subplot(2, 4, 1);
cm = confusionchart(YTest, YPred);
cm.Title = 'MNIST测试集混淆矩阵';

% 类别准确率
subplot(2, 4, 2);
bar(0:9, classAccuracy * 100, 'FaceColor', [0.2, 0.6, 0.8]);
xlabel('数字');
ylabel('准确率 (%)');
title('各类别准确率');
grid on;
ylim([0, 100]);

% 样本分布
subplot(2, 4, 3);
bar(0:9, classCount, 'FaceColor', [0.8, 0.6, 0.2]);
xlabel('数字');
ylabel('样本数量');
title('MNIST测试集样本分布');
grid on;

% 显示预测结果示例
subplot(2, 4, [5, 8]);
correct_idx = find(YPred == YTest);
wrong_idx = find(YPred ~= YTest);

fprintf('正确预测: %d 张, 错误预测: %d 张\n', length(correct_idx), length(wrong_idx));

% 随机选择5张正确和2张错误的预测结果
if length(correct_idx) >= 5 && length(wrong_idx) >= 2
    correct_samples = correct_idx(randperm(length(correct_idx), 5));
    wrong_samples = wrong_idx(randperm(length(wrong_idx), 2));
    display_idx = [correct_samples; wrong_samples];
else
    % 如果样本不足，使用所有可用的样本
    display_idx = [correct_idx; wrong_idx];
    display_idx = display_idx(1:min(7, length(display_idx)));
end

% 创建自定义显示
num_display = length(display_idx);
img_width = 28;
img_height = 28;
spacing = 10;
total_width = num_display * (img_width + spacing) - spacing;

% 创建空白画布
canvas_height = img_height + 40; % 为标签留出空间
canvas = ones(canvas_height, total_width);

% 放置图片和标签
x_pos = 1;
for i = 1:num_display
    idx = display_idx(i);
    img = readimage(test_imds, idx);
    
    % 将图片放到画布上
    canvas(1:img_height, x_pos:x_pos+img_width-1) = img;
    
    x_pos = x_pos + img_width + spacing;
end

% 显示画布
imshow(canvas, 'Border', 'tight');
hold on;

% 在图片下方添加标签
x_pos = 1;
for i = 1:num_display
    idx = display_idx(i);
    
    % 获取标签信息
    actual = char(YTest(idx));
    predicted = char(YPred(idx));
    if strcmp(actual, predicted)
        label_text = sprintf('%s ✓', actual);
        color = [0, 0.7, 0]; % 绿色
    else
        label_text = sprintf('%s → %s', actual, predicted);
        color = [0.8, 0, 0]; % 红色
    end
    
    % 计算文本位置（居中）
    text_x = x_pos + img_width/2;
    text_y = img_height + 20;
    
    % 使用text函数添加标签
    text(text_x, text_y, label_text, ...
        'Color', color, ...
        'FontSize', 12, ...
        'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'middle');
    
    x_pos = x_pos + img_width + spacing;
end

% 添加分隔线
line([1, total_width], [img_height+2, img_height+2], 'Color', 'k', 'LineWidth', 1);
hold off;

title('预测结果示例 (绿色✓:正确, 红色→:错误)', 'FontSize', 12);

sgtitle(sprintf('MNIST测试集评估结果 (准确率: %.2f%%)', accuracy * 100), 'FontSize', 16);

% 显示统计信息
fprintf('\n各类别在MNIST测试集上的准确率:\n');
for i = 0:9
    fprintf('  数字 %d: %.2f%% (%d个样本)\n', i, classAccuracy(i+1) * 100, classCount(i+1));
end

% 显示选择的样本详情
fprintf('\n预测结果示例详情:\n');
fprintf('正确预测 (5张):\n');
for i = 1:min(5, length(correct_samples))
    if i <= length(correct_samples)
        idx = correct_samples(i);
        fprintf('  样本 %d: 真实=%s, 预测=%s ✓\n', idx, char(YTest(idx)), char(YPred(idx)));
    end
end
fprintf('错误预测 (2张):\n');
for i = 1:min(2, length(wrong_samples))
    if i <= length(wrong_samples)
        idx = wrong_samples(i);
        fprintf('  样本 %d: 真实=%s, 预测=%s ✗\n', idx, char(YTest(idx)), char(YPred(idx)));
    end
end

end

%% 显示训练结果函数
function show_training_results(results, train_imds, test_imds)
fprintf('\n=== 训练结果总结 ===\n');

fprintf('训练信息:\n');
fprintf('  训练数据集: %s\n', results.trainingDataset);
fprintf('  训练样本数: %d\n', results.trainingSamples);
fprintf('  测试数据集: %s\n', results.testingDataset);
fprintf('  测试样本数: %d\n', results.testingSamples);
fprintf('  准确率: %.2f%%\n', results.accuracy * 100);
fprintf('  训练用时: %.2f 分钟\n', results.trainingTime / 60);
fprintf('  训练时间: %s\n', results.timestamp);

% 显示训练曲线
if isfield(results, 'trainInfo')
    figure('Name', '训练过程', 'Position', [100, 100, 800, 600]);
    
    if isfield(results.trainInfo, 'TrainingAccuracy')
        subplot(2, 1, 1);
        plot(results.trainInfo.TrainingAccuracy, 'b-', 'LineWidth', 2);
        hold on;
        if isfield(results.trainInfo, 'ValidationAccuracy')
            plot(results.trainInfo.ValidationAccuracy, 'r-', 'LineWidth', 2);
            legend('训练准确率', '验证准确率', 'Location', 'best');
        else
            legend('训练准确率', 'Location', 'best');
        end
        xlabel('迭代次数');
        ylabel('准确率 (%)');
        title('训练准确率曲线');
        grid on;
    end
    
    if isfield(results.trainInfo, 'TrainingLoss')
        subplot(2, 1, 2);
        plot(results.trainInfo.TrainingLoss, 'b-', 'LineWidth', 2);
        hold on;
        if isfield(results.trainInfo, 'ValidationLoss')
            plot(results.trainInfo.ValidationLoss, 'r-', 'LineWidth', 2);
            legend('训练损失', '验证损失', 'Location', 'best');
        else
            legend('训练损失', 'Location', 'best');
        end
        xlabel('迭代次数');
        ylabel('损失值');
        title('训练损失曲线');
        grid on;
    end
    
    sgtitle('训练过程可视化', 'FontSize', 14);
end

end

%% 辅助函数
function imds = load_training_dataset()
% 加载训练集函数
digitDatasetPath = fullfile(matlabroot, 'toolbox', 'nnet', 'nndemos', 'nndatasets', 'DigitDataset');
if exist(digitDatasetPath, 'dir')
    imds = imageDatastore(digitDatasetPath, 'IncludeSubfolders', true, 'LabelSource', 'foldernames');
    fprintf('成功加载MATLAB内置手写数字数据集\n');
else
    fprintf('内置数据集不存在，创建模拟数据集\n');
    imds = create_synthetic_dataset();
end
end

function test_imds = load_mnist_testset()
% 加载MNIST测试集函数
try
    [XTrain, YTrain, XTest, YTest] = digitTrain4DArrayData;
    test_imds = imageDatastore(XTest, 'Labels', categorical(YTest));
    fprintf('成功加载MNIST测试集\n');
catch
    fprintf('MNIST测试集加载失败\n');
    test_imds = [];
end
end

function img_processed = preprocess_image(img)
% 图像预处理函数
if size(img, 3) == 3
    img_gray = rgb2gray(img);
else
    img_gray = img;
end
img_resized = imresize(img_gray, [28, 28]);
if isinteger(img_resized)
    img_processed = im2single(img_resized);
else
    img_processed = img_resized;
end
img_processed = imadjust(img_processed);
end

function imds = create_synthetic_dataset()
% 创建模拟数据集函数
fprintf('创建模拟手写数字数据集...\n');

datasetDir = 'synthetic_digits';
if exist(datasetDir, 'dir')
    rmdir(datasetDir, 's');
end
mkdir(datasetDir);

% 为每个数字创建子目录
for i = 0:9
    mkdir(fullfile(datasetDir, num2str(i)));
end

% 生成模拟图像
numSamplesPerClass = 200;
for digit = 0:9
    for sample = 1:numSamplesPerClass
        img = zeros(28, 28);
        centerX = randi([8, 20]);
        centerY = randi([8, 20]);
        
        % 简化的数字形状
        [X, Y] = meshgrid(1:28, 1:28);
        switch digit
            case 0
                circle = ((X - centerX).^2 + (Y - centerY).^2) < 25;
                img(circle) = 1;
            case 1
                img(centerX-1:centerX+1, centerY-8:centerY+8) = 1;
            otherwise
                for j = 1:6
                    x = randi([max(1,centerX-5), min(28,centerX+5)]);
                    y = randi([max(1,centerY-5), min(28,centerY+5)]);
                    img(x, y) = 1;
                end
        end
        
        noise = randn(28, 28) * 0.1;
        img = img + noise;
        img = max(0, min(1, img));
        
        filename = sprintf('%d_%03d.png', digit, sample);
        imwrite(img, fullfile(datasetDir, num2str(digit), filename));
    end
end

imds = imageDatastore(datasetDir, 'IncludeSubfolders', true, 'LabelSource', 'foldernames');
fprintf('模拟数据集创建完成: %d 张图像\n', numel(imds.Files));
end