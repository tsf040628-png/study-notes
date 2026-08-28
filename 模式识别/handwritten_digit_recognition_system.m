function handwritten_digit_recognition_svm()
% 手写数字识别系统 - 支持向量机(SVM)版本

clear; clc; close all;

fprintf('=== 手写数字识别系统 (SVM版本) ===\n');
fprintf('训练集: MATLAB内置数据集\n');
fprintf('测试集: MNIST数据集\n');
fprintf('算法: 支持向量机(SVM)\n');
fprintf('开始时间: %s\n', datestr(now));

%% 第一步：直接训练模型
fprintf('\n--- 第一步：模型训练 ---\n');
[svmModel, results, train_imds, test_imds, featureSize] = train_svm_model();

if isempty(svmModel)
    fprintf('模型训练失败，程序退出\n');
    return;
end

fprintf('\n✓ SVM模型训练完成！\n');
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
            test_single_image_svm(svmModel, results, featureSize);
        case 2
            batch_test_svm(svmModel, results, featureSize);
        case 3
            evaluate_on_mnist_svm(svmModel, results, test_imds, featureSize);
        case 4
            show_training_results_svm(results, train_imds, test_imds);
        case 5
            fprintf('谢谢使用手写数字识别系统！\n');
            break;
        otherwise
            fprintf('无效选择，请重新输入！\n');
    end
end

end

%% 训练SVM模型函数
function [svmModel, results, train_imds, test_imds, featureSize] = train_svm_model()
fprintf('\n开始训练SVM模型...\n');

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

%% 3. 特征提取
fprintf('\n3. 特征提取...\n');

% 提取HOG特征
fprintf('提取HOG特征...\n');
[trainFeatures, trainLabels] = extract_features(train_imds);
[testFeatures, testLabels] = extract_features(test_imds);

featureSize = size(trainFeatures, 2);
fprintf('特征提取完成\n');
fprintf('训练集特征: %d 个样本, %d 维特征\n', size(trainFeatures, 1), featureSize);
fprintf('测试集特征: %d 个样本, %d 维特征\n', size(testFeatures, 1), featureSize);

%% 4. 训练SVM模型
fprintf('\n4. 训练SVM模型...\n');

fprintf('使用线性SVM分类器...\n');
startTime = tic;

% 训练多类SVM分类器
template = templateSVM(...
    'KernelFunction', 'linear', ...
    'BoxConstraint', 1, ...
    'Standardize', true);

svmModel = fitcecoc(...
    trainFeatures, ...
    trainLabels, ...
    'Learners', template, ...
    'Coding', 'onevsone', ...
    'Verbose', 1);

trainingTime = toc(startTime);

fprintf('SVM模型训练完成\n');

%% 5. 模型评估
fprintf('\n5. 模型评估...\n');

% 预测测试集
testPredictions = predict(svmModel, testFeatures);
accuracy = sum(testPredictions == testLabels) / numel(testLabels);
fprintf('测试集准确率: %.2f%%\n', accuracy * 100);

% 计算每个类别的准确率
classAccuracy = zeros(10, 1);
classCount = zeros(10, 1);
for i = 0:9
    idx = (testLabels == categorical(i));
    classCount(i+1) = sum(idx);
    if classCount(i+1) > 0
        classAccuracy(i+1) = sum(testPredictions(idx) == testLabels(idx)) / classCount(i+1);
    end
end

%% 6. 保存结果
results.accuracy = accuracy;
results.classAccuracy = classAccuracy;
results.trainingTime = trainingTime;
results.trainingDataset = 'MATLAB内置手写数字数据集';
results.testingDataset = 'MNIST手写数字数据集';
results.trainingSamples = numel(train_imds.Files);
results.testingSamples = numel(test_imds.Files);
results.featureSize = featureSize;
results.algorithm = '支持向量机(SVM)';
results.timestamp = datestr(now);

% 保存模型
model_filename = 'trained_digit_svm_model.mat';
save(model_filename, 'svmModel', 'results', 'featureSize');
fprintf('模型已保存为: %s\n', model_filename);

end

%% 特征提取函数
function [features, labels] = extract_features(imds)
% 提取HOG特征
numImages = numel(imds.Files);
features = [];
labels = [];

% HOG参数
cellSize = [4, 4];
blockSize = [2, 2];
numBins = 9;

