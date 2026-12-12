function r = design_experiments(c)
schemes=baseline_schemes();
labels=[string({schemes.name}),"joint"];
limits=c.thresholds; widths=c.prior_sweep;
sizes=[11 21 41];
runtime=zeros(c.n_trials,numel(sizes));
% The illustration has a dedicated seed and is excluded from all performance estimates.
demo=network_scene(c,c.rng_seed+180000);
g=joint_grid(c,demo.H,demo.A,demo.predRange);
z=select_joint(g,c.threshold_db);
r.exp18=struct('surface',g,'choice',z);
plot_surface(c,g,z);
[rho,lambda]=ndgrid(g.grid,g.grid);
T=table(rho(:),lambda(:),g.minSINR(:),g.objective(:),g.minSINR(:)>=10^(c.threshold_db/10), ...
    'VariableNames',{'rho','lambda','minSINR','predicted','feasible'});
writetable(T,fullfile(c.outdir,'exp18.csv'));
for t=1:c.n_trials
    s=network_scene(c,c.rng_seed+190000+t);
    g=joint_grid(c,s.H,s.A,s.predRange);
    for j=1:5
        b=run_scheme(c,s.H,s.A,schemes(j));
        base(t,j)=score_frame(c,s,b); %#ok<AGROW>
    end
    base(t,6)=score_choice(c,s,g,'joint'); %#ok<AGROW>
    abl(t,:)=[base(t,5) score_choice(c,s,g,'rho') ...
        score_choice(c,s,g,'lambda') base(t,6)]; %#ok<AGROW>
    % One independent validation set, paired over threshold and prior uncertainty.
    s=network_scene(c,c.rng_seed+210000+t);
    for k=1:numel(widths)
        s=set_target(c,s,s.xy,widths(k));
        g=joint_grid(c,s.H,s.A,s.predRange);
        for j=1:numel(limits)
            p=c; p.threshold_db=limits(j);
            sweep(t,(k-1)*numel(limits)+j)=score_choice(p,s,g,'joint'); %#ok<AGROW>
        end
    end
    for i=1:numel(sizes)
        p=c; p.grid=linspace(0,1,sizes(i));
        start=tic;
        bench=joint_grid(p,s.H,s.A,s.predRange);
        select_joint(bench,p.threshold_db);
        runtime(t,i)=toc(start)*1000;
    end
    if mod(t,50)==0, fprintf('Design: %d / %d\n',t,c.n_trials); end
end
r.exp19=frame_summary(c,19,base,1:6,labels);
r.exp20=frame_summary(c,20,abl,1:4,["fixed","rho","lambda","joint"]);
r.exp21=frame_summary(c,21,sweep,repmat(limits,1,numel(widths)),repelem("sd"+string(widths),numel(limits)));
[ms,lo,hi]=trial_ci(runtime);
timing=table(sizes',sizes'.^2,ms',median(runtime,1)',lo',hi','VariableNames', ...
    {'side','candidates','mean_ms','median_ms','lo95','hi95'});
writetable(timing,fullfile(c.outdir,'exp21_runtime.csv'));
r.exp21.timing=timing; r.exp21.raw_ms=runtime;
compare_design(c,r.exp19.summary,labels,'exp19_design');
compare_design(c,r.exp20.summary,["固定参数","仅调功率","仅调投影","联合搜索"],'exp20_ablation');
fig=figure('Position',[20 20 1460 480]); tiledlayout(1,3,'TileSpacing','compact');
T=r.exp21.summary;
for key=["met","position_m"]
    nexttile; plot(limits,reshape(T.(key),numel(limits),[]),'-o','LineWidth',1.6);
    grid on; xlabel('最低用户 SINR 门限 (dB)'); xticks(limits);
    legend(compose('先验误差 %.1f°',widths),'Location','best');
    if key=="met", title('门限可行率'); ylabel('比例'); ylim([0 1.05]);
    else, title('融合定位精度'); ylabel('定位 RMSE (m)'); end
end
nexttile; errorbar(sizes.^2,ms,ms-lo,hi-ms,'-o','LineWidth',1.6); grid on;
title('单帧候选计算与选解耗时'); xlabel('候选点数量'); ylabel('平均时间 (ms)'); xticks(sizes.^2);
export_panel(fig,c.figdir,'exp21_sensitivity'); close(fig);
benchmark_schemes(c);
end

function row=score_choice(c,s,g,mode)
opts=select_joint(g,c.threshold_db,mode);
b=run_scheme(c,s.H,s.A,opts);
assert(abs(b.comm.min_sinr-opts.minSINR)<1e-8*max(1,opts.minSINR));
row=score_frame(c,s,b);
assert(opts.feasible==row.met,'Inconsistent feasibility decision.');
end

function plot_surface(c,g,z)
fig=figure('Position',[20 20 1240 510]); tiledlayout(1,2,'TileSpacing','compact');
for key=["minSINR","objective"]
    nexttile;
    imagesc(g.grid,g.grid,10*log10(max(g.(key),1e-3))); axis xy; hold on;
    cb=colorbar; cb.Label.String='dB'; colormap(parula(256));
    if z.feasible
        contour(g.grid,g.grid,g.minSINR,[1 1]*10^(c.threshold_db/10),'w--','LineWidth',1.5);
    end
    plot(z.lambda,z.p_comm_ratio,'wp','MarkerSize',16,'MarkerFaceColor',[.85 .25 .07]);
    xlabel('投影强度 \lambda'); ylabel('通信功率占比 \rho');
    if key=="minSINR", title('最差用户 SINR（显示下限 -30 dB）');
    else, title(sprintf('预测回波信噪比，选取 (%.2f, %.2f)',z.p_comm_ratio,z.lambda)); end
end
export_panel(fig,c.figdir,'exp18_grid'); close(fig);
end

function compare_design(c,T,labels,file)
fig=figure('Position',[20 20 1340 740]); tiledlayout(2,3,'TileSpacing','compact');
fields=["ber","rate","met","range_m","angle_deg","position_m"];
names=["BER","和速率 (bit/s/Hz)","通信门限满足率","站均测距 RMSE (m)","站均测角 RMSE (°)","融合定位 RMSE (m)"];
for i=1:6
    nexttile; key=fields(i);
    v=T.(key); b=bar(v,.67,'FaceColor','flat'); hold on;
    b.CData=repmat([.18 .45 .68],height(T),1); b.CData(end,:)=[.85 .36 .13];
    errorbar(1:height(T),v,v-T.(key+"_lo95"),T.(key+"_hi95")-v,'k.','LineWidth',1.2);
    xticks(1:height(T)); xticklabels(labels); xtickangle(22); grid on; title(names(i));
end
export_panel(fig,c.figdir,file); close(fig);
end
