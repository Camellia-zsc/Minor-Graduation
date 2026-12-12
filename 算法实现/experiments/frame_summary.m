function result = frame_summary(c,id,raw,x,series)
% raw(t,j) contains paired, per-frame observations. Errors are squared until aggregation.
T=table(x(:),string(series(:)),'VariableNames',{'x','series'});
for key=string(fieldnames(raw))'
    z=reshape([raw.(key)],size(raw));
    if ismember(key,["bits","errors"])
        T.(key)=sum(z,1)';
    else
        [v,lo,hi]=trial_ci(z,ismember(key,["range_m","angle_deg","position_m"]));
        if key=="ber"
            [~,~,up]=ber_ci(T.errors,T.bits);
            hi(T.errors==0)=up(T.errors==0);
        elseif key=="met"
            [v,lo,hi]=ber_ci(sum(z,1),size(z,1)*ones(1,size(z,2)));
        end
        T.(key)=v';
        T.(key+"_lo95")=max(0,lo');
        T.(key+"_hi95")=hi';
    end
end
writetable(T,fullfile(c.outdir,sprintf('exp%02d.csv',id)));
result=struct('summary',T,'raw',raw);
end
