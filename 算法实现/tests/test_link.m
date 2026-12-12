function test_link(c)
rng(271828);
c.M=1; c.U=1; c.N=1; c.V=0; c.sigma_u2=0;
f=ofdm_frame(c);
b=struct('Fcomm',1,'Fsens',zeros(1,1,0));
for h={1,[1; zeros(max(0,c.cp-1),1);0.2i]}
    d=receive_link(c,f,1,b,h{1});
    assert(d.ber==0 && max(abs(d.tx-d.rx))<1e-10,'CP round trip failed');
end
[~,lo,hi]=ber_ci(0,1e7);
assert(lo==0 && abs(hi-2.995732e-7)<1e-12);
% The CP may equal the FIR memory, but one additional sample is invalid.
if c.cp>0
    rejected=false;
    try
        receive_link(c,f,1,b,ones(c.cp+2,1));
    catch err
        rejected=contains(err.message,'FIR exceeds CP');
    end
    assert(rejected);
end
c.sigma_u2=.5;
d=receive_link(c,f,1,b);
pb=erfc(1)/2;
assert(abs(d.ber-pb)<=5*sqrt(pb*(1-pb)/d.bits),'AWGN calibration failed.');
fprintf('OFDM: noiseless flat/frequency selective and zero-count bound passed.\n');
c.N=8; c.V=1; c.echo_noise=0;
angle=deg2rad(60); distance=10*c.c0/(2*c.K*c.df);
f=ofdm_frame(c);
prior=steer_ula(angle+.04,c.N,c.d_over_lambda);
F=[zeros(c.N,1) prior/sqrt(c.N)];
obs=echo_observation(c,f,F,prior,distance,angle);
est=estimate_echo(c,obs);
assert(abs(est.range-distance)<1e-7 && abs(est.angle-angle)<1e-8);
% Check the compressed observation against the explicit 3-D receive cube.
F(:,1)=complex_noise(c.N,1)/sqrt(c.N);
a=steer_ula(angle,c.N,c.d_over_lambda);
z=complex_noise(c.K*c.L,c.N); c.echo_noise=.1;
tau=2*distance/c.c0;
D=exp(-2i*pi*(c.fc+(0:c.K-1)'*c.df)*tau);
signal=(c.echo_radius/distance)^2*repmat(D,c.L,1).*(f.q*(a'*F).');
Y=signal*a.'+sqrt(c.echo_noise)*z;
ref=reshape(f.q*(prior'*F).',c.K,c.L);
ref=conj(ref)./sqrt(sum(abs(ref).^2,2));
expected=reshape(sum(reshape(Y,c.K,c.L,c.N).*ref,2),c.K,c.N);
actual=echo_observation(c,f,F,prior,distance,angle,z);
assert(norm(actual-expected,'fro')<1e-10*norm(expected,'fro'));
first=estimate_echo(c,actual);
rotated=estimate_echo(c,actual*exp(1i*.635));
assert(abs(first.range-rotated.range)<1e-7 && abs(first.angle-rotated.angle)<1e-7);
fprintf('Sensing: grid target and shared OFDM cube passed.\n');
end
