function q=refine_peak(z,n,q,step)
% Newton refinement of |sum z_n exp(j*n*q)|^2 near the selected grid cell.
base=q;
for k=1:4
    w=z.*exp(1i*n*q);
    a=sum(w); b=sum(1i*n.*w);
    curvature=abs(b)^2-real(conj(a)*sum(n.^2.*w));
    if curvature>=0, break; end
    dq=real(conj(a)*b)/curvature;
    q=max(base-step,min(base+step,q-dq));
    if abs(dq)<1e-13, break; end
end
end
