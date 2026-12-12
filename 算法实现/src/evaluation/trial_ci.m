function [mu,lo,hi] = trial_ci(x,rootMean)
% Independent frames are the sampling units. Transform MSE endpoints after averaging.
mu = mean(x,1);
half = 1.95996398454 * std(x,0,1)/sqrt(size(x,1));
lo = mu-half; hi = mu+half;
if nargin>1 && rootMean
    % Paired percentile bootstrap avoids negative MSE bounds after rare peak errors.
    persistent weight
    n=size(x,1);
    if isempty(weight) || size(weight,2)~=n
        rs=RandStream('mt19937ar','Seed',61023);
        bins=randi(rs,n,1000,n);
        weight=accumarray([repmat((1:1000)',n,1),bins(:)],1,[1000 n])/n;
    end
    boot=sort(weight*x,1);
    mu=sqrt(mu); lo=sqrt(boot(25,:)); hi=sqrt(boot(975,:));
end
end
