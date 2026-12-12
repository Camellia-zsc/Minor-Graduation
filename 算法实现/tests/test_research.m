function test_research()
% Regression cases do not depend on the held-out experiment seeds.
c=default_params();
s=network_scene(c,734);
assert(abs(qpsk_ber(1,.5)-.5*erfc(1))<1e-12);
assert(abs(qpsk_ber(zeros(1,3),.5)-.5)<1e-12);
[~,~,hi]=ber_ci([0 1],100);
assert(hi(1)>0 && hi(2)>hi(1));
% Independent brute force over all four symbols, including the desired one.
G=[.5+.6i -.2+.4i 1.1i; -.25i -.9i .3];
q=exp(1i*(pi/4+(0:3)*pi/2));
[x,y,z]=ndgrid(q,q,q);
tx=[x(:) y(:) z(:)];
v=(tx*G.').*exp(-1i*angle(diag(G))).';
expected=mean(.25*(erfc(real(v).*sign(real(tx(:,1:2)))/sqrt(.3))+ ...
    erfc(imag(v).*sign(imag(tx(:,1:2)))/sqrt(.3))),'all');
assert(abs(qpsk_ber(G,.3)-expected)<1e-13);
p=pool_prior(c,s.ap,s.axis,s.range,s.angle);
assert(norm(p.xy-s.xy)<1e-8 && norm(p.A-s.trueA,'fro')<1e-8);
c.grid=0:.25:1;
[g,B]=joint_grid(c,s.H,p.A,p.range);
% With no prior spread the risk reduces to a direct polar-to-XY Fisher sum.
p.factor=zeros(2);
[risk,~,w]=position_risk(c,s.ap,s.axis,p,B);
assert(abs(sum(w)-1)<1e-12);
for i=1:5
    for j=1:5
        b=run_scheme(c,s.H,p.A,struct('comm','rzf','sens','null', ...
            'p_comm_ratio',c.grid(i),'lambda',c.grid(j)));
        W=cat(3,b.Fcomm,b.Fsens);
        eff=reshape(s.H,[],c.U)'*reshape(W,[],c.U+c.V);
        assert(abs(g.ber(i,j)-qpsk_ber(eff,c.sigma_u2))<1e-11);
        J=zeros(2);
        for m=1:c.M
            gain=norm(conj(p.A(m,:))*reshape(W(m,:,:),c.N,[]))^2;
            snr=c.L*(c.echo_radius/p.range(m))^4*gain/c.echo_noise;
            [sr,sa]=echo_bound(c,snr,p.angle(m));
            phi=p.angle(m)+s.axis(m);
            R=[cos(phi) -sin(phi);sin(phi) cos(phi)];
            J=J+R*diag([sr^-2 (sa*p.range(m))^-2])*R';
        end
        assert(abs(risk(i,j)/trace(J\eye(2))-1)<1e-9);
    end
end
[beam,p,g]=cooperative_design(c,s.H,s.ap,s.axis,s.predRange,s.predAngle);
assert(beam.opts.feasible && beam.opts.protected && beam.opts.expected_ber<=beam.opts.ber_limit+1e-12);
% A change of unobservable truth and received data must not affect the decision.
s.xy=[NaN;NaN]; s.trueA(:)=NaN; s.frame=[]; s.Z=[]; s.range=[]; s.angle=[];
copy=cooperative_design(c,s.H,s.ap,s.axis,s.predRange,s.predAngle);
assert(isequaln(beam,copy));
c.threshold_db=1000;
opts=select_protected(c,g,g.risk);
assert(~opts.feasible && opts.minSINR==max(g.minSINR,[],'all'));
for m=1:c.M
    e(m)=struct('range',p.range(m),'angle',p.angle(m),'snr',1,'coherence',100); %#ok<AGROW>
end
e(2).range=.63; e(3).coherence=0;
[x,info]=screen_fusion(c,s.ap,s.axis,e,p.range,p.angle,p.xy);
assert(isequal(info.keep,logical([1 0 0 1])) && norm(x-p.xy)<1e-8);
[e.coherence]=deal(0);
[x,info]=screen_fusion(c,s.ap,s.axis,e,p.range,p.angle,p.xy);
assert(info.prior_only && isequal(x,p.xy));
% A multi-stream, off-grid point with a mismatched transmit reference.
c=default_params(); c.echo_noise=0;
s=network_scene(c,735);
prior=s.A(1,:).'; theta=s.angle(1)+.09;
F=complex_noise(c.N,c.U+1)/sqrt(c.N);
y=echo_observation(c,s.frame,F,prior,83.73,theta,zeros(c.K,c.N));
est=estimate_echo(c,y);
corrected=rematch_delay(c,y,s.frame.q,F,prior,est);
assert(abs(corrected.range-83.73)<1e-7 && corrected.angle==est.angle);
assert(abs(est.range-83.73)>1e-5);
rotated=rematch_delay(c,y*exp(.8i),s.frame.q,F,prior,est);
assert(abs(rotated.range-corrected.range)<1e-8);
silent=rematch_delay(c,y,s.frame.q,0*F,prior,est);
assert(silent.coherence==0);
% Exercise wide, rank-deficient and single-user channels, including exact zeros.
c=default_params(); c.grid=0:.25:1;
for N=[2 8]
    for U=[1 3]
        c.N=N; c.U=U; c.M=1;
        h=ones(1,N,U);
        h(:,:,end)=0;
        for kappa={[],0,.2}
            c.alpha_rzf=kappa{1};
            [g,~]=joint_grid(c,h,ones(1,N),80);
            assert(all(isfinite(g.ber),'all') && all(g.minSINR==0,'all'));
        end
    end
end
fprintf('Research: exact QPSK BER, information, priors, gates and fallback passed.\n');
end
