function [sdR,sdA] = echo_bound(c,snr,theta)
% Conditional standard-deviation bounds (m, rad), unknown complex reflectivity.
% snr is per antenna and tone AFTER normalized slow-time matching.
energy=2*c.K*c.N.*snr;
sdR=1./sqrt(energy.*((c.K^2-1)/12)*(4*pi*c.df/c.c0)^2);
sdA=1./sqrt(energy.*((c.N^2-1)/12).*(2*pi*c.d_over_lambda*sin(theta)).^2);
end
