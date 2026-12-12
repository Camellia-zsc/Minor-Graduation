function validation_report(d,out,figdir)
% Compare beam designs with exactly the same receive algorithm. The other
% comparison holds the waveform and raw noise fixed and changes only the RX.
c=d.cfg; n=c.n_trials; m=numel(d.names); k=numel(d.widths);
assert(isequal(size(d.error2),[n m k 3]) && all(isfinite(d.error2),'all'));
assert(all(d.rejected>=0 & d.rejected<=c.M,'all') && isequal(d.fallback,d.rejected==c.M));
assert(all([d.raw.max_power]<=c.P_ap+1e-9));
assert(numel(unique(d.seeds))==n && min(d.seeds)>c.rng_seed+231000);
assert(isequal([d.raw(:,1,:).errors],[d.raw(:,3,:).errors]));
assert(all([d.raw(:,5,:).met]>=[d.raw(:,1,:).met]));
raw=reshape(d.raw,n,[]);
v=@(key) reshape([raw.(key)],size(raw));
T=table(repelem(d.widths(:),m),repmat(d.names(:),k,1),'VariableNames',{'sd_deg','method'});
T.bits=sum(v('bits'))'; T.errors=sum(v('errors'))';
assert(all(T.bits<=c.max_bits & (T.errors>=c.min_errors | T.bits>=c.max_bits)));
for key=["ber" "rate" "gain" "met" "rho" "lambda" "range_m" "new_range_m2" "angle_deg"]
    y=v(key);
    if key=="met", [mu,lo,hi]=ber_ci(sum(y),n);
    else, [mu,lo,hi]=trial_ci(y,ismember(key,["range_m" "new_range_m2" "angle_deg"])); end
    if key=="new_range_m2", label="rematched_range_m"; else, label=key; end
    T.(label)=mu'; T.(label+"_lo95")=max(0,lo'); T.(label+"_hi95")=hi';
end
assert(all(abs(T.ber-T.errors./T.bits)<1e-12));
tags=["screen" "delay" "full"];
E=reshape(d.error2,n,[],3);
for j=1:3
    tag=tags(j);
    [mu,lo,hi]=trial_ci(E(:,:,j),true);
    T.(tag+"_rmse_m")=mu'; T.(tag+"_lo95_m")=lo'; T.(tag+"_hi95_m")=hi';
    dist=sqrt(E(:,:,j));
    ordered=sort(dist,1);
    T.(tag+"_median_m")=median(dist)';
    T.(tag+"_p95_m")=ordered(ceil(n*.95),:)';
    T.(tag+"_max_m")=ordered(end,:)';
    T.(tag+"_ge10cm")=sum(dist>=.1)';
    [~,lo,hi]=ber_ci(sum(dist>=.1),n);
    T.(tag+"_tail_lo95")=lo'; T.(tag+"_tail_hi95")=hi';
    T.(tag+"_rejected")=sum(reshape(d.rejected(:,:,:,j),n,[]))';
    T.(tag+"_fallback")=sum(reshape(d.fallback(:,:,:,j),n,[]))';