fprintf('提取HOG特征中...\n');
for i = 1:numImages
    % 读取和预处理图像
    img = readimage(imds, i);
    if size(img, 3) == 3
        img = rgb2gray(img);
    end
    img = imresize(img, [28, 28]);
    
    % 提取HOG特征
    hog = extractHOGFeatures(img, ...
        'CellSize', cellSize, ...
        'BlockSize', blockSize, ...
        'NumBins', numBins);
    
    features = [features; hog];
    labels = [labels; imds.Labels(i)];
    
    % 显示进度
    if mod(i, 1000) == 0
        fprintf('  已处理 %d/%d 张图像\n', i, numImages);
    end
end

fprintf('HOG特征提取完成\n');
end

%% 单张图像特征提取函数
function features = extract_single_image_features(img, featureSize)
% 为单张图像提取特征
if size(img, 3) == 3
    img = rgb2gray(img);
end
img = imresize(img, [28, 28]);

% 使用与训练时相同的HOG参数
cellSize = [4, 4];
blockSize = [2, 2];
numBins = 9;

features = extractHOGFeatures(img, ...
    'CellSize', cellSize, ...
    'BlockSize', blockSize, ...
    'NumBins', numBins);

% 确保特征维度一致
if length(features) > featureSize
    features = features(1:featureSize);
elseif length(features) < featureSize
    features(end+1:featureSize) = 0;
end

features = double(features);
end

