function T=benchmark_schemes(c)
% Include production of the final beam and its diagnostics for every scheme.
opts=baseline_schemes();
ms=zeros(c.n_trials,6);
for t=0:c.n_trials
    s=network_scene(c,c.rng_seed+190000+t);
    for j=circshift(1:6,mod(t,6))
        begin=tic;
        if j==6
            grid=joint_grid(c,s.H,s.A,s.predRange);
            choice=select_joint(grid,c.threshold_db);
        else
            choice=opts(j);
        end
        b=run_scheme(c,s.H,s.A,choice);
        elapsed=1000*toc(begin);
        assert(b.ap_power_ok);
        if t>0, ms(t,j)=elapsed; end
    end
end
[mu,lo,hi]=trial_ci(ms);
scheme=[string({opts.name}) "joint"]';
T=table(scheme,mu',median(ms,1)',lo',hi','VariableNames', ...
    {'scheme','mean_ms','median_ms','lo95','hi95'});
writetable(T,fullfile(c.outdir,'comparison_timing.csv'));
save(fullfile(c.outdir,'comparison_timing.mat'),'T','ms');
end
