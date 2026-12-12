function paired_report(c,exp,id,baseline)
% Keep whole frames together when resampling. The paired RMSE difference
% is the difference of two roots, not the RMS of the paired differences.
raw=exp.raw;
[n,m]=size(raw);
rs=RandStream('mt19937ar','Seed',61023);
indices=randi(rs,n,1000,n);
weights=accumarray([repmat((1:1000)',n,1),indices(:)],1,[1000 n])/n;
T=exp.summary(:,{'x','series'});
T.trials=repmat(n,m,1);
T.missed=n-sum(reshape([raw.met],n,m),1)';
for key=["ber","rate","met","gain","echo","range_m","angle_deg","position_m"]
    y=reshape([raw.(key)],n,m);
    mu=mean(y,1);
    samples=weights*y;
    if ismember(key,["range_m","angle_deg","position_m"])
        mu=sqrt(mu);
        samples=sqrt(samples);
    end
    assert(max(abs(mu'-exp.summary.(key)))<1e-9);
    boot=sort(samples-samples(:,baseline),1);
    T.(key+"_diff")=(mu-mu(baseline))';
    T.(key+"_lo95")=boot(25,:)';
    T.(key+"_hi95")=boot(975,:)';
end
dist=sqrt(reshape([raw.position_m],n,m));
ordered=sort(dist,1);
T.median_m=median(dist,1)';
T.p95_m=ordered(ceil(.95*n),:)';
[mx,ix]=max(dist,[],1);
T.max_m=mx';
T.worst_trial=ix';
T.top1_MSE_share=(mx.^2./max(sum(dist.^2,1),eps))';
T.better_position=mean(dist<dist(:,baseline),1)';
T.reference_row=repmat(baseline,m,1);
writetable(T,fullfile(c.outdir,sprintf('paired_%02d.csv',id)));
end
