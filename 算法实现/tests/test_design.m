function test_design(c)
s=network_scene(c,c.rng_seed+700);
g=joint_grid(c,s.H,s.A,s.predRange);
for i=unique([1 2 ceil(numel(c.grid)/2) numel(c.grid)])
    for j=unique([1 ceil(numel(c.grid)/2) numel(c.grid)])
        b=run_scheme(c,s.H,s.A,struct('comm','rzf','sens','null', ...
            'p_comm_ratio',c.grid(i),'lambda',c.grid(j)));
        W=cat(3,b.Fcomm,b.Fsens);
        local=sum(abs(sum(conj(s.A).*W,2)).^2,3);
        v=(c.echo_radius./s.predRange).^4*local/c.echo_noise;
        assert(abs(v-g.objective(i,j))<1e-9*max(1,v));
        assert(abs(b.comm.min_sinr-g.minSINR(i,j))<1e-9 && b.ap_power_ok);
    end
end
z=select_joint(g,1000);
assert(~z.feasible && z.minSINR==max(g.minSINR(:)));
z=select_joint(g,-100);
assert(z.feasible && abs(z.predicted-max(g.objective(g.minSINR>=1e-10)))<1e-10);
for m=1:c.M
    e(m)=struct('range',s.range(m),'angle',s.angle(m),'snr',1); %#ok<AGROW>
end
xy=fuse_position(c,s.ap,s.axis,e);
assert(norm(xy-s.xy)<1e-8);
% A collinear prior survives every partial projection, then disappears at lambda=1.
H=reshape([1;1],1,2,1);
soft=sens_nullspace(H,H,1,0,.9);
[strict,info]=sens_nullspace(H,H,1,0,1);
assert(norm(soft(:)-H(:)/sqrt(2))<1e-10 && info.degenerate && ~any(strict(:)));
assert(info.null_dim==1);
fprintf('Design: grid/direct, feasible/infeasible choice and fusion passed.\n');
end
