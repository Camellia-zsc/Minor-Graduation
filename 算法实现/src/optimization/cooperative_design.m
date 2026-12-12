function [b,p,g] = cooperative_design(c,H,ap,axes,ranges,angles)
% Public entry point. No transmitted bits, realized noise or ground truth.
p=pool_prior(c,ap,axes,ranges,angles);
[g,beams]=joint_grid(c,H,p.A,p.range);
g.risk=position_risk(c,ap,axes,p,beams);
opts=select_protected(c,g,g.risk);
b=run_scheme(c,H,p.A,opts);
assert(b.ap_power_ok && abs(opts.minSINR-b.comm.min_sinr)<1e-8*max(1,opts.minSINR));
end
