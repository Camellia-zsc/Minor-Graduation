function plot_research(c,d,T,F,timing)
% Keep the failure replays separate from held-out statistics.
blue=[.08 .36 .60]; orange=[.78 .29 .09]; green=[.03 .49 .39];
colors=[blue;orange;.46 .34 .67;.42 .43 .45;green];
R=d.replay; x=1:3;
fig=figure('Position',[20 20 1090 443]); tiledlayout(1,2,'TileSpacing','compact');
nexttile;
semilogy(x,reshape(R.local_m,c.M,[])','-o','LineWidth',1.3); hold on;
bad=R.keep==0;
semilogy(ceil(find(bad)/c.M),R.local_m(bad),'kx','MarkerSize',12,'LineWidth',2);
legend('站 1','站 2','站 3','站 4','拒绝','Location','southoutside','NumColumns',5);
title('各站独立定位误差'); ylabel('距离误差 (m)');
nexttile;
idx=1:c.M:height(R);
semilogy(x,R.wls_m(idx),'o-','Color',orange,'LineWidth',1.8); hold on;
semilogy(x,R.screened_m(idx),'s-','Color',green,'LineWidth',1.8);
legend('原加权融合','筛选后融合','Location','southoutside','NumColumns',2);
title('同一帧回波下的融合误差'); ylabel('距离误差 (m)');
for ax=findall(fig,'Type','axes')'
    xticks(ax,x); xticklabels(ax,{'396 帧 / 2°','450 帧 / 5°','450 帧 / 10°'});
    xlim(ax,[.8 3.2]); grid(ax,'on'); ylim(ax,[.001 1000]);
end
export_panel(fig,c.figdir,'exp22_replay'); close(fig);

fig=figure('Position',[20 20 1110 470]); tiledlayout(1,2,'TileSpacing','compact');
ids=[5 6 7 8 9 10];
names=["固定 NSP" "原联合" "误码保护" "共享固定" "共享能量" "共享定位"];
for key=["ber" "rate"]
    nexttile; y=T.(key)(ids);
    if key=="ber", unit=100; titleText='实际解调 BER (%)';
    else, unit=1; titleText='和速率 (bit/s/Hz)'; end
    h=bar(unit*y,.65,'FaceColor','flat'); h.CData=[colors(1:4,:);.2 .59 .59;green];
    hold on; errorbar(1:numel(y),unit*y,unit*(y-T.(key+"_lo95")(ids)), ...
        unit*(T.(key+"_hi95")(ids)-y),'k.','LineWidth',1.25);
    if key=="ber"
        pred=plot(1:numel(y),100*T.predict(ids),'kd','MarkerFaceColor','w','LineWidth',1.3);
        legend(pred,'条件 BER 预测','Location','northeast');
    end
    title(titleText); xticks(1:numel(y)); xticklabels(names); xtickangle(24); grid on;
end
export_panel(fig,c.figdir,'exp23_guard'); close(fig);

fig=figure('Position',[20 20 1080 480]); tiledlayout(1,2,'TileSpacing','compact');
lines=[5 6 8 9 10]; labels=names([1 2 4 5 6]); markers=["o-" "s-" "d--" "^--" "p-"];
for key=["raw_rmse" "screened_rmse"]
    nexttile; hold on;
    for i=1:numel(lines)
        id=lines(i):numel(d.names):height(F);
        plot(d.widths,100*F.(key)(id),markers(i),'Color',colors(i,:), ...
            'LineWidth',1.7,'MarkerSize',7,'MarkerFaceColor','w');
    end
    set(gca,'YScale','log'); xticks(d.widths); xlim([1 11]); grid on;
    xlabel('各站角度先验误差标准差 (°)'); ylabel('定位 RMSE (cm)');
    if key=="raw_rmse", title('直接加权融合'); else, title('统一筛选后融合'); end
end
lg=legend(labels,'Orientation','horizontal'); lg.Layout.Tile='south';
export_panel(fig,c.figdir,'exp24_screening'); close(fig);

fig=figure('Position',[20 20 1050 460]); tiledlayout(1,2,'TileSpacing','compact');
nexttile;
val=reshape(100*F.screened_p95,numel(d.names),[]);
groups=bar(d.widths,val([5 6 8 9 10],:)'); grid on;
for j=1:numel(groups), groups(j).FaceColor=colors(j,:); end
xticks(d.widths); xlabel('各站角度先验误差标准差 (°)'); ylabel('定位误差 P95 (cm)');
title('统一筛选后的尾部误差');
legend(labels,'Location','southoutside','NumColumns',3);
nexttile; h=bar(timing.median_ms,.56,'FaceColor','flat'); h.CData=[blue;orange;green]; hold on;
xticks(1:3); xticklabels(names([1 2 6])); ylabel('单次耗时 (ms)'); grid on;
yline(1e3*c.L*(c.K+c.cp)/(c.K*c.df),'k--','OFDM 帧长','LabelHorizontalAlignment','center');
title('生成一组波束的耗时中位数');
export_panel(fig,c.figdir,'exp25_cost'); close(fig);
end
