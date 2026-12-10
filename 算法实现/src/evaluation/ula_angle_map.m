function theta_map = ula_angle_map(theta)
%ULA_ANGLE_MAP  把任意方位角映射到 ULA 端射约定下的等效角。
%
%   theta_map = ULA_ANGLE_MAP(theta) 输入 theta（弧度，可为向量），
%   返回等效角，取值范围 [0, pi]。
%
%   说明
%   本项目采用端射约定的 ULA 导向矢量
%
%                       a_n = exp(1j*2*pi*(d/lambda)*n*cos(theta))
%
%   波束图只依赖 cos(theta)，因此 theta 与 -theta 等价，
%   而 [0, pi] 已经覆盖 cos 的全部取值范围。
%   画波束图时必须使用 [0, 180] 度的角度网格，
%   否则会漏掉负角度方向的能量，把峰值位置判断错。

theta_map = acos(cos(theta));
end
