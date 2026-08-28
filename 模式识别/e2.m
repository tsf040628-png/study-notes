%% 多人脸眼睛检测系统
% 基于Viola-Jones算法的多人脸及眼睛定位

clear; clc; close all;

%% 主程序入口
main_multi_face_simple();

%% 主函数
function main_multi_face_simple()
    % 读取输入图像
    try
        [filename, pathname] = uigetfile({'*.jpg;*.png;*.bmp;*.tif', '图像文件'}, '选择输入图像');
        if isequal(filename, 0)
            disp('用户取消操作');
            return;
        end
        
        img_path = fullfile(pathname, filename);
        original_img = imread(img_path);
        
        % 创建结果显示窗口
        figure('Name', '多人脸眼睛检测系统', 'NumberTitle', 'off', 'Position', [100, 100, 1200, 600]);
        
        % 图像预处理
        processed_img = preprocess_image_simple(original_img);
        
        % 人脸检测
        faces_detected = detect_multiple_faces_simple(processed_img);
        
        if ~isempty(faces_detected)
            % 眼睛检测
            all_eyes = detect_eyes_for_multiple_faces_simple(faces_detected);
            
            % 结果显示
            display_multi_face_results_simple(original_img, faces_detected, all_eyes);
        else
            disp('未检测到人脸');
        end
        
    catch ME
        disp('程序执行错误:');
        disp(ME.message);
        return;
    end
end

%% 图像预处理
function processed_img = preprocess_image_simple(img)
    % 输入：原始图像
    % 输出：预处理后的灰度图像
    % 处理流程：灰度转换 → 直方图均衡化 → 中值滤波 → 对比度增强
    
    if size(img, 3) == 3
        gray_img = rgb2gray(img);
    else
        gray_img = img;
    end
    
    enhanced_img = histeq(gray_img);
    filtered_img = medfilt2(enhanced_img, [3, 3]);
    processed_img = imadjust(filtered_img);
end

%% 多人脸检测
function faces = detect_multiple_faces_simple(img)
    % 使用Viola-Jones算法检测图像中所有人脸
    % 输出：包含人脸图像和位置信息的结构体数组
    
    faceDetector = vision.CascadeObjectDetector();
    faceDetector.MergeThreshold = 8;
    faceDetector.MinSize = [30, 30];
    
    bbox_faces = step(faceDetector, img);
    
    if ~isempty(bbox_faces)
        % 按人脸面积降序排列
        areas = bbox_faces(:, 3) .* bbox_faces(:, 4);
        [~, sort_idx] = sort(areas, 'descend');
        bbox_faces = bbox_faces(sort_idx, :);
        
        % 构建人脸信息结构体
        faces = struct('img', {}, 'bbox', {}, 'id', {});
        for i = 1:size(bbox_faces, 1)
            face_bbox = bbox_faces(i, :);
            face_img = imcrop(img, face_bbox);
            
            faces(i).img = face_img;
            faces(i).bbox = face_bbox;
            faces(i).id = i;
        end
        
        fprintf('检测到 %d 个人脸\n', length(faces));
        
    else
        faces = [];
    end
end

%% 多人脸眼睛检测
function all_eyes = detect_eyes_for_multiple_faces_simple(faces)
    % 对每个检测到的人脸分别进行左右眼检测
    % 输出：包含各人脸眼睛位置信息的结构体数组
    
    all_eyes = struct('face_id', {}, 'left_eye', {}, 'right_eye', {});
    
    for i = 1:length(faces)
        face = faces(i);
        face_img = face.img;
        face_bbox = face.bbox;
        
        % 单个人脸眼睛检测
        [left_eye, right_eye] = detect_eyes_for_single_face_simple(face_img, face_bbox);
        
        % 存储检测结果
        all_eyes(i).face_id = i;
        all_eyes(i).left_eye = left_eye;
        all_eyes(i).right_eye = right_eye;
        
        fprintf('人脸%d: 左眼%s, 右眼%s\n', i, ...
                iif(~isempty(left_eye), '检测成功', '检测失败'), ...
                iif(~isempty(right_eye), '检测成功', '检测失败'));
    end
end

