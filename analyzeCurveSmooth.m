function analyzeCurveSmooth(controlPolygon)
    % 分析和可视化离散曲线的光滑度
    % 输入: controlPolygon - N×2矩阵，每行是平面上的一个点
    
    % 获取点的数量
    N = size(controlPolygon, 1);
    
    if N < 3
        error('至少需要3个点才能计算曲率');
    end
    
    % 提取x和y坐标
    x = controlPolygon(:, 1);
    y = controlPolygon(:, 2);
    
    % 判断是否为闭合曲线
    isClosed = norm([x(1) - x(end), y(1) - y(end)]) < 1e-6;
    
    % 计算曲率（使用三点圆方法）
    curvature = zeros(N, 1);
    
    for i = 1:N
        if isClosed
            % 闭合曲线的索引处理
            i_prev = mod(i-2, N) + 1;
            i_curr = i;
            i_next = mod(i, N) + 1;
        else
            % 开放曲线的索引处理
            i_prev = max(1, i-1);
            i_curr = i;
            i_next = min(N, i+1);
            
            % 端点特殊处理
            if i == 1
                i_prev = 1; i_curr = 2; i_next = 3;
            elseif i == N
                i_prev = N-2; i_curr = N-1; i_next = N;
            end
        end
        
        % 三点坐标
        p1 = [x(i_prev), y(i_prev)];
        p2 = [x(i_curr), y(i_curr)];
        p3 = [x(i_next), y(i_next)];
        
        % 计算三点形成的圆的曲率
        % 使用Menger曲率公式
        a = norm(p2 - p1);
        b = norm(p3 - p2);
        c = norm(p3 - p1);
        
        if a > 0 && b > 0 && c > 0
            % 计算三角形面积（海伦公式）
            s = (a + b + c) / 2;
            area = sqrt(max(0, s*(s-a)*(s-b)*(s-c)));
            
            % Menger曲率
            curvature(i) = 4 * area / (a * b * c);
        else
            curvature(i) = 0;
        end
    end
    
    % 创建图形窗口
    figure('Position', [100, 100, 1200, 800]);
    
    % 子图1: 原始曲线
    subplot(2, 3, 1);
    plot(x, y, 'b.-', 'LineWidth', 1.5, 'MarkerSize', 8);
    hold on;
    plot(x(1), y(1), 'go', 'MarkerSize', 10, 'LineWidth', 2); % 起点
    plot(x(end), y(end), 'ro', 'MarkerSize', 10, 'LineWidth', 2); % 终点
    grid on;
    axis equal;
    title('原始曲线');
    xlabel('X');
    ylabel('Y');
    legend('曲线', '起点', '终点', 'Location', 'best');
    
    % 子图2: 曲率分布
    subplot(2, 3, 2);
    plot(1:N, curvature, 'r.-', 'LineWidth', 1.5);
    grid on;
    title('曲率分布');
    xlabel('点索引');
    ylabel('曲率 κ');
    
    % 子图3: 曲率彩色映射
    subplot(2, 3, 3);
    scatter(x, y, 100, curvature, 'filled');
    colorbar;
    colormap('jet');
    axis equal;
    grid on;
    title('曲率彩色映射');
    xlabel('X');
    ylabel('Y');
    
    % 计算转角
    dx = diff(x);
    dy = diff(y);
    angles = atan2(dy, dx);
    
    % 子图4: 转角分析
    subplot(2, 3, 4);
    if length(angles) > 1
        angle_changes = diff(angles);
        % 处理角度跳变
        angle_changes(angle_changes > pi) = angle_changes(angle_changes > pi) - 2*pi;
        angle_changes(angle_changes < -pi) = angle_changes(angle_changes < -pi) + 2*pi;
        
        plot(1:length(angle_changes), rad2deg(angle_changes), 'g.-', 'LineWidth', 1.5);
    else
        plot(0, 0, 'g.');
    end
    grid on;
    title('相邻线段转角');
    xlabel('线段索引');
    ylabel('转角 (度)');
    
    % 子图5: 线段长度分布
    subplot(2, 3, 5);
    segment_lengths = sqrt(dx.^2 + dy.^2);
    plot(1:length(segment_lengths), segment_lengths, 'm.-', 'LineWidth', 1.5);
    grid on;
    title('线段长度分布');
    xlabel('线段索引');
    ylabel('长度');
    
    % 子图6: 光滑度统计
    subplot(2, 3, 6);
    stats_text = {
        sprintf('点数: %d', N),
        sprintf('平均曲率: %.4f', mean(curvature)),
        sprintf('最大曲率: %.4f', max(curvature)),
        sprintf('曲率标准差: %.4f', std(curvature)),
        sprintf('平均线段长度: %.4f', mean(segment_lengths)),
        sprintf('曲线类型: %s', iif(isClosed, '闭合', '开放'))
    };
    text(0.1, 0.9, stats_text, 'Units', 'normalized', 'VerticalAlignment', 'top', 'FontSize', 10);
    axis off;
    title('光滑度统计');
    
    % 打印详细信息
    fprintf('\n=== 曲线光滑度分析 ===\n');
    fprintf('点数: %d\n', N);
    fprintf('曲线类型: %s\n', iif(isClosed, '闭合', '开放'));
    fprintf('平均曲率: %.6f\n', mean(curvature));
    [max_curv, max_idx] = max(curvature);
    fprintf('最大曲率: %.6f (在第 %d 个点)\n', max_curv, max_idx);
    [min_curv, min_idx] = min(curvature);
    fprintf('最小曲率: %.6f (在第 %d 个点)\n', min_curv, min_idx);
    fprintf('曲率标准差: %.6f\n', std(curvature));
end

% 辅助函数
function result = iif(condition, trueValue, falseValue)
    if condition
        result = trueValue;
    else
        result = falseValue;
    end
end
