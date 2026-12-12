function check_upstream(folder)
% Optional offline cross-check with four clean upstream checkouts.
root = fileparts(fileparts(mfilename('fullpath')));
old = path; oldFig = get(groot,'defaultFigureVisible');
restore = onCleanup(@() path(old));
resetFig = onCleanup(@() set(groot,'defaultFigureVisible',oldFig));
addpath(fullfile(root,'src')); setup_paths();
addpath(fullfile(folder,'isac','beamforming'),fullfile(folder,'isac','utils'), ...
    fullfile(folder,'book','code'),genpath(fullfile(folder,'doa')));
cfg = default_params(); rng(cfg.rng_seed);
[H,A] = build_channel(cfg,deploy_topology(cfg));
toRef = @(x) permute(x,[3 1 2]);
f = prec_mrt(H,1); g = sens_nullspace(H,A,1,0);
delta = [max(abs(toRef(f)-beam_matched_filter(toRef(H))),[],'all'), ...
    max(abs(toRef(g)-beam_nulling(toRef(H),toRef(A))),[],'all')];
s = eval_sensing(A,f,g,0.1);
delta(3) = abs(s.snr_total-compute_sensing_SNR(10,toRef(A),toRef(f),toRef(g)));
% Match the book's genie-aided MR example with trace(B) = ||h||^2.
N = cfg.N; K = cfg.U; L = cfg.M;
hs = reshape(permute(H,[2 1 3]),N*L,1,K);
B = zeros(N,N,L,K);
for l=1:L
    for k=1:K, B(:,:,l,k)=eye(N)*norm(H(l,:,k))^2/N; end
end
[~,~,~,~,~,~,~,~,~,se] = functionComputeSE_downlink(hs,hs,ones(L,K),B,0*B, ...
    200,K,1,N,K,L,1,B,(1:K)',ones(L,K)/K,zeros(L,K),1);
cc = eval_comm(H,f,0*g,1);
delta(4) = max(abs(se-(1-K/200)*cc.rate));
fprintf('MRT, NSP, illumination, book SE errors: %.4g %.4g %.4g %.4g\n',delta);
assert(all(delta<1e-8));
design = ula_1d(16,0.5);
a = steering_matrix(design,1,pi/6);
sp = music_1d(a*a'+.01*eye(16),1,design,1,1800,'Unit','degree');
assert(abs(sp.x_est-30)<0.11 && norm(a-steer_ula(pi/3,16,.5))<1e-10);
fprintf('doa-tools broadside: %.3f deg\n',sp.x_est);
angles=deg2rad([-45 0 30 66]);
for phi=angles
    ref=crb_general_det_1d(design,1,phi,2.5,0.8,cfg.K);
    [~,sd]=echo_bound(cfg,2.5/0.8,pi/2-phi);
    assert(abs(sd^2/ref-1)<1e-10,'Conditional angle CRB convention mismatch.');
end
fprintf('doa-tools conditional angle variance: 4 angles passed.\n');
set(groot,'defaultFigureVisible','off');
check_ofdm(fullfile(folder,'ofdm','OFDM_ISAC_simulation.m'));
end

function check_ofdm(file)
% Execute only the pinned Wu script from a trusted checkout. Reduce loop counts in memory.
rng(20260909);
src = fileread(file);
src = strrep(src,'clc, clear','');
src = strrep(src,'parfor','for');
src = strrep(src,'nFrame = 4000','nFrame = 24');
src = strrep(src,'nFrame = 1000','nFrame = 12');
src = strrep(src,'0:3:30','0:9:18');
src = strrep(src,'-30:5:10','-20:10:0');
eval(src);
fprintf('OFDM BER: %.6g %.6g %.6g\n',berList);
fprintf('OFDM RMSE: %.6g %.6g %.6g\n',rmseList);
assert(all(diff(berList)<0) && all(rmseList<0.15));
end
