function plotCurvatureComb(controlPolygon, isClosed)
    % 绘制离散平面曲线的曲率梳 (Curvature Comb) - 智能优化版
    %
    % 输入:
    %   controlPolygon - N x 2 矩阵，每行代表曲线上一个点的 (x, y) 坐标。
    %   isClosed       - 布尔值，true 表示曲线是封闭的，false 表示不封闭。

    % --- 1. 数据预处理 ---
    P = controlPolygon;
    if size(P, 2) ~= 2
        error('输入矩阵必须是 N x 2 的。');
    end
    N = size(P, 1);
    if N < 3
        error('曲线至少需要 3 个点才能计算曲率。');
    end

    % --- 2. 计算切向量、法向量和曲率 ---
    % 为了处理边界，我们先复制端点
    if isClosed
        P_ext = [P(end-1, :); P; P(2, :)];
    else
        P_ext = [P(1, :); P; P(end, :)];
    end
    
    % 计算切向量 (使用中心差分)
    tangent = zeros(N, 2);
    for i = 1:N
        tangent(i, :) = (P_ext(i+2, :) - P_ext(i, :)) / 2;
    end
    
    % 计算单位法向量 (将切向量逆时针旋转90度并归一化)
    normal = zeros(N, 2);
    for i = 1:N
        len_t = norm(tangent(i, :));
        if len_t > eps
            normal(i, :) = [-tangent(i, 2), tangent(i, 1)] / len_t;
        else
            normal(i, :) = [0, 0];
        end
    end
    
    % 计算二阶导数以用于曲率计算
    d2P = zeros(N, 2);
    for i = 1:N
        d2P(i, :) = P_ext(i+2, :) - 2 * P_ext(i+1, :) + P_ext(i, :);
    end

    % 计算曲率
    numerator = tangent(:, 1) .* d2P(:, 2) - tangent(:, 2) .* d2P(:, 1);
    denominator = (tangent(:, 1).^2 + tangent(:, 2).^2).^(3/2);
    kappa = numerator ./ (denominator + eps);

    % --- 3. 智能参数设置 (解决您提出的两个问题) ---
    
    % 【解决问题一：智能采样】
    % 根据总点数 N 自动计算步长，目标是绘制约 200 根曲率梳
    target_combs = 200; 
    step = max(1, round(N / target_combs));
    
    % 【解决问题二：自适应长度】
    % 根据曲线的尺寸和曲率最大值自动计算 lambda
    % 1. 计算曲线包围盒的对角线长度，作为曲线尺寸的度量
    min_coords = min(P);
    max_coords = max(P);
    diag_length = norm(max_coords - min_coords);
    
    % 2. 找到最大的曲率绝对值
    max_kappa_abs = max(abs(kappa));
    
    % 3. 如果曲率不为零，计算 lambda，使最长的曲率梳达到对角线长度的 1/10
    if max_kappa_abs > eps
        desired_max_comb_length = diag_length / 10;
        lambda = desired_max_comb_length / max_kappa_abs;
    else
        % 如果曲率几乎为零（直线），设置一个默认的较小 lambda
        lambda = 0.1; 
    end
    
    % --- 4. 可视化 ---
    figure('Name', '曲线及其曲率梳 (智能优化版)', 'Color', 'w');
    hold on;

    % --- 绘制原始曲线和带颜色的点 ---
    plot(P(:, 1), P(:, 2), 'k-', 'LineWidth', 1.5);
    %satter(P(:, 1), P(:, 2), 20, kappa, 'filled', 'MarkerEdgeColor', 'k');
    
    % --- 绘制曲率梳 ---
    plot_indices = 1:step:N;
    P_plot = P(plot_indices, :);
    kappa_plot = kappa(plot_indices);
    normal_plot = normal(plot_indices, :);
    
    U = normal_plot(:, 1) .* kappa_plot * lambda;
    V = normal_plot(:, 2) .* kappa_plot * lambda;
    
    quiver(P_plot(:, 1), P_plot(:, 2), U, V, ...
           'Color', 'r', ...
           'LineWidth', 1.5, ...
           'MaxHeadSize', 0.5, ...
           'AutoScale', 'off');

    % --- 图表设置 ---
    title(sprintf('曲线及其曲率梳 (步长 = %d)', step));
    xlabel('X');
    ylabel('Y');
    caxis([min(kappa), max(kappa)]);
    colorbar;
    axis equal;
    grid on;
    hold off;
    
    % 显示一些信息
    fprintf('曲线总点数: %d\n', N);
    fprintf('自动计算的步长: %d\n', step);
    fprintf('将绘制的曲率梳数量: %d\n', length(plot_indices));
    fprintf('自动计算的缩放因子 lambda: %.4f\n', lambda);
end