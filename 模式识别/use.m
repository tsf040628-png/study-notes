function simpleImprovedEyeDetection()
    % 简化的改进眼睛识别应用程序
    % 使用几何约束和对称性避免误识别鼻孔
    
    fprintf('=== 改进的眼睛识别应用程序 ===\n');
    
    % 加载训练好的模型
    try
        modelFile = 'neural_network_eye_detector.mat';
        if ~exist(modelFile, 'file')
            fprintf('错误：找不到模型文件 %s\n', modelFile);
            fprintf('请确保模型文件在当前目录下\n');
            return;
        end
        
        loadedData = load(modelFile);
        trainedNet = loadedData.trainedNet;
        fprintf('✓ 神经网络模型加载成功\n');
    catch ME
        fprintf('加载模型失败: %s\n', ME.message);
        return;
    end
    
    % 让用户选择图片
    selectAndDetect(trainedNet);
end

function selectAndDetect(trainedNet)
    % 选择图片并进行眼睛检测
    
    fprintf('\n请选择要检测眼睛的图片...\n');
    
    [filename, pathname] = uigetfile({...
        '*.jpg;*.jpeg;*.png;*.bmp;*.pgm;*.tif', '图片文件'});
    
    if isequal(filename, 0)
        fprintf('用户取消选择\n');
        return;
    end
    
    imgPath = fullfile(pathname, filename);
    fprintf('已选择图片: %s\n', filename);
    
    % 读取图片
    try
        originalImg = imread(imgPath);
        if size(originalImg, 3) == 3
            grayImg = rgb2gray(originalImg);
        else
            grayImg = originalImg;
        end
        fprintf('✓ 图片加载成功\n');
    catch ME
        fprintf('读取图片失败: %s\n', ME.message);
        return;
    end
    
    % 检测眼睛
    fprintf('正在检测眼睛...\n');
    [detectedEyes, faceInfo] = detectEyesSimpleImproved(grayImg, trainedNet);
    
    fprintf('检测到 %d 个人脸，%d 个眼睛\n', faceInfo.faceCount, size(detectedEyes, 1));
    
    % 显示结果
    showSimpleResult(originalImg, detectedEyes, faceInfo, filename);
end

function [detectedEyes, faceInfo] = detectEyesSimpleImproved(img, trainedNet)
    % 简化的改进眼睛检测算法
    
    detectedEyes = [];
    faceInfo = struct();
    
    % 检测人脸
    try
        faceDetector = vision.CascadeObjectDetector();
        faceDetector.MergeThreshold = 4;
        bboxFaces = step(faceDetector, img);
        faceInfo.faceCount = size(bboxFaces, 1);
        faceInfo.faceBoxes = bboxFaces;
    catch
        faceInfo.faceCount = 0;
        bboxFaces = [];
    end
    
    if faceInfo.faceCount == 0
        return;
    end
    
    % 在每个人脸中检测眼睛
    for i = 1:faceInfo.faceCount
        faceBox = bboxFaces(i, :);
        
        % 使用几何约束定义眼睛搜索区域
        [leftEyeRegion, rightEyeRegion] = getEyeRegionsWithConstraints(faceBox);
        
        % 在左眼区域检测
        if isRegionValid(leftEyeRegion, size(img))
            leftEyes = detectInRegion(img, leftEyeRegion, trainedNet);
            detectedEyes = [detectedEyes; leftEyes];
        end
        
        % 在右眼区域检测
        if isRegionValid(rightEyeRegion, size(img))
            rightEyes = detectInRegion(img, rightEyeRegion, trainedNet);
            detectedEyes = [detectedEyes; rightEyes];
        end
    end
    
    % 使用对称性验证眼睛对
    if size(detectedEyes, 1) > 2
        detectedEyes = validateBySymmetry(detectedEyes, faceInfo);
    end
end

