function d = validate_receiver(c)
d.cfg=c;
d.seeds=c.rng_seed+260000+(1:c.n_trials);
d.widths=[2 5 10];
d.names=["RZF+NSP","joint","poolFixed","poolEnergy","poolRisk"];
fixed=struct('comm','rzf','sens','null');
for t=1:c.n_trials
    s=network_scene(c,d.seeds(t));
    % Raw K*L by N complex thermal noise, fixed across beams and prior widths.
    s.Z=complex_noise(c.K*c.L,c.N,c.M);
    for k=1:numel(d.widths)
        c.prior_deg=d.widths(k);
        s=set_target(c,s,s.xy,c.prior_deg);
        g=joint_grid(c,s.H,s.A,s.predRange);
        old=select_joint(g,c.threshold_db);
        [risk,prior,common]=cooperative_design(c,s.H,s.ap,s.axis,s.predRange,s.predAngle);
        power=select_protected(c,common,-common.objective);
        choices={fixed,old,fixed,power,risk.opts};
        for j=1:numel(choices)
            scene=s;
            if j>=3, scene.A=prior.A; end
            if j==5, b=risk;
            else, b=run_scheme(c,s.H,scene.A,choices{j}); end
            [row,base,revised]=score_frame(c,scene,b);
            only=base.est;
            for m=1:c.M, only(m).range=revised(m).range; end
            estimates={base.est,only,revised};
            for stage=1:3
                [xy,info]=screen_fusion(c,s.ap,s.axis,estimates{stage},s.predRange,s.predAngle,prior.xy);
                error2(t,j,k,stage)=sum((xy-s.xy).^2); %#ok<AGROW>
                rejected(t,j,k,stage)=nnz(~info.keep); %#ok<AGROW>
                fallback(t,j,k,stage)=info.prior_only; %#ok<AGROW>
            end
            row.new_range_m2=mean(([revised.range]-s.range).^2);
            row.max_power=max(b.pow_total);
            raw(t,j,k)=row; %#ok<AGROW>
        end
    end
    if t==1 || mod(t,50)==0, fprintf('Receiver: %d / %d\n',t,c.n_trials); end
end
d.raw=raw; d.error2=error2; d.rejected=rejected; d.fallback=fallback;
end
