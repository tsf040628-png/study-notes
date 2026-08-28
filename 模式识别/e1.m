%% 人眼识别定位实验
% 实验一：基于机器视觉的模式识别系统
% 功能：输入一张图像，定位图像中的眼睛（左右眼分开识别）

clear; clc; close all;

%% 运行主程序
main();

%% 主函数
function main()
    % 读取图像
    try
        % 从文件选择对话框读取图像
        [filename, pathname] = uigetfile({'*.jpg;*.png;*.bmp;*.tif', '图像文件 (*.jpg,*.png,*.bmp,*.tif)'}, ...
                                          '选择待检测的图像');
        if isequal(filename, 0)
            disp('用户取消选择');
            return;
        end
        
        img_path = fullfile(pathname, filename);
        original_img = imread(img_path);
        
        % 显示原始图像
        figure('Name', '人眼识别定位结果（左右眼分开）', 'NumberTitle', 'off', 'Position', [100, 100, 1200, 600]);
        subplot(2, 2, 1);
        imshow(original_img);
        title('原始图像', 'FontSize', 12, 'FontWeight', 'bold');
        
        % 图像预处理
        processed_img = preprocess_image(original_img);
        
        % 人脸检测（缩小搜索范围）
        face_detected = detect_face(processed_img);
        
        if ~isempty(face_detected)
            % 在脸部区域进行眼睛检测（分开左右眼）
            [left_eye, right_eye] = detect_eyes_separately(face_detected);
            
            % 显示结果
            display_separate_results(original_img, processed_img, face_detected, left_eye, right_eye);
        else
            % 如果人脸检测失败，尝试在全图中检测眼睛
            disp('人脸检测失败，尝试在全图中检测眼睛...');
            [left_eye, right_eye] = detect_eyes_full_image_separate(processed_img);
            display_full_image_separate_results(original_img, processed_img, left_eye, right_eye);
        end
        
    catch ME
        disp('程序执行出错:');
        disp(ME.message);
        return;
    end
end

%% 图像预处理函数
function processed_img = preprocess_image(img)
    % 转换为灰度图像
    if size(img, 3) == 3
        gray_img = rgb2gray(img);
    else
        gray_img = img;
    end
    
    % 图像增强 - 直方图均衡化
    enhanced_img = histeq(gray_img);
    
    % 中值滤波去噪
    filtered_img = medfilt2(enhanced_img, [3, 3]);
    
    % 对比度增强
    processed_img = imadjust(filtered_img);
    
    % 显示预处理结果
    subplot(2, 2, 2);
    imshow(processed_img);
    title('预处理后的图像', 'FontSize', 12, 'FontWeight', 'bold');
end

%% 人脸检测函数
function face_roi = detect_face(img)
    % 使用Viola-Jones算法进行人脸检测
    faceDetector = vision.CascadeObjectDetector();
    faceDetector.MergeThreshold = 10;  % 降低阈值提高检测率
    
    bbox = step(faceDetector, img);
    
    if ~isempty(bbox)
        % 选择最大的人脸区域
        areas = bbox(:, 3) .* bbox(:, 4);
        [~, max_idx] = max(areas);
        main_face_bbox = bbox(max_idx, :);
        
        % 提取人脸ROI
        face_roi.img = imcrop(img, main_face_bbox);
        face_roi.bbox = main_face_bbox;
        
        % 显示人脸检测结果
        subplot(2, 2, 3);
        imshow(img);
        hold on;
        rectangle('Position', main_face_bbox, 'EdgeColor', 'g', 'LineWidth', 2);
        title('人脸检测结果', 'FontSize', 12, 'FontWeight', 'bold');
        hold off;
    else
        face_roi = [];
        disp('未检测到人脸');
    end
end

