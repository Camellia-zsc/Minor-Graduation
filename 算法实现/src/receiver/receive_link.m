function d = receive_link(c,f,H,b,taps,bitLimit)
% Precoding commutes with the IFFT for frequency-flat beam weights.
% The optional FIR is common to all spatial paths of one user.
if nargin<5 || isempty(taps), taps=ones(1,c.U); end
if nargin<6, bitLimit=2*c.K*c.L*c.U; end
assert(size(taps,1)<=c.cp+1 && size(taps,2)==c.U,'FIR exceeds CP or user count.');
W = reshape(cat(3,b.Fcomm,b.Fsens),[],c.U+c.V);
G = reshape(H,[],c.U)'*W;
rx = f.time*G.';
if size(taps,1)>1
    for u=1:c.U, rx(:,u)=filter(taps(:,u),1,rx(:,u)); end
end
rx = rx + sqrt(c.sigma_u2)*f.noise;
blocks = reshape(rx,c.K+c.cp,[]);
Y = reshape(fft(blocks(c.cp+1:end,:),[],1)/sqrt(c.K),c.K,c.L,c.U);
T = fft(taps,c.K,1);
desired = diag(G(:,1:c.U)).';
h = T.*desired;
denom = abs(T).^2.*sum(abs(G).^2,2).' + c.sigma_u2;
eq = conj(h)./max(denom,eps);
symbols = reshape(Y.*reshape(eq,c.K,1,c.U),[],c.U);
tx = f.q(:,1:c.U);
% Interleave users before truncation to maintain the same sampling budget per user.
take = min(floor(bitLimit/(2*c.U)),size(tx,1));
assert(take>=1,'Insufficient bit budget.');
e = (real(tx)<0)~=(real(symbols)<0);
ei = (imag(tx)<0)~=(imag(symbols)<0);
d.errors = sum(e(1:take,:)+ei(1:take,:),1);
d.bits = 2*take*c.U;
d.ber = sum(d.errors)/d.bits;
d.tx = tx;
d.rx = symbols;
d.freq = T;
end
