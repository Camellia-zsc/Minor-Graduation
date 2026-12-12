function [response,a,ref] = echo_template(c,symbols,F,prior,theta)
% Complex response after slow-time projection for a hypothesized angle.
a=steer_ula(theta,c.N,c.d_over_lambda);
x=reshape(symbols*(a'*F).',c.K,c.L);
reference=reshape(symbols*(prior'*F).',c.K,c.L);
norms=sqrt(sum(abs(reference).^2,2));
ref=conj(reference)./max(norms,eps);
ref(norms<eps,:)=1/sqrt(c.L);
response=sum(ref.*x,2);
end
