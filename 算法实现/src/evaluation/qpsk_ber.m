function [average,perUser] = qpsk_ber(G,noiseVariance)
% Exact flat-channel bit error probability for coherent sign decisions.
% G is users x streams x candidates, one independent Gray QPSK per stream.
[U,S,B]=size(G);
assert(U<=S && S<=6 && noiseVariance>0,'Enumeration supports up to six streams.');
% Quadrant symmetry: average the positive in-phase bit over all other streams.
% QPSK contributes independent signs to the real and imaginary coordinates.
persistent signs
if isempty(signs) || size(signs,2)~=2*(S-1)
    if S==1, signs=zeros(1,0);
    else, signs=2*(dec2bin(0:4^(S-1)-1,2*(S-1))-'0')-1; end
end
perUser=zeros(U,B);
for u=1:U
    h=reshape(G(u,:,:),S,B);
    d=h(u,:);
    other=h([1:u-1 u+1:S],:).*exp(-1i*angle(d));
    margin=abs(d)+signs*[real(other); -imag(other)];
    perUser(u,:)=mean(.5*erfc(margin/sqrt(2*noiseVariance)),1);
end
average=mean(perUser,1);
end
