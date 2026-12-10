function a = steer_ula(theta, N, d_over_lambda)
%STEER_ULA  一维均匀线阵（ULA）导向矢量。
%
%   a = STEER_ULA(theta, N, d_over_lambda) 返回 N x K 的导向矢量矩阵，
%   其中 theta 为 K 个方位角（弧度），从阵列轴向（x 轴）起算。
%
%   采用端射（endfire）约定，与 Demirhan & Alkhateeb (arXiv:2301.11328)
%   的参考实现保持一致：
%
%                       a_n = exp(1j*2*pi*(d/lambda)*n*cos(theta))
%
%   注意：每个导向矢量模长为 1（N 个单位模元素），不是 sqrt(N)。

if nargin < 3 || isempty(d_over_lambda)
    d_over_lambda = 0.5;
end

theta = theta(:).';                       % 1 x K
n = (0:N-1).';                            % N x 1
a = exp(1j * 2*pi*d_over_lambda * n * cos(theta));   % N x K
end
