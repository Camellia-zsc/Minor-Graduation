function baseline_tables(cfg,r)
names = ["MRT+MRT","ZF+MRT","RZF+MRT","ZF+NSP","RZF+NSP"];
write_stats(0,1:3,["LoS","Rician","iid"],names,"rate",r.exp0.samples);
x = cat(3,vertcat(r.exp1.raw_sum_rate)',vertcat(r.exp1.raw_min_sinr)', ...
    vertcat(r.exp1.raw_snr_total)');
write_stats(1,1,"baseline",names,["rate","minSINR","illumination"], ...
    reshape(x,cfg.n_trials,1,5,3));
write_stats(2,r.exp2.ratios,"rho",names,["rate","illumination"],r.exp2.samples);
write_stats(3,r.exp3.N_list,"N",names([3 5]),["illumination","rate"], ...
    reshape(r.exp3.samplesN,cfg.n_trials,[],2,2));
write_stats(3,r.exp3.U_list,"U",names([3 5]),"illumination",r.exp3.samplesU,'_users');
write_stats(4,r.exp4.seps,"separation_deg",names([3 5]),["illumination","rate"], ...
    reshape(r.exp4.samples,cfg.n_trials,[],2,2));
q=r.exp5;
writetable(array2table([q.angles' q.total' q.mrt' q.nsp'],'VariableNames', ...
    {'angle_deg','total_mrt','total_zf','total_rzf','total_nsp','local_mrt','local_nsp'}), ...
    fullfile(cfg.outdir,'exp05.csv'));
write_stats(6,r.exp6.P_list,"watts",names,["rate","minSINR","illumination"],r.exp6.samples);
    function write_stats(id,grid,axisLabel,scheme,metric,samples,suffix)
        if nargin<7, suffix=''; end
        [i,j,h]=ndgrid(1:numel(grid),1:numel(scheme),1:numel(metric));
        if isscalar(axisLabel), axisLabel=repmat(axisLabel,size(grid)); end
        [mu,lo,hi]=trial_ci(reshape(samples,cfg.n_trials,[]));
        column=@(a) reshape(a,[],1);
        T=table(column(axisLabel(i)),column(grid(i)),column(scheme(j)),column(metric(h)), ...
            mu',lo',hi','VariableNames',{'axis','value','scheme','metric','mean','lo95','hi95'});
        writetable(T,fullfile(cfg.outdir,sprintf('exp%02d%s.csv',id,suffix)));
    end
end
