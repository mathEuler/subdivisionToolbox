function [kappa, s] = plotCurveCurvature(controlPolygon, isClosed)
    % 计算并可视化离散平面曲线的曲率
    %
    % 输入:
    %   controlPolygon - N x 2 矩阵，每行代表曲线上一个点的 (x, y) 坐标。
    %   isClosed       - 布尔值，true 表示曲线是封闭的，false 表示不封闭。
    %
    % 输出:
    %   kappa          - (N or N+1) x 1 向量，包含每个点的曲率值。
    %   s              - (N or N+1) x 1 向量，包含每个点对应的弧长。

    % --- 1. 数据预处理 ---
    P = controlPolygon;
    if size(P, 2) ~= 2
        error('输入矩阵必须是 N x 2 的。');
    end
    N = size(P, 1);
    if N < 3
        error('曲线至少需要 3 个点才能计算曲率。');
    end

    % 如果是封闭曲线，将第一个点复制到末尾，以便处理边界
    if isClosed
        P = [P; P(1, :)];
        N = N + 1; % 更新点数
    end

    % --- 2. 计算一阶导数 (切向量) 和二阶导数 ---
    % 使用中心差分法，这能提供更精确的数值导数
    dP = zeros(N, 2); % 一阶导数
    d2P = zeros(N, 2); % 二阶导数

    % 对中间点使用中心差分
    for i = 2 : N - 1
        dP(i, :) = (P(i + 1, :) - P(i - 1, :)) / 2;
        d2P(i, :) = (P(i + 1, :) - 2 * P(i, :) + P(i - 1, :));
    end

    % 对端点使用前向/后向差分
    if ~isClosed
        % 起点
        dP(1, :) = P(2, :) - P(1, :);
        d2P(1, :) = P(3, :) - 2 * P(2, :) + P(1, :);
        % 终点
        dP(N, :) = P(N, :) - P(N - 1, :);
        d2P(N, :) = P(N, :) - 2 * P(N - 1, :) + P(N - 2, :);
    else
        % 如果是封闭曲线，我们已经将 P(1) 复制到 P(N)，所以 N-1 就是原来的最后一个点
        % 起点 (现在是 P(1)) 的导数可以用 P(2) 和 P(N-1) 计算 (向后差分)
        dP(1, :) = (P(2, :) - P(N-1, :)) / 2;
        d2P(1, :) = (P(2, :) - 2 * P(1, :) + P(N-1, :));
        
        % 终点 (现在是 P(N)) 的导数可以用 P(2) 和 P(N-1) 计算 (向前差分)
        dP(N, :) = (P(2, :) - P(N-1, :)) / 2;
        d2P(N, :) = (P(2, :) - 2 * P(N, :) + P(N-1, :));
    end

    % --- 3. 计算曲率 ---
    % 曲率公式: k = (x'*y'' - y'*x'') / (x'^2 + y'^2)^(3/2)
    numerator = dP(:, 1) .* d2P(:, 2) - dP(:, 2) .* d2P(:, 1);
    denominator = (dP(:, 1).^2 + dP(:, 2).^2).^(3/2);
    
    % 避免除以零 (如果点重合或导数为零)
    kappa = numerator ./ (denominator + eps);

    % --- 4. 计算弧长 ---
    s = zeros(N, 1);
    for i = 2 : N
        s(i) = s(i - 1) + norm(P(i, :) - P(i - 1, :));
    end

    % --- 5. 可视化 ---
    figure('Name', '曲线曲率可视化', 'Position', [100, 100, 900, 400]);

    % --- 子图 1: 带颜色映射的曲线 ---
    subplot(1, 2, 1);
    % 使用 scatter 函数绘制点，并根据曲率大小着色
    scatter(P(:, 1), P(:, 2), 30, kappa, 'filled', 'MarkerEdgeColor', 'k');
    hold on;
    % 连接各点
    plot(P(:, 1), P(:, 2), 'k-', 'LineWidth', 1);
    if isClosed
        title('曲线及其曲率分布 (封闭)');
    else
        title('曲线及其曲率分布 (开放)');
    end
    xlabel('X');
    ylabel('Y');
    colorbar; % 显示颜色条，表示曲率值
    axis equal; % 保证 X 和 Y 轴比例相同，形状不失真
    grid on;
    hold off;

    % --- 子图 2: 曲率随弧长变化 ---
    subplot(1, 2, 2);
    plot(s, kappa, 'b-', 'LineWidth', 1.5);
    hold on;
    plot(s, kappa, 'r.', 'MarkerSize', 8); % 标出每个点的曲率
    title('曲率 vs. 弧长');
    xlabel('弧长 (s)');
    ylabel('曲率 (κ)');
    grid on;
    hold off;

    % --- 6. 输出结果 ---
    % 如果是封闭曲线，我们多加了一个点，现在去掉它，只返回原始点的曲率
    if isClosed
        kappa = kappa(1:end-1);
        s = s(1:end-1);
    end

end