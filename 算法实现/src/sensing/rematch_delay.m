function out = rematch_delay(c,y,symbols,F,prior,est)
% Profile out the unknown complex reflectivity at the MUSIC angle. The
% receiver only has the compressed matrix y, prior and known transmit frame.
[b,a]=echo_template(c,symbols,F,prior,est.angle);
power=abs(b).^2; energy=sum(power);
out=est;
out.rangeScale=1;
if energy<=eps
    out.coherence=0;
    return
end
z=y*conj(a)/c.N;
weighted=z.*conj(b);
[out.range,omega]=delay_peak(c,weighted);
k=(0:c.K-1)';
omega=max(0,min(2*pi*c.cp/c.K,omega));
out.coherence=c.N*abs(sum(weighted.*exp(1i*omega*k)))^2/max(c.echo_noise*energy,eps);
% With a fitted complex amplitude only the weighted, centered bandwidth
% identifies delay. Do not give a spectrally narrow echo undue range weight.
prob=power/energy;
spread=sum(prob.*(k-sum(prob.*k)).^2);
out.rangeScale=sqrt(((c.K^2-1)/12)/max(spread,eps));
out.snr=max(1e-9,(out.coherence-1)/(c.K*c.N));
end
