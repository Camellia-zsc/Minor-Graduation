function data = research_experiments(c)
% Independent of all development/replay examples. Baselines get the same
% receiver gate afterwards, without another draw of noise or beam design.
schemes=baseline_schemes();
data.names=[string({schemes.name}) "joint" "guard" "poolFixed" "poolEnergy" "poolRisk"];
data.widths=[2 5 10];
data.seeds=c.rng_seed+230000+(1:c.n_trials);
data.replay=replay_failures(c);
data.time_ms=zeros(c.n_trials,3);
for t=1:c.n_trials
    s=network_scene(c,data.seeds(t));
    for k=1:numel(data.widths)
        c.prior_deg=data.widths(k);
        s=set_target(c,s,s.xy,c.prior_deg);
        [g,~]=joint_grid(c,s.H,s.A,s.predRange);
        [risk,prior,shared]=cooperative_design(c,s.H,s.ap,s.axis,s.predRange,s.predAngle);
        old=select_joint(g,c.threshold_db);
        guard=select_protected(c,g,-g.objective);
        energy=select_protected(c,shared,-shared.objective);
        for j=1:numel(data.names)
            scene=s;
            if j>=8, scene.A=prior.A; end
            switch j
                case {1,2,3,4,5}
                    opts=schemes(j);
                case 6
                    opts=old;
                case 7
                    opts=guard;
                case 8
                    opts=schemes(5);
                case 9
                    opts=energy;
                case 10
                    opts=risk.opts;
            end
            if j==10, b=risk;
            else, b=run_scheme(c,s.H,scene.A,opts); end
            [row,d]=score_frame(c,scene,b);
            [xy,info]=screen_fusion(c,s.ap,s.axis,d.est,s.predRange,s.predAngle,prior.xy);
            W=reshape(cat(3,b.Fcomm,b.Fsens),[],c.U+1);
            row.predict=qpsk_ber(reshape(s.H,[],c.U)'*W,c.sigma_u2);
            row.screened_m2=sum((xy-s.xy).^2);
            row.rejected=nnz(~info.keep);
            row.prior_only=double(info.prior_only);
            row.overbudget=max(b.pow_total)-c.P_ap;
            row.guard_ok=double(row.predict<=guard.ber_limit+1e-12);
            if isfield(opts,'expected_ber')
                assert(abs(row.predict-opts.expected_ber)<1e-10 && row.met==opts.feasible);
                assert(row.guard_ok==opts.protected);
            end
            raw(t,j,k)=row; %#ok<AGROW>
        end
        priorErrors(t,:,k)=[mean((s.predAngle-s.angle).^2) ...
            mean((prior.angle-s.angle).^2) sum((prior.xy-s.xy).^2)]; %#ok<AGROW>
    end
    % Rotate the order of single-call timings. Exclude data generation and receiver.
    c.prior_deg=data.widths(1);
    s=set_target(c,s,s.xy,c.prior_deg);
    for j=circshift(1:3,mod(t,3))
        start=tic;
        if j==3
            b=cooperative_design(c,s.H,s.ap,s.axis,s.predRange,s.predAngle);
        else
            opts=schemes(5);
            if j==2
                g=joint_grid(c,s.H,s.A,s.predRange);
                opts=select_joint(g,c.threshold_db);
            end
            b=run_scheme(c,s.H,s.A,opts);
        end
        data.time_ms(t,j)=toc(start)*1000;
        assert(b.ap_power_ok);
    end
    if t==1 || mod(t,25)==0, fprintf('Research: %d / %d\n',t,c.n_trials); end
end
data.raw=raw;
data.priorErrors=priorErrors;
end

function T=replay_failures(c)
% Named failure cases from Exp19 and Exp21, never used in the test set.
trial=[396 450 450]; offset=[190000 210000 210000]; sd=[2 5 10];
for i=1:numel(trial)
    c.prior_deg=sd(i);
    seed=c.rng_seed+offset(i)+trial(i);
    s=network_scene(c,seed);
    if i==1, opts=struct('comm','rzf','sens','null');
    else, opts=select_joint(joint_grid(c,s.H,s.A,s.predRange),0); end
    b=run_scheme(c,s.H,s.A,opts);
    [row,d]=score_frame(c,s,b);
    p=pool_prior(c,s.ap,s.axis,s.predRange,s.predAngle);
    [x,info]=screen_fusion(c,s.ap,s.axis,d.est,s.predRange,s.predAngle,p.xy);
    for m=1:c.M
        values((i-1)*c.M+m,:)=[seed trial(i) sd(i) m s.range(m) d.est(m).range ...
            rad2deg(s.angle(m)) rad2deg(d.est(m).angle) d.est(m).snr d.est(m).coherence ...
            info.innovation(m) info.keep(m) norm(d.local(:,m)-s.xy) ...
            sqrt(row.position_m) norm(x-s.xy)]; %#ok<AGROW>
    end
end
T=array2table(values,'VariableNames',{'seed','trial','sd_deg','ap','true_m','est_m', ...
    'true_deg','est_deg','snr','coherence','innovation','keep','local_m','wls_m','screened_m'});
end
