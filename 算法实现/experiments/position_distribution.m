function T=position_distribution(c,nodes,design)
% Empirical survival probabilities keep occasional peak-selection failures visible.
single=find(nodes.summary.series=="fixed_total" & nodes.summary.x==1);
four=find(nodes.summary.series=="fixed_total" & nodes.summary.x==4);
assert(isscalar(single) && isscalar(four));
e=sqrt([[nodes.raw(:,single).position_m]' [nodes.raw(:,four).position_m]' ...
    [design.raw(:,5).position_m]' [design.raw(:,6).position_m]']);
n=size(e,1);
T=array2table([(1:n)' e],'VariableNames', ...
    {'trial','single_m','four_m','fixed_m','joint_m'});
writetable(T,fullfile(c.outdir,'position_distribution.csv'));
fig=figure('Position',[30 30 1210 490]);
tiledlayout(1,2,'TileSpacing','compact');
labels=["单站，64 根天线","四站，每站 16 根","固定 RZF+NSP","联合搜索"];
titles=["固定 64 根天线、4 W 总功率","四站，通信门限 0 dB"];
for k=1:2
    nexttile; hold on;
    for j=2*k-1:2*k
        x=sort(e(:,j),'descend');
        stairs(max(x,eps),(1:n)'/n,'LineWidth',1.7,'DisplayName',labels(j));
    end
    set(gca,'XScale','log','YScale','log'); grid on;
    ylim([1/n 1]); title(titles(k));
    xlabel('二维位置误差阈值 (m)'); ylabel('误差达到或超过该值的样本比例');
    legend('Location','southwest');
end
export_panel(fig,c.figdir,'position_distribution'); close(fig);
end
