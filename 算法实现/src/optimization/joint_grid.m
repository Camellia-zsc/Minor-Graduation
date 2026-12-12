function [g,beams] = joint_grid(c,H,A,predictedRange)
% One-target RZF and soft projection. No true target coordinates or receiver data.
assert(c.V==1 && c.null_alpha==0 && c.P_ap>0 && c.sigma_u2>0 && c.echo_noise>0);
assert(numel(predictedRange)==c.M && all(isfinite(predictedRange) & predictedRange>0));
grid=c.grid(:).';
assert(issorted(grid,'strictascend') && grid(1)==0 && grid(end)==1);
nr=numel(grid);
weight=(c.echo_radius./predictedRange(:)).^4 / c.echo_noise;
P=c.P_ap*grid;
kappa=c.alpha_rzf;
if isempty(kappa), kappa=c.U*c.sigma_u2./max(P,eps); end
validateattributes(kappa,{'numeric'},{'real','finite','nonnegative'});
G=zeros(c.U,c.U,nr); commGain=zeros(nr,1);
L=zeros(c.U,nr); sensGain=zeros(1,nr);
for m=1:c.M
    h=reshape(H(m,:,:),c.N,c.U);
    a=A(m,:).';
    % A single SVD gives both the projector and the whole RZF power sweep.
    [left,D,right]=svd(h,'econ');
    k=min(c.N,c.U);
    d=diag(D(1:k,1:k));
    keep=d>max(size(h))*eps(max(d));
    Q=left(:,keep);
    energy=sum(abs(h).^2,1);
    C=zeros(c.N,c.U,nr);
    if any(keep)
        alpha=mean(energy(energy>0))*kappa;
        if all(alpha==0)
            C=repmat(pinv(h'),1,1,nr);
        else
            w=d./(d.^2+alpha);
            C=pagemtimes(left(:,1:k).*reshape(w,1,k,[]),right(:,1:k)');
        end
        norms=sqrt(sum(abs(C).^2,1));
        norms(norms==0)=1;
        C=C.*(reshape(sqrt(P/c.U),1,1,nr)./norms);
    end
    G=G+pagemtimes(h',C);
    commGain=commGain+weight(m)*reshape(sum(abs(pagemtimes(a',C)).^2,2),nr,1);
    S=a-(Q*(Q'*a))*grid;
    norms=sqrt(sum(abs(S).^2,1));
    active=norms>=1e-10;
    S(:,~active)=0;
    S(:,active)=S(:,active)./norms(active);
    L=L+h'*S;
    sensGain=sensGain+weight(m)*abs(a'*S).^2;
    if nargout>1
        beams(m).C=C; %#ok<AGROW>
        beams(m).S=S; %#ok<AGROW>
    end
end
power=abs(reshape(G,c.U^2,nr)).^2;
desired=power(1:c.U+1:end,:);
multi=max(0,reshape(sum(abs(G).^2,2),c.U,nr)-desired);
scale=c.P_ap*(1-grid(:));
den=reshape(multi+c.sigma_u2,c.U,nr,1) + ...
    reshape(abs(L).^2,c.U,1,nr).*reshape(scale,1,nr,1);
g.minSINR=reshape(min(desired./den,[],1),nr,nr);
g.objective=commGain+scale*sensGain;
g.grid=grid;
if nargout>1
    % Each column is one complete complex effective channel, rho varies fastest.
    effective=cat(2,repmat(G,1,1,nr),reshape(L(:,repelem(1:nr,nr)).* ...
        repmat(sqrt(scale.'),1,nr),c.U,1,[]));
    g.ber=reshape(qpsk_ber(effective,c.sigma_u2),nr,nr);
end
end
