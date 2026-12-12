function [risk,loss,weights] = position_risk(c,ap,axes,p,beams)
% Nine Gaussian quadrature points represent the SAME uncertain target at all APs.
% Approximate the compressed signal by replacing the stream Gram matrix by L*I.
[u,v]=ndgrid([-sqrt(3) 0 sqrt(3)]);
w=[1 4 1]/6;
weights=reshape(w'*w,[],1);
points=p.xy+p.factor*[u(:) v(:)]';
n=numel(c.grid); scale=reshape(c.P_ap*(1-c.grid(:)),1,n,1);
xx=0; xy=0; yy=0;
for m=1:c.M
    delta=points-ap(:,m);
    r=max(1,vecnorm(delta));
    phi=atan2(delta(2,:),delta(1,:));
    theta=phi-axes(m);
    A=steer_ula(theta,c.N,c.d_over_lambda);
    a0=p.A(m,:).';
    C=beams(m).C; S=beams(m).S;
    % |a(x)' F F' a0|^2 / ||F' a0||^2 accounts for slow-time mismatch.
    B=pagemtimes(C,pagemtimes(permute(conj(C),[2 1 3]),a0));
    B=reshape(B,c.N,n);
    D=S.*(S'*a0).';
    num=A'*B+scale.*reshape(A'*D,[],1,n);
    den=real(a0'*B+scale.*reshape(a0'*D,1,1,n));
    matched=abs(num).^2./max(den,eps);
    snr=matched.*(c.L*(c.echo_radius./r').^4/c.echo_noise);
    [sr,sa]=echo_bound(c,1,theta');
    radial=1/sr^2; tangent=1./(sa.*r').^2;
    x=cos(phi'); y=sin(phi');
    xx=xx+snr.*(radial*x.^2+tangent.*y.^2);
    xy=xy+snr.*((radial-tangent).*x.*y);
    yy=yy+snr.*(radial*y.^2+tangent.*x.^2);
end
detJ=xx.*yy-xy.^2;
loss=(xx+yy)./detJ;
loss(detJ<=0 | ~isfinite(loss))=Inf;
risk=reshape(weights'*reshape(loss,9,[]),n,n);
end
