function z = select_joint(g,thresholdDB,mode)
% Maximize the predicted echo score subject to QoS; report infeasible cases explicitly.
if nargin<3, mode='joint'; end
allowed=true(size(g.objective));
switch mode
    case 'rho'
        allowed(:,1:end-1)=false;
    case 'lambda'
        [~,i]=min(abs(g.grid-.5)); allowed(:)=false; allowed(i,:)=true;
    case 'joint'
    otherwise
        error('Unknown optimization mode.');
end
valid=allowed & g.minSINR>=10^(thresholdDB/10);
feasible=any(valid,'all');
if ~feasible
    valid=allowed & g.minSINR==max(g.minSINR(allowed));
end
score=g.objective; score(~valid)=-Inf;
[v,idx]=max(score(:));
[i,j]=ind2sub(size(score),idx);
z=struct('comm','rzf','sens','null','p_comm_ratio',g.grid(i),'lambda',g.grid(j), ...
    'predicted',v,'feasible',feasible,'minSINR',g.minSINR(idx));
end
