function p = pool_prior(c,ap,axes,ranges,angles)
% Combine independent range and bearing priors before any data are sent.
% Only the noisy priors and the known station geometry are inputs.
assert(isequal(size(ap),[2 c.M]) && numel(axes)==c.M);
assert(c.prior_deg>=0 && c.prior_range_sd>=0);
r=ranges(:).'; a=angles(:).'; axes=axes(:).';
assert(numel(r)==c.M && numel(a)==c.M && all(isfinite([a r])) && all(r>0));
sr=max(1e-6,c.prior_range_sd);
sa=max(1e-8,deg2rad(c.prior_deg));
phi=axes+a;
u=[cos(phi);sin(phi)];
t=[-u(2,:);u(1,:)];
% Linear bearing constraints avoid averaging wrapped angles.
J=[u/sr t./(r*sa)]';
b=[(r+sum(u.*ap,1))/sr sum(t.*ap,1)./(r*sa)]';
x=J\b;
for i=1:8
    [J,e]=linearize(x);
    step=J\e;
    x=x+step;
    if norm(step)<1e-7, break; end
end
J=linearize(x);
[~,R]=qr(J,0);
p.xy=x;
p.factor=R\eye(2); % Covariance = factor*factor' (linearized local model).
p.range=vecnorm(x-ap);
p.angle=mod(atan2(x(2)-ap(2,:),x(1)-ap(1,:))-axes,2*pi);
p.A=steer_ula(p.angle,c.N,c.d_over_lambda).';

    function [D,residual]=linearize(x0)
        v=x0-ap;
        d=max(1e-6,vecnorm(v));
        radial=v./d;
        delta=phi-atan2(v(2,:),v(1,:));
        D=[radial/sr [-radial(2,:);radial(1,:)]./(d*sa)]';
        residual=[(r-d)/sr atan2(sin(delta),cos(delta))/sa]';
    end
end
