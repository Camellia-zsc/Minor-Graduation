function [ber,lo,hi] = ber_ci(errors,bits)
% Wilson interval, with an exact one-sided 95% bound for zero observed errors.
if isscalar(bits), bits=repmat(bits,size(errors)); end
assert(isequal(size(bits),size(errors)) && all(bits>0 & errors>=0 & errors<=bits,'all'));
ber=errors./bits;
z=1.95996398454;
mid=ber+z^2./(2*bits);
half=z*sqrt((ber.*(1-ber)+z^2./(4*bits))./bits);
lo=max(0,(mid-half)./(1+z^2./bits));
hi=min(1,(mid+half)./(1+z^2./bits));
hi(errors==0)=-expm1(log(.05)./bits(errors==0));
lo(errors==0)=0;
end
