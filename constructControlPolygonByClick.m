function constructControlPolygonByClick()

% 选择图像文件
[filename, filepath] = uigetfile({'*.png;*.jpg;*.bmp', 'Image Files (*.png, *.jpg, *.bmp)'}, 'Select an Image');
if filename == 0
    disp('No file selected, exiting.');
    return; % 如果没有选择文件，退出
end

img_path = fullfile(filepath, filename); % 获取完整路径
img = imread(img_path); % 读取图像
imshow(img); % 显示图像
axis image; % 保持图像比例

% 清空文件中的原有内容（如果存在）
save_filename = convert_filename_to_pinyin(filename); % 获取文件保存的拼音化名称
save_path = fullfile(filepath, save_filename); % 获取保存路径
clear_existing_file(save_path); % 清空文件内容

% 设置鼠标点击事件回调函数
set(gcf, 'WindowButtonDownFcn', @(src, event) ButtonDownFcn(src, event, filename, filepath, save_path));
end

% 鼠标点击事件的回调函数
function ButtonDownFcn(src, event, filename, filepath, save_path)
% 获取当前坐标
pt = get(gca, 'CurrentPoint');
x = pt(1, 1);%x和y翻转一下
y = pt(1, 2);

% 绘制点击的点
hold on;
plot(x, y, '+r', 'LineWidth', 2);

% 将点保存到文件
contour_curve = [x, y]; % 保存当前点击的坐标
disp(['Point recorded at: (', num2str(x), ', ', num2str(y), ')']);

% 保存点击的坐标
save_file(save_path, contour_curve);
end

% 将文件名转换为拼音
function pinyin_filename = convert_filename_to_pinyin(filename)
% 如果文件名包含中文字符，转为拼音
[~, name, ext] = fileparts(filename); % 获取文件名和扩展名

% 使用 MATLAB 内置的函数将中文转为拼音
%name = matlab.lang.makeValidName(name); % 将文件名转化为有效的 MATLAB 名称

% 使用正则表达式去除非字母数字字符（假设是拼音）
pinyin_filename = regexprep(name, '[^\w]', '_'); % 将非字母数字字符替换为下划线
pinyin_filename = strcat(pinyin_filename, '.txt'); % 拼接上 '_points.txt'
end

% 清空文件内容
function clear_existing_file(file_path)
% 清空文件内容（如果文件存在）
if exist(file_path, 'file')
    fid = fopen(file_path, 'w'); % 'w' 模式会清空文件内容
    fclose(fid);
    disp(['Existing file cleared: ', file_path]);
else
    disp(['No existing file to clear: ', file_path]);
end
end

% 保存点击的点到文件
function save_file(file_path, point)
% 每次保存一个新的点
fid = fopen(file_path, 'a'); % 'a' 模式会追加到文件末尾
if fid == -1
    disp('Error opening file for writing.');
    return;
end

% 写入坐标
fprintf(fid, '%.3f %.3f\n', point(1), point(2));%x,y左右翻转一下
fclose(fid);
disp(['Data saved to: ', file_path]);
end
