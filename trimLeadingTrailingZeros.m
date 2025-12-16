% 定义一个函数，用于去除向量首尾连续的零，保留内部零
function trimmedMask = trimLeadingTrailingZeros(maskVector, varargin)
    % 功能：去掉向量左侧（开头）和右侧（结尾）连续的零，保留中间的零
    % 输入：
    %   maskVector - 待处理的向量
    %   varargin   - 可选参数，支持设置阈值（如处理浮点数精度问题），格式：'threshold', 1e-6
    % 输出：
    %   trimmedMask - 处理后的向量（首尾无连续零，内部零保留）
    
    % 设置默认阈值（用于判断“非零”，处理浮点数接近零的情况）
    threshold = 1e-8;  % 1e-8
    if nargin > 1
        for i = 1:2:length(varargin)
            if strcmpi(varargin{i}, 'threshold')
                threshold = varargin{i+1};  % 自定义阈值（如1e-6）
            end
        end
    end
    
    % 找到所有“非零”元素的索引（绝对值大于阈值视为非零）
    nonZeroIndices = find(abs(maskVector) > threshold);
    
    if isempty(nonZeroIndices)
        % 若全为零（或小于阈值），返回空向量（或根据需求保留原向量）
        trimmedMask = [];
    else
        % 第一个非零元素的位置（去掉左侧连续零）
        firstNonZero = nonZeroIndices(1);
        % 最后一个非零元素的位置（去掉右侧连续零）
        lastNonZero = nonZeroIndices(end);
        % 截取中间部分（保留内部零）
        trimmedMask = maskVector(firstNonZero:lastNonZero);
    end
end