%% 测试单张图像函数 (SVM版本)
function test_single_image_svm(svmModel, results, featureSize)
fprintf('\n=== 测试单张图像 (SVM) ===\n');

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
    figure('Name', '手写数字识别结果 (SVM)', 'Position', [100, 100, 1000, 400]);
    
    % 原始图像
    subplot(1, 3, 1);
    imshow(img_original);
    title('原始图像', 'FontSize', 12);
    
    % 预处理后的图像
    subplot(1, 3, 2);
    img_processed = preprocess_image(img_original);
    imshow(img_processed);
    title('预处理后图像 (28x28)', 'FontSize', 12);
    
    % 提取特征并预测
    features = extract_single_image_features(img_original, featureSize);
    [prediction, scores] = predict(svmModel, features);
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
    sgtitle(sprintf('SVM预测结果: 数字 %s (置信度: %.2f%%)', ...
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

%% 批量测试函数 (SVM版本)
function batch_test_svm(svmModel, results, featureSize)
fprintf('\n=== 批量测试 (SVM) ===\n');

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
        
        % 提取特征并预测
        features = extract_single_image_features(img, featureSize);
        [prediction, scores] = predict(svmModel, features);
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
figure('Name', '批量测试结果 (SVM)', 'Position', [200, 200, 600, 400]);
if ~isempty(results_table)
    uitable('Data', table2cell(results_table), ...
        'ColumnName', {'文件名', '预测数字', '置信度', '状态'}, ...
        'Position', [20, 20, 560, 360]);
end

end

%% 在MNIST测试集上评估函数 (SVM版本)
function evaluate_on_mnist_svm(svmModel, results, test_imds, featureSize)
fprintf('\n=== 在MNIST测试集上评估 (SVM) ===\n');

% 检查测试集是否可用
if nargin < 3 || isempty(test_imds)
    fprintf('MNIST测试集不可用\n');
    return;
end

fprintf('在MNIST测试集上进行评估...\n');
fprintf('测试集大小: %d 张图像\n', numel(test_imds.Files));

% 提取特征
fprintf('提取测试集特征...\n');
[testFeatures, testLabels] = extract_features(test_imds);

% 预测
fprintf('进行预测...\n');
testPredictions = predict(svmModel, testFeatures);

% 计算准确率
accuracy = sum(testPredictions == testLabels) / numel(testLabels);
fprintf('MNIST测试集准确率: %.2f%%\n', accuracy * 100);

% 计算每个类别的准确率
classAccuracy = zeros(10, 1);
classCount = zeros(10, 1);
for i = 0:9
    idx = (testLabels == categorical(i));
    classCount(i+1) = sum(idx);
    if classCount(i+1) > 0
        classAccuracy(i+1) = sum(testPredictions(idx) == testLabels(idx)) / classCount(i+1);
    end
end

% 显示详细结果
figure('Name', 'MNIST测试集评估结果 (SVM)', 'Position', [100, 100, 1400, 700]);

% 混淆矩阵
subplot(2, 4, 1);
cm = confusionchart(testLabels, testPredictions);
cm.Title = 'MNIST测试集混淆矩阵 (SVM)';

% 类别准确率
subplot(2, 4, 2);
bar(0:9, classAccuracy * 100, 'FaceColor', [0.2, 0.6, 0.8]);
xlabel('数字');
ylabel('准确率 (%)');
title('各类别准确率 (SVM)');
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
correct_idx = find(testPredictions == testLabels);
wrong_idx = find(testPredictions ~= testLabels);

fprintf('正确预测: %d 张, 错误预测: %d 张\n', length(correct_idx), length(wrong_idx));

% 随机选择5张正确和2张错误的预测结果
num_test_samples = numel(test_imds.Files);
if length(correct_idx) >= 5 && length(wrong_idx) >= 2
    correct_samples = correct_idx(randperm(length(correct_idx), 5));
    wrong_samples = wrong_idx(randperm(length(wrong_idx), 2));
    display_idx = [correct_samples; wrong_samples];
else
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
canvas_height = img_height + 40;
canvas = ones(canvas_height, total_width);

% 放置图片和标签
x_pos = 1;
for i = 1:num_display
    idx = display_idx(i);
    img = readimage(test_imds, idx);
    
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
    
    actual = char(testLabels(idx));
    predicted = char(testPredictions(idx));
    if strcmp(actual, predicted)
        label_text = sprintf('%s ✓', actual);
        color = [0, 0.7, 0];
    else
        label_text = sprintf('%s → %s', actual, predicted);
        color = [0.8, 0, 0];
    end
    
    text_x = x_pos + img_width/2;
    text_y = img_height + 20;
    
    text(text_x, text_y, label_text, ...
        'Color', color, ...
        'FontSize', 12, ...
        'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'middle');
    
    x_pos = x_pos + img_width + spacing;
end

line([1, total_width], [img_height+2, img_height+2], 'Color', 'k', 'LineWidth', 1);
hold off;

title('预测结果示例 (SVM) - 绿色✓:正确, 红色→:错误', 'FontSize', 12);

sgtitle(sprintf('MNIST测试集评估结果 (SVM) - 准确率: %.2f%%', accuracy * 100), 'FontSize', 16);

% 显示统计信息
fprintf('\n各类别在MNIST测试集上的准确率:\n');
for i = 0:9
    fprintf('  数字 %d: %.2f%% (%d个样本)\n', i, classAccuracy(i+1) * 100, classCount(i+1));
end

end

%% 显示训练结果函数 (SVM版本)
function show_training_results_svm(results, train_imds, test_imds)
fprintf('\n=== 训练结果总结 (SVM) ===\n');

fprintf('训练信息:\n');
fprintf('  算法: %s\n', results.algorithm);
fprintf('  训练数据集: %s\n', results.trainingDataset);
fprintf('  训练样本数: %d\n', results.trainingSamples);
fprintf('  测试数据集: %s\n', results.testingDataset);
fprintf('  测试样本数: %d\n', results.testingSamples);
fprintf('  特征维度: %d\n', results.featureSize);
fprintf('  准确率: %.2f%%\n', results.accuracy * 100);
fprintf('  训练用时: %.2f 分钟\n', results.trainingTime / 60);
fprintf('  训练时间: %s\n', results.timestamp);

fprintf('\nSVM算法特点:\n');
fprintf('  • 使用HOG特征提取\n');
fprintf('  • 线性核函数\n');
fprintf('  • 一对多(one-vs-one)多类分类\n');
fprintf('  • 适用于中小规模数据集\n');

end

%% 辅助函数 (与CNN版本相同)
function imds = load_training_dataset()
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
fprintf('创建模拟手写数字数据集...\n');

datasetDir = 'synthetic_digits_svm';
if exist(datasetDir, 'dir')
    rmdir(datasetDir, 's');
end
mkdir(datasetDir);

for i = 0:9
    mkdir(fullfile(datasetDir, num2str(i)));
end

numSamplesPerClass = 200;
for digit = 0:9
    for sample = 1:numSamplesPerClass
        img = zeros(28, 28);
        centerX = randi([8, 20]);
        centerY = randi([8, 20]);
        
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