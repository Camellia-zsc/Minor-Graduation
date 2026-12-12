function [row,details,rematched] = score_frame(c,s,b,phaseSD,previous)
% A site-wide residual phase rotates downlink signals. Local monostatic
% range and MUSIC spectra are invariant to that common phase.
if nargin<4, phaseSD=0; end
assert(b.ap_power_ok,'Per-site power budget exceeded.');
phase=deg2rad(phaseSD)*s.phase_draw(1:c.M);
H=s.H.*exp(-1i*phase);
if phaseSD==0, link=b.comm;
else, link=eval_comm(H,b.Fcomm,b.Fsens,c.sigma_u2); end
d=receive_link(c,s.frame,H,b,[],floor(c.max_bits/c.n_trials));
row=struct('bits',d.bits,'errors',sum(d.errors),'ber',d.ber, ...
    'rate',link.sum_rate,'minSINR',link.min_sinr,'met',double(link.min_sinr>=10^(c.threshold_db/10)));
if nargin<5
    W=cat(3,b.Fcomm,b.Fsens);
    gain=zeros(1,c.M);
    for m=1:c.M
        F=reshape(W(m,:,:),c.N,[]);
        gain(m)=sum(abs(conj(s.trueA(m,:))*F).^2);
        y=echo_observation(c,s.frame,F,s.A(m,:).',s.range(m),s.angle(m),s.Z(:,:,m));
        est(m)=estimate_echo(c,y); %#ok<AGROW>
        if nargout>2
            rematched(m)=rematch_delay(c,y,s.frame.q,F,s.A(m,:).',est(m)); %#ok<AGROW>
        end
    end
    [xy,local]=fuse_position(c,s.ap,s.axis,est);
    details=struct('position',xy,'local',local,'est',est,'gain',gain);
else
    assert(nargout<3,'Cannot rematch without receiver matrices.');
    details=previous;
end
row.gain=sum(details.gain)/(c.M*c.P_ap);
row.echo=sum(details.gain.*(c.echo_radius./s.range).^4)/c.echo_noise;
row.range_m=mean(([details.est.range]-s.range).^2);
row.angle_deg=mean(rad2deg([details.est.angle]-s.angle).^2);
row.position_m=sum((details.position-s.xy).^2);
row.rho=b.opts.p_comm_ratio;
row.lambda=double(strcmpi(b.opts.sens,'null'))*b.opts.lambda;
end
