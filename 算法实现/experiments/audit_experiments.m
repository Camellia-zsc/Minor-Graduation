function report = audit_experiments(c)
% Cross-check numerical evidence, sampling budgets and both figure formats.
id=(0:21)'; csvRows=zeros(22,1); pngBytes=csvRows; pdfBytes=csvRows;
for j=1:22
    if id(j)<7, pattern=sprintf('exp%d_*',id(j));
    else, pattern=sprintf('exp%02d_*',id(j)); end
    png=dir(fullfile(c.figdir,[pattern '.png']));
    pdf=dir(fullfile(c.figdir,[pattern '.pdf']));
    assert(isscalar(png) && isscalar(pdf) && png.bytes>2000 && pdf.bytes>2000, ...
        'Missing or duplicate figures for experiment %d',id(j));
    pngBytes(j)=png.bytes; pdfBytes(j)=pdf.bytes;
    csv=fullfile(c.outdir,sprintf('exp%02d.csv',id(j)));
    if id(j)==12
        data=readmatrix(csv);
        assert(all(isfinite(data(2:end,2:end)),'all'));
        csvRows(j)=size(data,1)-1;
    else
        T=readtable(csv);
        assert(~isempty(T) && all(isfinite(T{:,vartype('numeric')}),'all'));
        csvRows(j)=height(T);
        if ismember(id(j),[8 9 14:17 19:21])
            assert(all(T.errors>=c.min_errors | T.bits>=c.max_bits),'Insufficient BER samples: %d',id(j));
            assert(all(T.bits<=c.max_bits & T.errors<=T.bits));
        end
        if id(j)==8
            assert(all(T.theory>=T.lo95 & T.theory<=T.hi95),'AWGN confidence check failed.');
        elseif id(j)==18
            assert(height(T)==numel(c.grid)^2);
        end
    end
end
for k=1:5
    x=load(fullfile(c.outdir,sprintf('stage%d.mat',k)),'results');
    r=x.results;
    % A checkout can move between machines without changing the experiment.
    omit={'outdir','figdir'};
    assert(isequaln(rmfield(r.cfg,omit),rmfield(c,omit)),'Inconsistent stage configuration for stage %d',k);
    if strcmp(c.mode,'formal'), assert(r.cfg.n_trials>=500); end
    switch k
        case 1
            assert(all([r.exp1.power_ok_all]) && size(r.exp2.samples,1)==c.n_trials);
        case 2
            assert(size(r.exp9.raw,1)==c.n_trials);
        case 3
            assert(size(r.exp13.errors,1)==c.n_trials && all(isfinite(r.exp13.errors),'all'));
        case 4
            assert(size(r.exp16.raw,1)==c.n_trials && range_local(r.exp17.summary.position_m)<1e-9);
            assert(isequaln(r.exp14.raw,r.exp15.raw));
            if c.total_antennas==4*c.N && c.total_watts==4*c.P_ap
                ix=r.exp14.summary.x==4;
                shared=r.exp14.raw(:,ix);
                assert(isequaln(shared(:,1),shared(:,2)));
            end
            paired_report(c,r.exp14,14,1);
            nodes=r.exp14;
        case 5
            assert(size(r.exp21.raw,1)==c.n_trials && all(r.exp21.raw_ms>0,'all'));
            assert(isequal(r.exp19.raw(:,6),r.exp20.raw(:,4)));
            assert(all([r.exp20.raw(:,4).met] >= [r.exp20.raw(:,1).met]));
            paired_report(c,r.exp19,19,5);
            paired_report(c,r.exp20,20,1);
            paired_report(c,r.exp21,21,1);
            position_distribution(c,nodes,r.exp19);
            timing=load(fullfile(c.outdir,'comparison_timing.mat'),'ms','T');
            assert(isequal(size(timing.ms),[c.n_trials 6]) && all(timing.ms>0,'all'));
            assert(max(abs(timing.T.mean_ms-mean(timing.ms,1)'))<1e-8);
    end
end
test_link(c); test_design(c);
report=table(id,csvRows,pngBytes,pdfBytes);
writetable(report,fullfile(c.outdir,'audit.csv'));
fprintf('Validated %d experiments, %d stages, %d trials per main sweep.\n',height(report),5,c.n_trials);
end

function y=range_local(x)
y=max(x)-min(x);
end
