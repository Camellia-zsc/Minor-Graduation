function research_report(c,d)
% Recompute all tables from the per-frame observations, never from plot values.
[n,m,k]=size(d.raw);
assert(n==c.n_trials && m==numel(d.names) && k==numel(d.widths));
assert(numel(unique(d.seeds))==n && isempty(intersect(d.seeds,d.replay.seed)));
assert(all([d.raw.overbudget]<1e-9) && all(d.time_ms>0,'all'));
assert(all(isfinite(struct2array_local(d.raw)),'all'));
assert(isequal([d.raw(:,5,:).errors],[d.raw(:,8,:).errors]));
assert(all([d.raw(:,10,:).met]>=[d.raw(:,5,:).met]));
assert(all([d.raw(:,10,:).guard_ok]>= [d.raw(:,5,:).met]));
assert(all([d.raw.prior_only]==([d.raw.rejected]==c.M)));
if n>=500
    assert(max(abs(d.replay.wls_m(1:c.M:end)-[.56073125;53.9314;78.3381]))<1e-4);
end
writetable(d.replay,fullfile(c.outdir,'exp22.csv'));
flat=reshape(d.raw,n,[]);
v=@(key) reshape([flat.(key)],size(flat));
T=table(repelem(d.widths(:),m),repmat(d.names(:),k,1), ...
    'VariableNames',{'sd_deg','method'});
T.bits=sum(v('bits'))'; T.errors=sum(v('errors'))';
assert(all(T.bits<=c.max_bits & (T.errors>=c.min_errors | T.bits>=c.max_bits)));
bits=v('bits');
assert(all(bits==bits(1),'all'));
for key=["ber" "predict" "rate" "met" "gain" "echo" "rho" "lambda" "guard_ok"]
    values=v(key);
    if ismember(key,["met" "guard_ok"])
        [mu,lo,hi]=ber_ci(sum(values,1),n);
    else
        [mu,lo,hi]=trial_ci(values);
    end
    T.(key)=mu'; T.(key+"_lo95")=max(0,lo'); T.(key+"_hi95")=hi';
end
assert(max(abs(T.ber-T.errors./T.bits))<1e-12);
[a,b,e]=trial_ci(v('ber')-v('predict'));
T.cal_error=a'; T.cal_lo95=b'; T.cal_hi95=e';
writetable(T,fullfile(c.outdir,'exp23.csv'));
F=T(:,1:2);
for key=["range_m" "angle_deg" "position_m" "screened_m2"]
    values=v(key);
    label=erase(key,"_m2");
    if key=="position_m", label="raw"; end
    [mu,lo,hi]=trial_ci(values,true);
    F.(label+"_rmse")=mu'; F.(label+"_lo95")=lo'; F.(label+"_hi95")=hi';
    if ismember(label,["raw" "screened"])
        distance=sqrt(values);
        sorted=sort(distance);
        F.(label+"_median")=median(distance)';
        F.(label+"_p95")=sorted(ceil(n*.95),:)';
        F.(label+"_max")=sorted(end,:)';
        F.(label+"_ge10cm")=sum(distance>=.1)';
        [~,lo,hi]=ber_ci(sum(distance>=.1),n);
        F.(label+"_tail_lo95")=lo'; F.(label+"_tail_hi95")=hi';
    end
end
F.rejected=sum(v('rejected'))'; F.prior_only=sum(v('prior_only'))';
writetable(F,fullfile(c.outdir,'exp24.csv'));
P=table(d.widths(:),rad2deg(sqrt(squeeze(mean(d.priorErrors(:,1,:),1)))), ...
    rad2deg(sqrt(squeeze(mean(d.priorErrors(:,2,:),1)))),sqrt(squeeze(mean(d.priorErrors(:,3,:),1))), ...
    'VariableNames',{'sd_deg','original_angle_deg','pooled_angle_deg','pooled_xy_m'});
writetable(P,fullfile(c.outdir,'prior.csv'));
paired_comparisons(c,d);
[mu,lo,hi]=trial_ci(d.time_ms);
timing=table(d.names([5 6 10])',mu',median(d.time_ms)',lo',hi', ...
    'VariableNames',{'method','mean_ms','median_ms','lo95','hi95'});
writetable(timing,fullfile(c.outdir,'exp25.csv'));
plot_research(c,d,T,F,timing);
for id=22:25
    for ext=["png" "pdf"]
        files=dir(fullfile(c.figdir,"exp"+id+"_*."+ext));
        assert(isscalar(files) && files.bytes>2000);
    end
end
fprintf('Verified %d schemes, %d paired scenes at %d uncertainty levels.\n',m,n,k);
end

function arr=struct2array_local(raw)
fields=fieldnames(raw);
arr=zeros(numel(raw),numel(fields));
for j=1:numel(fields), arr(:,j)=[raw.(fields{j})]'; end
end

function paired_comparisons(c,d)
% Pair over complete independent scenes, including all station errors.
n=c.n_trials; B=2000;
rs=RandStream('mt19937ar','Seed',7321);
id=randi(rs,n,B,n);
weights=accumarray([repmat((1:B)',n,1) id(:)],1,[B n])/n;
comparisons=[6 5;7 6;8 5;9 7;9 8;10 9;10 8;10 5;10 6];
for k=1:numel(d.widths)
    raw=d.raw(:,:,k);
    a=comparisons(:,1); b=comparisons(:,2);
    T=table(repmat(d.widths(k),numel(a),1),d.names(a)',d.names(b)', ...
        'VariableNames',{'sd_deg','method','reference'});
    for key=["ber" "rate" "met" "position_m" "screened_m2" "tail"]
        if key=="tail", y=double(reshape([raw.screened_m2],size(raw))>=.1^2);
        else, y=reshape([raw.(key)],size(raw)); end
        mu=mean(y); boot=weights*y;
        if ismember(key,["position_m" "screened_m2"])
            mu=sqrt(mu); boot=sqrt(boot);
        end
        if key=="screened_m2", keyName="screened_m"; else, keyName=key; end
        diff=sort(boot(:,a)-boot(:,b));
        T.(keyName+"_diff")=(mu(a)-mu(b))';
        T.(keyName+"_lo95")=diff(50,:)';
        T.(keyName+"_hi95")=diff(1950,:)';
    end
    T.win=mean(y_position(raw(:,a))<y_position(raw(:,b)))';
    out{k}=T; %#ok<AGROW>
end
writetable(vertcat(out{:}),fullfile(c.outdir,'paired.csv'));
end

function y=y_position(raw)
y=reshape([raw.screened_m2],size(raw));
end
