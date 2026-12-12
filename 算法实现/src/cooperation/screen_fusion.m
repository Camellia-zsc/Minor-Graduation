function [xy,info] = screen_fusion(c,ap,axes,est,r,a,priorXY)
% Reject weak or prior-inconsistent measurements before Cartesian weighting.
% The coherence threshold is a search-size heuristic, not a calibrated Pfa.
assert(numel(est)==c.M && numel(r)==c.M && numel(a)==c.M);
distance=[est.range]; angle=[est.angle];
[sr,sa]=echo_bound(c,[est.snr],angle);
if isfield(est,'rangeScale'), sr=sr.*[est.rangeScale]; end
dr=(distance-r(:).')./max(1e-9,hypot(sr,c.prior_range_sd));
da=(angle-a(:).')./max(1e-9,hypot(sa,deg2rad(c.prior_deg)));
info.innovation=hypot(dr,da);
info.cutoff=log((4*c.cp+1)*numel(c.angle_grid)/1e-3);
use=info.innovation<=5 & [est.coherence]>=info.cutoff;
info.keep=use;
info.prior_only=~any(use);
if info.prior_only
    xy=priorXY;
else
    c.M=nnz(use);
    xy=fuse_position(c,ap(:,use),axes(use),est(use));
end
end
