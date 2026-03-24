

%% 1. 核心参数设置
% **极其重要：请根据你板子上 DAC 的真实硬件时钟频率修改这里的值！**
fs = 50e6;              % DAC 采样率，这里假设为 50MHz
N = 32768;              % 离散数据点数

f_start = 4e6;          % 线性扫频的起始频率 4MHz
f_stop = 6e6;           % 线性扫频的截止频率 6MHz

%% 2. 生成时间与频率对应的离散序列
% 根据采样率计算出这 32768 个点对应的真实物理时间
t = (0:N-1) / fs;       
T = (N-1) / fs;         % 这个脉冲发射的物理总时长

% 使用 MATLAB 内置的 chirp 函数生成线性调频波的实数数组
% 参数：时间向量, 起始频率, 截止时间, 截止频率, 模式(linear 线性)
y_float = chirp(t, f_start, T, f_stop, 'linear');

%% 3. 数据量化 (适配 FPGA 的 16 位位宽)
% DAC 和 FPGA 通常不能直接处理浮点小数 (如 0.82)
% 我们需要把它放大并截取成定点整数，这里映射到 16 位有符号整数的满量程 (-32767 到 +32767)
y_int16 = round(y_float * 32767); 

%% 4. 画图验证 (时域与频域)
figure('Name', 'LFM Signal Analysis', 'Color', 'w');

% 绘制时域波形的前 1000 个点，方便观察低频到高频的变化
subplot(2, 1, 1);
plot(t(1:1000) * 1e6, y_int16(1:1000));
title('时域波形 (前1000个采样点) - 观察频率随时间变密');
xlabel('时间 (us)');
ylabel('幅值 (16-bit)');
grid on;

% 绘制频谱图 (STFT 语谱图)，这是观察 LFM 最直观的方式
subplot(2, 1, 2);
spectrogram(y_float, 1024, 512, 1024, fs, 'yaxis');
title('信号频域能量分布 (语谱图) - 验证扫频范围 4MHz 到 6MHz');


%% 5. 导出为 C 语言头文件 (.h)
filename = 'lfm_signal_4M_6M.h';
fileID = fopen(filename, 'w');

fprintf(fileID, '// 自动生成的 LFM 波形数据\n');
fprintf(fileID, '// 采样率 fs = %.2f MHz\n', fs / 1e6);
fprintf(fileID, '// 起始频率 f_start = %.2f MHz\n', f_start / 1e6);
fprintf(fileID, '// 截止频率 f_stop = %.2f MHz\n', f_stop / 1e6);
fprintf(fileID, '// 数组长度 N = %d\n\n', N);

fprintf(fileID, '#include <stdint.h>\n\n');
fprintf(fileID, 'const int16_t lfm_signal[%d] = {\n', N);

% 每行打印 10 个数据点，方便阅读
for i = 1:N
    fprintf(fileID, '%d', y_int16(i));
    if i < N
        fprintf(fileID, ', ');
    end
    if mod(i, 10) == 0
        fprintf(fileID, '\n    ');
    end
end

fprintf(fileID, '\n};\n');
fclose(fileID);

disp(['==== 生成成功！文件已保存为: ', filename, ' ====']);
disp(['当前脉冲物理发射时长 T = ', num2str(T * 1e6), ' us']);