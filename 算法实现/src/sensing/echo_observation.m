function y = echo_observation(c,f,F,prior,range,theta,noise,phase)
% Compress the known, transmitted OFDM frame along slow time for a static point.
% Y_raw(k,l,n)=beta*D(k)*X(k,l)*a(n)+noise. Project BEFORE storing the cube.
if nargin<8, phase=0; end
assert(range>0 && 2*range/c.c0 <= c.cp/(c.K*c.df),'Round trip exceeds CP.');
assert(size(F,1)==c.N && size(F,2)==size(f.q,2),'Beam/frame mismatch.');
[response,a,ref]=echo_template(c,f.q,F,prior,theta);
tau = 2*range/c.c0;
delay = exp(-2i*pi*(c.fc+(0:c.K-1)'*c.df)*tau);
amplitude = (c.echo_radius/range)^2*exp(1i*phase);
echo = amplitude*delay.*response;
if nargin<7 || isempty(noise)
    % Conditional on reference, the norm-one projection preserves white Gaussian noise.
    noise = complex_noise(c.K,c.N);
elseif size(noise,1)==c.K*c.L && c.L>1
    noise = reshape(sum(reshape(noise,c.K,c.L,c.N).*ref,2),c.K,c.N);
end
y = echo*a.' + sqrt(c.echo_noise)*noise;
end
