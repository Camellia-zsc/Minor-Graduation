function z = select_protected(c,g,cost)
% Feasibility comes first. Resolve ties with the predicted uncoded BER.
i=find(abs(g.grid-c.p_comm_ratio)<1e-12,1);
assert(~isempty(i),'Include the reference communication power fraction in the grid.');
limit=g.ber(i,end);
valid=g.minSINR>=10^(c.threshold_db/10);
ok=any(valid,'all');
if ~ok
    valid=g.minSINR==max(g.minSINR,[],'all');
end
eligible=valid & g.ber<=limit+1e-12;
guard=any(eligible,'all');
if ~guard
    eligible=valid & g.ber<=min(g.ber(valid))+1e-12;
end
best=min(cost(eligible));
idx=find(eligible & cost==best);
[~,j]=min(g.ber(idx));
idx=idx(j);
[i,j]=ind2sub(size(cost),idx);
z=struct('comm','rzf','sens','null','p_comm_ratio',g.grid(i), ...
    'lambda',g.grid(j),'minSINR',g.minSINR(idx),'feasible',ok, ...
    'ber_limit',limit,'expected_ber',g.ber(idx),'protected',guard,'cost',best);
end