end
writetable(T,fullfile(out,'exp26.csv'));
% Resample entire frames once and reuse indices for all nonlinear differences.
B=2000; rs=RandStream('mt19937ar','Seed',4362);
ix=randi(rs,n,B,n);
weight=accumarray([repmat((1:B)',n,1),ix(:)],1,[B n])/n;
H=T(:,1:2);
for stage=1:3
    previous=[1 2 1]; current=[2 3 3];
    a=current(stage); b=previous(stage);
    label=tags(a)+"_vs_"+tags(b);
    y=E(:,:,a); z=E(:,:,b);
    H=intervals(H,label,sqrt(mean(y))-sqrt(mean(z)),sqrt(weight*y)-sqrt(weight*z));
end
writetable(H,fullfile(out,'receiver_pairs.csv'));
% Last design vs every comparator within the same uncertainty level.
a=repelem(m:m:m*k,m-1); b=setdiff(1:m*k,m:m:m*k);
P=T(b,1:2); P.Properties.VariableNames{2}='reference';
P.method=T.method(a);
for key=["ber" "rate" "met" "rmse_m" "p95_m" "tail"]
    if key=="p95_m"
        mu=T.full_p95_m';
        q=zeros(B,size(E,2));
        for j=1:size(E,2)
            vj=sqrt(E(:,j,3));
            s=sort(vj(ix),2);
            q(:,j)=s(:,ceil(n*.95));
        end
    elseif key=="rmse_m"
        mu=T.full_rmse_m'; q=sqrt(weight*E(:,:,3));
    else
        if key=="tail", y=double(sqrt(E(:,:,3))>=.1); else, y=v(key); end
        mu=mean(y); q=weight*y;
    end
    P=intervals(P,key,mu(a)-mu(b),q(:,a)-q(:,b));
end
P.win_fraction=mean(E(:,a,3)<E(:,b,3))';
writetable(P,fullfile(out,'exp27.csv'));
plot_validation(d,T,P,figdir);
for id=26:27
    for ext=["png" "pdf"]
        file=dir(fullfile(figdir,"exp"+id+"_*."+ext));
        assert(isscalar(file) && file.bytes>2000);
    end
end
fprintf('Checked %d independent validation frames and %d paired designs.\n',n,height(P));
end

function T=intervals(T,label,values,samples)
ordered=sort(samples,1);
T.(label+"_diff")=values';
T.(label+"_lo95")=ordered(50,:)';
T.(label+"_hi95")=ordered(1950,:)';
end

function plot_validation(d,T,P,folder)
colors=[.08 .36 .60;.78 .29 .09;.46 .34 .67;.42 .43 .45;.03 .49 .39];
labels=["固定 NSP" "原联合" "共享固定" "共享能量" "共享定位"];
palette=colors([2 1 5],:);
fig=figure('Position',[20 20 1080 465]); tiledlayout(1,2,'TileSpacing','compact');
for j=[1 5]
    nexttile; hold on;
    y=T{j:5:end,{'screen_rmse_m','delay_rmse_m','full_rmse_m'}};
    for i=1:3
        plot(d.widths,100*y(:,i),'-o','Color',palette(i,:), ...
            'MarkerSize',6,'LineWidth',1.8,'MarkerFaceColor','w');
    end
    grid on; set(gca,'YScale','log'); xticks(d.widths); xlim([1 11]);
    xlabel('各站角度先验误差标准差 (°)'); ylabel('定位 RMSE (cm)'); title(labels(j));
end
lg=legend('只筛选','筛选与距离重匹配','再修正融合权重','Orientation','horizontal');
lg.Layout.Tile='south';
export_panel(fig,folder,'exp26_receiver'); close(fig);

fig=figure('Position',[20 20 1100 490]); tiledlayout(1,2,'TileSpacing','compact');
nexttile;
groups=bar(d.widths,reshape(100*T.full_p95_m,5,[])');
for j=1:5, groups(j).FaceColor=colors(j,:); end
grid on; xticks(d.widths); ylabel('定位误差 P95 (cm)');
xlabel('各站角度先验误差标准差 (°)'); title('相同接收机下的尾部误差');
legend(labels,'Location','southoutside','NumColumns',3);
nexttile; hold on; yline(0,'k--','HandleVisibility','off');
for j=[1 2 4]
    z=P(j:4:end,:);
    errorbar(d.widths+(j-2)*.14,100*z.p95_m_diff,100*(z.p95_m_diff-z.p95_m_lo95), ...
        100*(z.p95_m_hi95-z.p95_m_diff),'o','Color',colors(j,:),'LineWidth',1.5);
end
xticks(d.widths); xlim([1 11]); grid on;
ylabel('共享定位减对照方案 (cm)'); xlabel('各站角度先验误差标准差 (°)');
title('P95 配对差及 95% 区间'); legend(labels([1 2 4]),'Location','southoutside','NumColumns',3);
export_panel(fig,folder,'exp27_tail'); close(fig);
end
