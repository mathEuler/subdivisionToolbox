function  smoothnessVisulizing(controlPolygon)
x = controlPolygon(:, 1);
y = controlPolygon(:, 2);
n = length(x);

% 判断是否为封闭曲线（起点和终点是否接近）
isClosed = norm([x(1)-x(end), y(1)-y(end)]) < 1e-6;

% 如果是封闭曲线，在首尾添加点以便计算边界曲率
if isClosed
    x = [x(end-1); x; x(2)];
    y = [y(end-1); y; y(2)];
end

% 计算一阶导数（中心差分）
dx = gradient(x);
dy = gradient(y);

% 计算二阶导数
ddx = gradient(dx);
ddy = gradient(dy);

% 计算曲率 κ = |x'y'' - y'x''| / (x'^2 + y'^2)^(3/2)
curvature = abs(dx .* ddy - dy .* ddx) ./ (dx.^2 + dy.^2).^(1.5);

% 如果是封闭曲线，去掉添加的辅助点
if isClosed
    x = x(2:end-1);
    y = y(2:end-1);
    curvature = curvature(2:end-1);
    dx = dx(2:end-1);
    dy = dy(2:end-1);
end

% 计算累积弧长
ds = sqrt(diff(x).^2 + diff(y).^2);
s = [0; cumsum(ds)];

%% 可视化
figure('Position', [100, 100, 1200, 800]);

% 子图1：原始曲线
subplot(2, 2, 1);
plot(x, y, 'b-o', 'LineWidth', 1.5, 'MarkerSize', 4);
axis equal;
grid on;
title('原始离散曲线');
xlabel('x'); ylabel('y');

% 子图2：曲率着色的曲线
subplot(2, 2, 2);
scatter(x, y, 50, curvature, 'filled');
colorbar;
colormap(jet);
axis equal;
grid on;
title('曲率分布（颜色表示曲率大小）');
xlabel('x'); ylabel('y');

% 子图3：曲率随弧长变化
subplot(2, 2, 3);
plot(s, curvature, 'r-', 'LineWidth', 2);
grid on;
title('曲率沿曲线的变化');
xlabel('弧长'); ylabel('曲率');

% 子图4：曲率的统计信息
subplot(2, 2, 4);
histogram(curvature, 20);
grid on;
title('曲率分布直方图');
xlabel('曲率'); ylabel('频数');

% 显示统计信息
fprintf('曲率统计信息:\n');
fprintf('平均曲率: %.4f\n', mean(curvature));
fprintf('最大曲率: %.4f\n', max(curvature));
fprintf('最小曲率: %.4f\n', min(curvature));
fprintf('曲率标准差: %.4f\n', std(curvature));

%% 可选：绘制曲率圆（在曲率最大的几个点）
figure;
plot(x, y, 'b-', 'LineWidth', 2);
hold on;
axis equal;
grid on;

% 找出曲率最大的5个点
[~, idx] = maxk(curvature, 5);

for i = 1:length(idx)
    k = idx(i);
    if curvature(k) > 1e-6  % 避免曲率为0的情况
        radius = 1 / curvature(k);
        % 计算法向量
        tangent = [dx(k), dy(k)];
        tangent = tangent / norm(tangent);
        normal = [-tangent(2), tangent(1)];
        
        % 曲率圆心
        center = [x(k), y(k)] + radius * normal;
        
        % 绘制曲率圆
        theta = linspace(0, 2*pi, 100);
        circle_x = center(1) + radius * cos(theta);
        circle_y = center(2) + radius * sin(theta);
        plot(circle_x, circle_y, '--', 'LineWidth', 1);
        plot(x(k), y(k), 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
    end
end
title('曲率最大的几个点的曲率圆');
xlabel('x'); ylabel('y');
legend('原曲线', '曲率圆', '高曲率点');
end
