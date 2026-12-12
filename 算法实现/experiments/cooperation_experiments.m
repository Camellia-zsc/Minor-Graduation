function r = cooperation_experiments(c,r)
counts=c.node_counts; n=numel(counts);
az=0:30:330; sd=c.phase_sd;
if nargin==1
opts=struct('comm','rzf','sens','null');
for t=1:c.n_trials
    j=0;
    for budget=1:2
        for M=counts
            p=c; p.M=M;
            if budget==1
                p.N=c.total_antennas/M; p.P_ap=c.total_watts/M;
                assert(mod(p.N,1)==0,'Need integer antennas per node.');
            end
            s=network_scene(p,c.rng_seed+140000+t);
            b=run_scheme(p,s.H,s.A,opts);
            j=j+1;
            [nodes(t,j),detail]=score_frame(p,s,b); %#ok<AGROW>
            if budget==1 && M==4
                examples(t)=struct('truth',s.xy,'local',detail.local,'fused',detail.position); %#ok<AGROW>
                for h=1:numel(sd)
                    phase(t,h)=score_frame(p,s,b,sd(h),detail); %#ok<AGROW>
                end
            end
        end
    end
    for k=1:2
        p=c; p.M=4^(k-1); p.N=c.total_antennas/p.M; p.P_ap=c.total_watts/p.M;
        s=network_scene(p,c.rng_seed+160000+t);
        for h=1:numel(az)
            s=set_target(p,s,35*[cosd(az(h));sind(az(h))],p.prior_deg);
            b=run_scheme(p,s.H,s.A,opts);
            bearing(t,(k-1)*numel(az)+h)=score_frame(p,s,b); %#ok<AGROW>
        end
    end
    if mod(t,50)==0, fprintf('Cooperation: %d / %d\n',t,c.n_trials); end
end
labels=repelem(["fixed_total","fixed_site"],n);
r.exp14=frame_summary(c,14,nodes,[counts counts],labels);
r.exp15=frame_summary(c,15,nodes,[counts counts],labels);
r.exp15.examples=examples;
r.exp16=frame_summary(c,16,bearing,[az az],repelem(["M1","M4"],numel(az)));
r.exp17=frame_summary(c,17,phase,sd,repmat("M4",size(sd)));
end
plot_triple(c,r.exp14.summary,counts,["ber","rate","gain"], ...
    ["BER","和速率 (bit/s/Hz)","单位发射功率照射增益"],'exp14_nodes');
plot_triple(c,r.exp15.summary,counts,["range_m","angle_deg","position_m"], ...
    ["站均测距 RMSE (m)","站均测角 RMSE (°)","融合定位 RMSE (m)"],'exp15_fusion');
fig=figure('Position',[20 20 1200 640]); tiledlayout(2,1,'TileSpacing','compact');
for key=["ber","position_m"]
    nexttile;
    matrix=reshape(r.exp16.summary.(key),[],2)';
    imagesc(az,1:2,matrix); xticks(az); yticks(1:2); yticklabels({'单站','四站'}); colorbar;
    xlabel('相对服务区中心的目标方位 (°)');
    if key=="ber", title('通信 BER'); else, title('定位 RMSE (m)'); end
    for k=1:2
        for h=1:numel(az)
            color='w'; if matrix(k,h)>mean(clim), color='k'; end
            text(az(h),k,sprintf('%.3g',matrix(k,h)),'HorizontalAlignment','center','Color',color);
        end
    end
end
export_panel(fig,c.figdir,'exp16_bearing'); close(fig);
plot_triple(c,r.exp17.summary,sd,["ber","rate","position_m"], ...
    ["BER","和速率 (bit/s/Hz)","本地回波融合定位 RMSE (m)"],'exp17_phase');
end

function plot_triple(c,T,x,fields,labels,file)
fig=figure('Position',[20 20 1460 460]); tiledlayout(1,3,'TileSpacing','compact');
for j=1:3
    nexttile; hold on; key=fields(j);
    for i=1:height(T)/numel(x)
        idx=(i-1)*numel(x)+(1:numel(x));
        y=T.(key)(idx);
        errorbar(x,y,y-T.(key+"_lo95")(idx),T.(key+"_hi95")(idx)-y,'-o','LineWidth',1.5);
    end
    if i==2
        xlabel('协作节点数');
        legend('固定全网资源','固定每站资源','Location','southoutside','Orientation','horizontal');
        if key=="position_m", set(gca,'YScale','log'); end
    else
        xlabel('每站独立残余相位标准差 (°)');
    end
    title(labels(j)); ylabel(labels(j)); grid on; xticks(x);
end
export_panel(fig,c.figdir,file); close(fig);
end
