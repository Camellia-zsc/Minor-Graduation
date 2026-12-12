function r = sensing_experiments(c)
% Spectra use a shared multi-stream frame. The bound benchmark isolates a single beam.
c.M=1; c.V=1;
rng(c.rng_seed+100000);
theta=deg2rad(73.37); distance=83.7;
topo.ap_pos=[0;0];
topo.ue_pos=60*[cosd(linspace(25,150,c.U));sind(linspace(25,150,c.U))];
topo.target_pos=distance*[cos(theta);sin(theta)];
[H,~]=build_channel(c,topo);
prior=steer_ula(theta+deg2rad(c.prior_deg),c.N,c.d_over_lambda);
b=run_scheme(c,H,prior.',struct('comm','rzf','sens','null'));
F=reshape(cat(3,b.Fcomm,b.Fsens),c.N,[]);
f=ofdm_frame(c);
comm=receive_link(c,f,H,b);
y=echo_observation(c,f,F,prior,distance,theta);
[est,s]=estimate_echo(c,y);
r.exp10=struct('range_m',distance,'angle_deg',rad2deg(theta),'estimate',est, ...
    'spectrum',s,'echo',y,'tx',f.q,'beam',F,'ber',comm.ber);
db=@(p) 10*log10(max(p/max(max(p(:)),eps),1e-6));
fig=figure('Position',[20 20 980 480]);
plot(s.range,db(s.power),'LineWidth',1.4); hold on;
xline(distance,'--','LineWidth',1.3);
plot(est.range,0,'ro','LineWidth',2);
grid on; xlabel('距离 (m)'); ylabel('相对功率 (dB)'); ylim([-55 4]);
title(sprintf('OFDM 距离谱     真值 %.2f m     估计 %.3f m',distance,est.range));
legend('匹配后距离谱','目标距离','连续峰值估计','Location','northeast');
writetable(table(s.range,db(s.power),'VariableNames',{'range_m','power_dB'}),fullfile(c.outdir,'exp10.csv'));
export_panel(fig,c.figdir,'exp10_range'); close(fig);
fig=figure('Position',[20 20 980 480]);
plot(s.angles,[db(s.bartlett);db(s.music)]','LineWidth',1.6);
xline(rad2deg(theta),'--'); grid on; ylabel('归一化谱 (dB)'); xlabel('端射角 (°)');
title(sprintf('单目标空间谱     真值 %.2f°     MUSIC 估计 %.3f°',rad2deg(theta),rad2deg(est.angle)));
legend('常规波束扫描','MUSIC','真实方位','Location','northeast');
r.exp11=table(s.angles',db(s.bartlett)',db(s.music)','VariableNames',{'angle_deg','bartlett_dB','music_dB'});
writetable(r.exp11,fullfile(c.outdir,'exp11.csv'));
export_panel(fig,c.figdir,'exp11_music'); close(fig);
fig=figure('Position',[20 20 970 550]);
imagesc(s.angles,s.range,db(s.map)); axis xy; clim([-40 0]); colormap(turbo(256)); hold on;
plot(rad2deg(theta),distance,'wo','MarkerSize',16,'LineWidth',1.5);
plot(rad2deg(est.angle),est.range,'w+','MarkerSize',10,'LineWidth',1.5);
cb=colorbar; cb.Label.String='相对功率 (dB)';
legend('真值','估计','Location','northeast','TextColor','w');
xlabel('端射角 (°)'); ylabel('距离 (m)'); title('接收阵列与子载波联合扫描');
r.exp12=[NaN s.angles; s.range db(s.map)];
writematrix(r.exp12,fullfile(c.outdir,'exp12.csv'));
export_panel(fig,c.figdir,'exp12_range_angle'); close(fig);

% Rank-one constant-modulus illumination gives a separable Fisher matrix.
c.U=1;
F=[zeros(c.N,1) prior/sqrt(c.N)];
gain=(c.echo_radius/distance)^4*abs(steer_ula(theta,c.N,c.d_over_lambda)'*F(:,2))^2;
x=c.echo_db(:);
err=zeros(c.n_trials,numel(x),2);
for t=1:c.n_trials
    rng(c.rng_seed+130000+t);
    f=ofdm_frame(c);
    c.echo_noise=0;
    clean=echo_observation(c,f,F,prior,distance,theta,zeros(c.K,c.N));
    noise=complex_noise(c.K,c.N);
    for j=1:numel(x)
        c.echo_noise=gain*10^(-x(j)/10);
        e=estimate_echo(c,clean+sqrt(c.echo_noise)*noise);
        err(t,j,:)=[e.range-distance rad2deg(e.angle-theta)];
    end
end
[dr,rl,rh]=trial_ci(err(:,:,1).^2,true);
[da,al,ah]=trial_ci(err(:,:,2).^2,true);
[br,ba]=echo_bound(c,c.L*10.^(x/10),theta);
T=table(x,dr',rl',rh',br,da',al',ah',rad2deg(ba),'VariableNames', ...
    {'echo_dB','range_m','range_lo95','range_hi95','bound_m','angle_deg','angle_lo95','angle_hi95','bound_deg'});
r.exp13=struct('summary',T,'errors',err); writetable(T,fullfile(c.outdir,'exp13.csv'));
fig=figure('Position',[30 30 1220 480]); tiledlayout(1,2,'TileSpacing','compact');
for j=1:2
    nexttile;
    if j==1, v=dr'; l=rl'; h=rh'; bound=br; label='测距误差 (m)';
    else, v=da'; l=al'; h=ah'; bound=rad2deg(ba); label='测角误差 (°)'; end
    errorbar(x,v,v-max(l,1e-10),h-v,'o-','LineWidth',1.5); hold on;
    plot(x,bound,'--','LineWidth',1.6); set(gca,'YScale','log'); grid on;
    legend('仿真 RMSE 与 95% 区间','CRB 平方根','Location','southwest');
    xlabel('单阵元单资源单元回波 SNR (dB)'); ylabel(label); title(label);
end
export_panel(fig,c.figdir,'exp13_accuracy'); close(fig);
end