function [leftRegion, rightRegion] = getEyeRegionsWithConstraints(faceBox)
    % 使用几何约束定义眼睛区域，避免鼻孔
    
    faceWidth = faceBox(3);
    faceHeight = faceBox(4);
    
    % 眼睛位于人脸上半部分，避免下半部分的鼻孔区域
    eyeTop = faceBox(2) + faceHeight * 0.2;    % 从顶部20%开始
    eyeHeight = faceHeight * 0.25;             % 高度25%
    
    % 左眼区域（在人脸右侧）
    leftRegion = [...
        faceBox(1) + faceWidth * 0.1, ...      % 左侧10%
        eyeTop, ...
        faceWidth * 0.35, ...                  % 宽度35%
        eyeHeight];
    
    % 右眼区域（在人脸左侧）
    rightRegion = [...
        faceBox(1) + faceWidth * 0.55, ...     % 左侧55%
        eyeTop, ...
        faceWidth * 0.35, ...                  % 宽度35%
        eyeHeight];
end

function valid = isRegionValid(region, imgSize)
    % 检查区域是否有效
    valid = (region(3) > 20 && region(4) > 20 && ...
             region(1) > 0 && region(2) > 0 && ...
             region(1) + region(3) <= imgSize(2) && ...
             region(2) + region(4) <= imgSize(1));
end

function eyes = detectInRegion(img, region, trainedNet)
    % 在指定区域内检测眼睛
    
    eyes = [];
    regionImg = imcrop(img, region);
    
    windowSize = [32, 32];
    stepSize = 6;
    [rows, cols] = size(regionImg);
    
    for y = 1:stepSize:(rows - windowSize(1))
        for x = 1:stepSize:(cols - windowSize(2))
            window = regionImg(y:y+windowSize(1)-1, x:x+windowSize(2)-1);
            
            % 神经网络分类
            if isEyeByNN(window, trainedNet)
                globalX = x + region(1);
                globalY = y + region(2);
                eyes = [eyes; globalX, globalY, windowSize(2), windowSize(1)];
            end
        end
    end
    
    % 简单的非极大值抑制
    if ~isempty(eyes)
        scores = ones(size(eyes, 1), 1);
        eyes = selectStrongestBbox(eyes, scores, 'OverlapThreshold', 0.4);
    end
end

function isEye = isEyeByNN(window, trainedNet)
    % 神经网络判断是否为眼睛
    try
        windowProcessed = imresize(window, [32, 32]);
        windowProcessed = double(windowProcessed) / 255.0;
        windowProcessed = reshape(windowProcessed, [32, 32, 1, 1]);
        
        [label, score] = classify(trainedNet, windowProcessed);
        isEye = (label == 'Eye' && max(score) > 0.9);  % 提高阈值
    catch
        isEye = false;
    end
end

function finalEyes = validateBySymmetry(eyeCandidates, faceInfo)
    % 使用对称性验证眼睛对
    
    if size(eyeCandidates, 1) < 2
        finalEyes = eyeCandidates;
        return;
    end
    
    % 为每个人脸选择最佳的眼睛对
    finalEyes = [];
    
    for i = 1:faceInfo.faceCount
        faceBox = faceInfo.faceBoxes(i, :);
        faceCenterX = faceBox(1) + faceBox(3)/2;
        
        % 找出在当前人脸内的眼睛候选
        eyesInFace = [];
        for j = 1:size(eyeCandidates, 1)
            eyeCenterX = eyeCandidates(j,1) + eyeCandidates(j,3)/2;
            eyeCenterY = eyeCandidates(j,2) + eyeCandidates(j,4)/2;
            
            if eyeCenterX >= faceBox(1) && eyeCenterX <= faceBox(1)+faceBox(3) && ...
               eyeCenterY >= faceBox(2) && eyeCenterY <= faceBox(2)+faceBox(4)
                eyesInFace = [eyesInFace; eyeCandidates(j, :)];
            end
        end
        
        if size(eyesInFace, 1) >= 2
            % 选择最对称的一对眼睛
            bestPair = selectMostSymmetricPair(eyesInFace, faceCenterX);
            finalEyes = [finalEyes; bestPair];
        elseif size(eyesInFace, 1) == 1
            % 如果只有一个眼睛，也保留
            finalEyes = [finalEyes; eyesInFace(1, :)];
        end
    end
    
    % 如果还是太多，只取前两个
    if size(finalEyes, 1) > 2
        finalEyes = finalEyes(1:2, :);
    end
