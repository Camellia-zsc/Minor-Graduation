function f = ofdm_frame(c)
% Unitary IFFT preserves symbol power. Columns index streams, frequency index varies fastest.
assert(c.cp>=0 && c.cp<=c.K && mod(c.cp,1)==0,'Invalid cyclic prefix.');
sz = [c.K*c.L,c.U+c.V];
f.q = complex(1-2*randi([0 1],sz),1-2*randi([0 1],sz))/sqrt(2);
x = ifft(reshape(f.q,c.K,[]),[],1)*sqrt(c.K);
f.time = reshape([x(end-c.cp+1:end,:);x],[],sz(2));
f.noise = complex_noise(size(f.time,1),c.U);
end
