function [T,fig] = replay_frame(trial,sd,study)
% REPLAY_FRAME(274,5,'research') or REPLAY_FRAME(1,10,'validation').
% Rebuild a poolRisk observation without loading any stored estimates.
if nargin<1, trial=274; end
if nargin<2, sd=5; end
if nargin<3, study='research'; end
root=fileparts(mfilename('fullpath'));
addpath(fullfile(root,'src')); setup_paths();
study=validatestring(study,{'research','validation'});
c=default_params(); c.prior_deg=sd;
if strcmp(study,'research'), offset=230000; c.n_trials=500;
else, offset=260000; c.n_trials=1000; end
validateattributes(trial,{'numeric'},{'integer','scalar','>=',1,'<=',c.n_trials});
validateattributes(sd,{'numeric'},{'nonnegative','scalar','finite'});
state=rng; restore=onCleanup(@()rng(state));
s=network_scene(c,c.rng_seed+offset+trial);
if strcmp(study,'validation'), s.Z=complex_noise(c.K*c.L,c.N,c.M); end
[b,p]=cooperative_design(c,s.H,s.ap,s.axis,s.predRange,s.predAngle);
s.A=p.A;
[row,base,matched]=score_frame(c,s,b);
[x0,g0]=screen_fusion(c,s.ap,s.axis,base.est,s.predRange,s.predAngle,p.xy);
[x1,g1]=screen_fusion(c,s.ap,s.axis,matched,s.predRange,s.predAngle,p.xy);
T=table((1:c.M)',s.range',[base.est.range]',[matched.range]', ...
    rad2deg(p.angle-s.angle)',rad2deg([matched.angle]-s.angle)',g0.keep',g1.keep', ...
    'VariableNames',{'ap','true_m','before_m','after_m','prior_error_deg','angle_error_deg','kept_before','kept_after'});
fprintf('%s %d, SD %.1f deg, position error %.6g -> %.6g m, BER %.5f\n', ...
    study,trial,sd,norm(x0-s.xy),norm(x1-s.xy),row.ber);
disp(T);
% Ground truth first enters the visualization here, to highlight the worst range.
[~,m]=max(abs(T.before_m-T.true_m));
W=cat(3,b.Fcomm,b.Fsens);
F=reshape(W(m,:,:),c.N,[]);
y=echo_observation(c,s.frame,F,s.A(m,:).',s.range(m),s.angle(m),s.Z(:,:,m));
[ref,a]=echo_template(c,s.frame.q,F,s.A(m,:).',matched(m).angle);
z=y*conj(a)/c.N;
u=(max(0,s.range(m)-6):.01:s.range(m)+6)';
v=abs(exp((4i*pi*c.df/c.c0)*u*(0:c.K-1))*[z conj(ref).*z]).^2;
fig=figure('Position',[20 20 1100 460],'Color','w');
tiledlayout(1,2,'TileSpacing','compact');
nexttile; plot(u,10*log10(max(v./max(v,[],1),1e-6)),'LineWidth',1.6);
xline(s.range(m),'k--','LineWidth',1.1); ylim([-35 2]); grid on;
legend('初始匹配','角度重匹配','真实距离','Location','southoutside','NumColumns',3);
xlabel('距离 (m)'); ylabel('归一化功率 (dB)'); title(sprintf('站 %d 的距离谱局部放大',m));
nexttile; bar(100*[T.before_m-T.true_m T.after_m-T.true_m]);
grid on; xticks(1:c.M); xlabel('站点'); ylabel('测距有符号误差 (cm)');
legend('初始匹配','角度重匹配','Location','southoutside','NumColumns',2);
title(sprintf('第 %d 帧，融合误差 %.2f cm 至 %.2f cm',trial,100*norm(x0-s.xy),100*norm(x1-s.xy)));
end