end

function bestPair = selectMostSymmetricPair(eyes, faceCenterX)
    % 选择最对称的眼睛对
    
    bestPair = [];
    bestSymmetryScore = inf;
    
    % 尝试所有可能的眼睛对组合
    for i = 1:size(eyes, 1)
        for j = i+1:size(eyes, 1)
            eye1 = eyes(i, :);
            eye2 = eyes(j, :);
            
            center1 = [eye1(1)+eye1(3)/2, eye1(2)+eye1(4)/2];
            center2 = [eye2(1)+eye2(3)/2, eye2(2)+eye2(4)/2];
            
            % 计算对称性得分
            symmetryScore = calculateSymmetryScore(center1, center2, faceCenterX);
            
            if symmetryScore < bestSymmetryScore
                bestSymmetryScore = symmetryScore;
                bestPair = [eye1; eye2];
            end
        end
    end
end

function score = calculateSymmetryScore(center1, center2, faceCenterX)
    % 计算对称性得分（得分越低越对称）
    
    % 水平对称性：两个眼睛应该关于人脸中心对称
    expectedX1 = faceCenterX - (center2(1) - faceCenterX);
    expectedX2 = faceCenterX + (faceCenterX - center1(1));
    
    horizontalSymmetry = abs(center1(1) - expectedX1) + abs(center2(1) - expectedX2);
    
    % 垂直对称性：两个眼睛应该在相似的高度
    verticalSymmetry = abs(center1(2) - center2(2));
    
    % 距离合理性：眼睛间距应该合理
    eyeDistance = abs(center1(1) - center2(1));
    reasonableDistance = (eyeDistance > 30 && eyeDistance < 150);
    
    if ~reasonableDistance
        score = inf;  % 距离不合理，排除此对
    else
        score = horizontalSymmetry + verticalSymmetry;
    end
end

function showSimpleResult(img, detectedEyes, faceInfo, filename)
    % 显示检测结果
    
    figure('Position', [100, 100, 1000, 500], ...
           'Name', sprintf('眼睛检测结果 - %s', filename), ...
           'NumberTitle', 'off');
    
    subplot(1,2,1);
    imshow(img);
    title('原始图片', 'FontSize', 12, 'FontWeight', 'bold');
    
    subplot(1,2,2);
    imshow(img);
    hold on;
    
    % 绘制人脸框
    if faceInfo.faceCount > 0
        for i = 1:faceInfo.faceCount
            rectangle('Position', faceInfo.faceBoxes(i,:), ...
                     'EdgeColor', 'yellow', 'LineWidth', 2, 'LineStyle', '--');
        end
    end
    
    % 绘制眼睛
    for i = 1:size(detectedEyes, 1)
        if i == 1
            color = 'red';
            label = '左眼';
        else
            color = 'blue';
            label = '右眼';
        end
        
        rectangle('Position', detectedEyes(i,:), 'EdgeColor', color, 'LineWidth', 3);
        centerX = detectedEyes(i,1) + detectedEyes(i,3)/2;
        centerY = detectedEyes(i,2) + detectedEyes(i,4)/2;
        plot(centerX, centerY, [color 'o'], 'MarkerSize', 8, 'LineWidth', 2);
        
        text(centerX, centerY-25, label, 'Color', color, 'FontSize', 12, ...
             'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'BackgroundColor', 'white');
    end
    
    title(sprintf('检测结果: %d个人脸, %d个眼睛', faceInfo.faceCount, size(detectedEyes, 1)), ...
          'FontSize', 12, 'FontWeight', 'bold');
    hold off;
    
    fprintf('检测完成\n');
end
