function [est,spec] = estimate_echo(c,y)
% Single-source MUSIC. All inputs here are observable or fixed receiver settings.
assert(c.N>=2 && isequal(size(y),[c.K c.N]),'Expected K by N receiver matrix.');
R=(y.'*conj(y))/c.K;
[V,d]=eig((R+R')/2,'vector');
[peak,i]=max(real(d)); u=V(:,i);
persistent dictionary N spacing angles
if isempty(dictionary) || N~=c.N || spacing~=c.d_over_lambda || ~isequal(angles,c.angle_grid)
    N=c.N; spacing=c.d_over_lambda; angles=c.angle_grid;
    dictionary=steer_ula(deg2rad(angles),N,spacing);
end
% For one source, the noise projector equals I-u*u'.
den=max(0,N-abs(u'*dictionary).^2);
[~,ia]=min(den);
theta=deg2rad(angles(ia));
n=(0:N-1)';
if ia>1 && ia<numel(angles)
    q=2*pi*spacing*cos(theta);
    q=refine_peak(conj(u),n,q,2*pi*spacing*max(diff(deg2rad(angles))));
    theta=acos(max(-1,min(1,q/(2*pi*spacing))));
end
a=steer_ula(theta,N,spacing);
z=y*conj(a)/N;
[est.range,omega,p]=delay_peak(c,z);
est.angle=theta;
est.snr=max((peak-c.echo_noise)/max(c.echo_noise*N,eps),1e-9);
% Coherent peak normalized by the noise variance of a fixed delay-angle cell.
% Unlike the largest covariance eigenvalue this also tests delay consistency.
est.coherence=abs(sum(z.*exp(1i*(0:c.K-1)'*omega)))^2*N/max(c.K*c.echo_noise,eps);
if nargout>1
    pad=4*c.K;
    last=numel(p);
    spec.angles=angles;
    spec.music=1./max(den,eps);
    spec.bartlett=max(real(sum(conj(dictionary).*(R*dictionary),1)),0);
    spec.range=(0:last-1)'*c.c0/(2*c.df*pad);
    spec.power=p;
    % Delay FFT at every scan angle, not an outer product of two marginal spectra.
    yr=ifft(y,pad,1);
    spec.map=abs(yr(1:last,:)*conj(dictionary)/N).^2;
end
end