%% 单个人脸眼睛检测
function [left_eye, right_eye] = detect_eyes_for_single_face_simple(face_img, face_bbox)
    % 使用专用分类器分别检测左右眼
    % 输出：左右眼在原图中的位置坐标
    
    left_eye = [];
    right_eye = [];
    
    % 初始化眼睛检测器
    leftEyeDetector = vision.CascadeObjectDetector('LeftEye');
    leftEyeDetector.MergeThreshold = 4;
    rightEyeDetector = vision.CascadeObjectDetector('RightEye');
    rightEyeDetector.MergeThreshold = 4;
    
    % 执行检测
    bbox_left = step(leftEyeDetector, face_img);
    bbox_right = step(rightEyeDetector, face_img);
    
    % 左眼处理：选择最左侧检测结果
    if ~isempty(bbox_left)
        [~, left_idx] = min(bbox_left(:, 1));
        left_eye_bbox = bbox_left(left_idx, :);
        left_eye = [face_bbox(1) + left_eye_bbox(1), ...
                   face_bbox(2) + left_eye_bbox(2), ...
                   left_eye_bbox(3), left_eye_bbox(4)];
    end
    
    % 右眼处理：选择最右侧检测结果
    if ~isempty(bbox_right)
        [~, right_idx] = max(bbox_right(:, 1));
        right_eye_bbox = bbox_right(right_idx, :);
        right_eye = [face_bbox(1) + right_eye_bbox(1), ...
                    face_bbox(2) + right_eye_bbox(2), ...
                    right_eye_bbox(3), right_eye_bbox(4)];
    end
end

%% 结果显示
function display_multi_face_results_simple(original_img, faces, all_eyes)
    % 显示原始图像和检测结果对比
    % 人脸框：不同颜色区分，包含ID标识
    % 眼睛框：蓝色-左眼，红色-右眼
    
    subplot(1, 2, 1);
    imshow(original_img);
    title('原始图像', 'FontSize', 12, 'FontWeight', 'bold');
    
    subplot(1, 2, 2);
    imshow(original_img);
    hold on;
    
    % 颜色配置
    face_colors = ['r', 'g', 'b', 'c', 'm', 'y'];
    
    % 绘制检测结果
    for i = 1:length(faces)
        face_color = face_colors(mod(i-1, length(face_colors)) + 1);
        face_bbox = faces(i).bbox;
        
        % 绘制人脸框和ID
        rectangle('Position', face_bbox, 'EdgeColor', face_color, ...
                 'LineWidth', 2, 'LineStyle', '-');
        text(face_bbox(1), face_bbox(2)-15, sprintf('人脸%d', i), ...
             'Color', face_color, 'FontSize', 12, 'FontWeight', 'bold');
        
        % 绘制眼睛检测框
        if i <= length(all_eyes)
            % 左眼框（蓝色）
            if ~isempty(all_eyes(i).left_eye)
                left_eye_bbox = all_eyes(i).left_eye;
                rectangle('Position', left_eye_bbox, 'EdgeColor', 'b', 'LineWidth', 2);
                center_x = left_eye_bbox(1) + left_eye_bbox(3)/2;
                center_y = left_eye_bbox(2) - 10;
                text(center_x, center_y, '左眼', 'Color', 'b', ...
                     'FontSize', 10, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
            end
            
            % 右眼框（红色）
            if ~isempty(all_eyes(i).right_eye)
                right_eye_bbox = all_eyes(i).right_eye;
                rectangle('Position', right_eye_bbox, 'EdgeColor', 'r', 'LineWidth', 2);
                center_x = right_eye_bbox(1) + right_eye_bbox(3)/2;
                center_y = right_eye_bbox(2) - 10;
                text(center_x, center_y, '右眼', 'Color', 'r', ...
                     'FontSize', 10, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
            end
        end
    end
    
    title(sprintf('检测结果: %d个人脸', length(faces)), 'FontSize', 12, 'FontWeight', 'bold');
    hold off;
    
    % 输出检测统计
    fprintf('\n=== 检测统计 ===\n');
    fprintf('总人脸数: %d\n', length(faces));
    
    for i = 1:length(all_eyes)
        fprintf('人脸%d: 左眼%s, 右眼%s\n', i, ...
                iif(~isempty(all_eyes(i).left_eye), '✓', '✗'), ...
                iif(~isempty(all_eyes(i).right_eye), '✓', '✗'));
    end
end

%% 辅助函数
function result = iif(condition, true_value, false_value)
    % 条件判断函数
    % 输入：条件表达式，真值，假值
    % 输出：根据条件返回真值或假值
    
    if condition
        result = true_value;
    else
        result = false_value;
    end
end