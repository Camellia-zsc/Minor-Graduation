function [xy,local] = fuse_position(c,ap,axes,est)
% First-order covariance propagation from polar to Cartesian observations.
I=zeros(2); h=zeros(2,1); local=zeros(2,c.M);
for m=1:c.M
    r=est(m).range; a=est(m).angle;
    [sr,sa]=echo_bound(c,est(m).snr,a);
    if isfield(est,'rangeScale'), sr=sr*est(m).rangeScale; end
    phi=axes(m)+a;
    R=[cos(phi) -sin(phi); sin(phi) cos(phi)];
    local(:,m)=ap(:,m)+r*R(:,1);
    variance=[sr^2 (max(1,r)*sa)^2];
    W=R*diag(1./max(1e-12,min(1e12,variance)))*R';
    I=I+W;
    h=h+W*local(:,m);
end
if c.M==1, xy=local; else, xy=I\h; end
end
