function a = steer_ura(theta_az, theta_el, nh, nv, d_over_lambda)
%STEER_URA  二维均匀矩形阵（URA）导向矢量。
%
%   a = STEER_URA(theta_az, theta_el, nh, nv, d_over_lambda)
%   返回 nh*nv x K 矩阵。水平阵元沿 x 轴，垂直阵元沿 z 轴，
%   阵元相位按
%
%       phi(m,n) = 2*pi*(d/lambda)*( m*cos(theta_az) + n*sin(theta_el) )
%
%   线性化平面波假设下忽略 cos(theta_el) 对水平分量的压缩。

if nargin < 5 || isempty(d_over_lambda)
    d_over_lambda = 0.5;
end

theta_az = theta_az(:).';
theta_el = theta_el(:).';
if numel(theta_el) == 1 && numel(theta_az) > 1
    theta_el = repmat(theta_el, size(theta_az));
end

m = (0:nh-1).';                           % nh x 1
n = (0:nv-1).';                           % nv x 1

a_h = exp(1j * 2*pi*d_over_lambda * m * cos(theta_az));   % nh x K
a_v = exp(1j * 2*pi*d_over_lambda * n * sin(theta_el));   % nv x K

a = kron(a_v, a_h);                      % (nv*nh) x K，索引 m + n*nh
end