%% 在脸部区域分开检测左右眼
function [left_eye, right_eye] = detect_eyes_separately(face_roi)
    face_img = face_roi.img;
    face_bbox = face_roi.bbox;
    
    % 分别检测左眼和右眼
    leftEyeDetector = vision.CascadeObjectDetector('LeftEye');
    leftEyeDetector.MergeThreshold = 3;
    
    rightEyeDetector = vision.CascadeObjectDetector('RightEye');
    rightEyeDetector.MergeThreshold = 3;
    
    bbox_left = step(leftEyeDetector, face_img);
    bbox_right = step(rightEyeDetector, face_img);
    
    % 处理左眼检测结果
    if ~isempty(bbox_left)
        % 选择最可能是左眼的检测结果（通常在最左侧）
        [~, left_idx] = min(bbox_left(:, 1));  % 选择x坐标最小的
        left_eye_bbox = bbox_left(left_idx, :);
        left_eye = [face_bbox(1) + left_eye_bbox(1), ...
                   face_bbox(2) + left_eye_bbox(2), ...
                   left_eye_bbox(3), left_eye_bbox(4)];
    else
        left_eye = [];
        disp('左眼检测失败');
    end
    
    % 处理右眼检测结果
    if ~isempty(bbox_right)
        % 选择最可能是右眼的检测结果（通常在最右侧）
        [~, right_idx] = max(bbox_right(:, 1));  % 选择x坐标最大的
        right_eye_bbox = bbox_right(right_idx, :);
        right_eye = [face_bbox(1) + right_eye_bbox(1), ...
                    face_bbox(2) + right_eye_bbox(2), ...
                    right_eye_bbox(3), right_eye_bbox(4)];
    else
        right_eye = [];
        disp('右眼检测失败');
    end
    
   
end


%% 显示分开的检测结果（有人脸检测时）
function display_separate_results(original_img, processed_img, face_roi, left_eye, right_eye)
    % 显示眼睛检测结果（在原图片上框选）
    subplot(2, 2, 4);
    imshow(original_img);
    hold on;
    
    % 绘制人脸框（绿色虚线）
    rectangle('Position', face_roi.bbox, 'EdgeColor', 'g', 'LineWidth', 2, 'LineStyle', '--');
    
    % 绘制左眼框（蓝色）
    if ~isempty(left_eye)
        rectangle('Position', left_eye, 'EdgeColor', 'b', 'LineWidth', 3);
    end
    
    % 绘制右眼框（红色）
    if ~isempty(right_eye)
        rectangle('Position', right_eye, 'EdgeColor', 'r', 'LineWidth', 3);
    end
    
    title('眼睛检测', 'FontSize', 12, 'FontWeight', 'bold');
    hold off;
    
    % 在命令窗口输出结果
    fprintf('人眼检测完成！\n');
    fprintf('左眼检测: %s\n', iif(~isempty(left_eye), '成功', '失败'));
    fprintf('右眼检测: %s\n', iif(~isempty(right_eye), '成功', '失败'));
    fprintf('图像尺寸: %d x %d\n', size(original_img, 2), size(original_img, 1));
end

%% 显示分开的检测结果（无人脸检测时）
function display_full_image_separate_results(original_img, processed_img, left_eye, right_eye)
    % 显示眼睛检测结果（在原图片上框选）
    subplot(2, 2, 4);
    imshow(original_img);
    hold on;
    
    % 绘制左眼框（蓝色）
    if ~isempty(left_eye)
        rectangle('Position', left_eye, 'EdgeColor', 'b', 'LineWidth', 3);
    end
    
    % 绘制右眼框（红色）
    if ~isempty(right_eye)
        rectangle('Position', right_eye, 'EdgeColor', 'r', 'LineWidth', 3);
    end
    
    title('眼睛检测', 'FontSize', 12, 'FontWeight', 'bold');
    hold off;
    
    % 在命令窗口输出结果
    fprintf('人眼检测完成！\n');
    fprintf('左眼检测: %s\n', iif(~isempty(left_eye), '成功', '失败'));
    fprintf('右眼检测: %s\n', iif(~isempty(right_eye), '成功', '失败'));
    fprintf('图像尺寸: %d x %d\n', size(original_img, 2), size(original_img, 1));
end

%% 辅助函数：条件判断
function result = iif(condition, true_value, false_value)
    if condition
        result = true_value;
    else
        result = false_value;
    end
end