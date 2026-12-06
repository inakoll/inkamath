# The owner's wave tank at 64x64, the anchor of the compiler's loops and
# sweep (DESIGN.md): 'inkamath --compile' of this file.
left(i) = mod(i-2,64)+1
right(i) = mod(i,64)+1
step(u,p,c)[i<=64,j<=64] = 2*u[i,j]-p[i,j]+c[i,j]^2*(u[left(i),j]+u[right(i),j]+u[i,left(j)]+u[i,right(j)]-4*u[i,j])
misfit(v,y) = sum_(i=1)^64 sum_(j=1)^64 (v[i,j]-y[i,j])^2/2
flatmisfit(v,y) = sum_(k=1)^4096 (v[floor((k-1)/64)+1,mod(k-1,64)+1]-y[floor((k-1)/64)+1,mod(k-1,64)+1])^2/2
speed[i<=64,j<=64] = 1/4
zero[i<=64,j<=64] = 0
forward(c=speed,u_n[i<=64,j<=64],p_n[i<=64,j<=64]) = {
    field_n = step(u_n,p_n,c)
}
nested(c=speed,y=zero,u_n[i<=64,j<=64],p_n[i<=64,j<=64]) = {
    objective_n = misfit(step(u_n,p_n,c),y)
}
sensitivity(c=speed,y=zero,u_n[i<=64,j<=64],p_n[i<=64,j<=64]) = {
    gradient_n = grad_(v=c) misfit(step(u_n,p_n,v),y)
}
flattened(c=speed,y=zero,u_n[i<=64,j<=64],p_n[i<=64,j<=64]) = {
    objective_n = flatmisfit(step(u_n,p_n,c),y)
}
flatsensitivity(c=speed,y=zero,u_n[i<=64,j<=64],p_n[i<=64,j<=64]) = {
    gradient_n = grad_(v=c) flatmisfit(step(u_n,p_n,v),y)
}
