function [range,omega,p] = delay_peak(c,z)
% The first FFT bin represents zero delay. Restrict the search to the CP.
pad=4*c.K;
p=abs(ifft(z,pad)).^2;
p=p(1:min(pad,4*c.cp+1));
[~,ir]=max(p);
omega=refine_peak(z,(0:c.K-1)',2*pi*(ir-1)/pad,2*pi/pad);
range=max(0,min(c.cp*c.c0/(2*c.K*c.df),omega*c.c0/(4*pi*c.df)));
end
