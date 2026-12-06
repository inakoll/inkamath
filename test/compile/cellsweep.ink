# Reverse-mode grad through cell loops and long sums (DESIGN.md, next in
# line): under a grad by a point of several cells, or by several names, a
# definition by cells of more than 1000 cells and a sum or a product of more
# than 1000 terms loop as outside one, and the sweep runs the loop again
# counting down, scattering each adjoint into an array from 0.0 as
# 'a = a + c', in the order the interpreter sweeps the readers. Every number
# below is worked out apart from the interpreter and the compiler, by
# Python's fractions, and by its doubles and floats in the interpreter's
# order or the step's, and none is recorded.

X(t)[i<=1001] = mod(i + t, 4)/4
Xz(t)[i<=1001] = ~(mod(7*i + t, 1009)/1009)
W(t)[i<=1024] = mod(i + t, 4)/4
Z(t)[i<=1024] = ~(mod(i*(t + 2), 9)/9)

# 'pinch': what every cell or term shares is swept once, where the
# interpreter, which records it once (C323), sweeps it: v[1]*v[2], alike in
# every cell of lift, and the inner sum of 12, hoisted before the sum of
# 1001, each in the last iteration of its loop's sweep, 'if (k1_ == 0)'.
# Swept at each iteration instead, all 12 cells of g part from the
# interpreter's at Xz at five steps of six, and two at the sixth. Xz's 1001
# values are distinct, so that no two cells' products x[i]*(v[1]*v[2]) are
# one node (C323), which no loop could follow:
#
#     pinchx: 6 steps from 0, against exact values until 0 and inexact ones from there
#     pinchx.g: within 0
#
# At X, quarters, g_0 is [-15799/2048; 121005/4096; 34201/512; ...;
# 34201/512], its third cell on all equal.
lift(x, v)[i<=1001] = x[i]*(v[1]*v[2])
w12[j<=12] = j/8
pinch(w = w12, x_n[i<=1001]) = {
    g_n = grad_(v = w) sum_(k=1)^1001 (lift(x_n, v)[k] - sum_(j=1)^12 v[j]/12)^2/2
}
pinched = pinch(x_n = X(n))
pinchx = pinch(x_n = Xz(n))

# 'pinned': what every term shares is swept at its own place in the last
# iteration's body, not after it. v[3]*x_n[k] is made before the inner sum,
# so that the interpreter sweeps the first term's product after the sum,
# and adds it to g[3] last. Swept after the loop, the sum's part added
# last, g[3] parts at steps 0 and 2:
#
#     pinnedx: 6 steps from 0, against exact values until 0 and inexact ones from there
#     pinnedx.g: within 0
pinned(w = w12, x_n[i<=1001]) = {
    g_n = grad_(v = w) sum_(k=1)^1001 (v[3]*x_n[k] - sum_(j=1)^12 v[j]/12)^2/2
}
pinnedx = pinned(x_n = Xz(n))

# 'kinks', the departure accepted: where the interpreter merges equal
# nodes (C323), the loop, one body for every cell, sums each reader apart.
# At the clamp, damp's cells 1 and 2 both divide y[1] by 3, one node the
# interpreter sweeps once, (-(g_2 + g_1))/3, where the loop adds (-g_2)/3
# and (-g_1)/3. At Z the step's g_n[1] parts from the interpreter's at
# n = 1, 4 and 5 by 2.8e-17, 5.6e-17 and 2.8e-17, an ulp of the terms it
# sums, four of g_1[1]'s own, and every other cell within 0:
#
#     kinked: 6 steps from 0, against exact values until 0 and inexact ones from there
#     kinked.g: within 5.6e-17
damp(y)[i<=1024] = y[i] - y[max(i - 1, 1)]/3
energy(x) = sum_(i=1)^1024 x[i]^2/2
kinks(y_n[i<=1024]) = {
    g_n = grad_(w = y_n) energy(damp(w))
}
kinked = kinks(y_n = Z(n))

# 'blurs', merged by what nodes are: each y[i]/3 is one node, read by three
# cells, which the interpreter divides once, (g_(i+1) + g_i + g_(i-1))/3,
# where the loop divides each reader's term. So the step parts from the
# interpreter by an ulp, in 1255 of its 6144 cells at Z:
#
#     blurred: 6 steps from 0, against exact values until 0 and inexact ones from there
#     blurred.g: within 1.1e-16
#
# Written out, at 1000 cells, it merges as the interpreter does, within 0.
blur(y)[i<=1024] = y[mod(i - 2, 1024) + 1]/3 + y[i]/3 + y[mod(i, 1024) + 1]/3
blurs(y_n[i<=1024]) = {
    g_n = grad_(w = y_n) energy(blur(w))
}
blurred = blurs(y_n = Z(n))

# pinch9, merged by value: at ninths, x[i]*(v[1]*v[2]) is one node for
# every cell of one x, which the interpreter multiplies by x once, after
# summing its cells' adjoints, where the loop multiplies each. So g[1] and
# g[2] part from the interpreter's at every step, by 48 ulps of g[1]:
#
#     pinch9: 6 steps from 0, against exact values until 0 and inexact ones from there
#     pinch9.g: within 1.7e-13
#
# Written out, at 1000 terms, 2.5.0's sweep parts alike, 1.8e-13: no sweep
# fixed before the inputs are known can follow it.
X9(t)[i<=1001] = ~(mod(i + t, 9)/9)
pinch9 = pinch(x_n = X9(n))

# 'rods', in one dimension: the clamped stencil of cellloops.ink's rod by a
# conductivity of each cell, its sweep scattering into y's adjoint through
# the clamps' two tables, its readers in the interpreter's order, so that
# at the ends, where y[1] is read three times, the sum is the
# interpreter's; and by the conductivity, cell by cell. At W, quarters and
# eighths, every double exact, and at Z:
#
#     rod: 6 steps from 0, against exact values
#     rod.g: within 0
#     rod.h: within 0
#
# and rodz alike, from 'rodz: 6 steps from 0, against exact values until 0
# and inexact ones from there'.
diffuse(y, k)[i<=1024] = y[i] + k[i]*(y[max(i - 1, 1)] - 2*y[i] + y[min(i + 1, 1024)])
cond[i<=1024] = mod(i, 3)/8 + 1/8
rods(k = cond, y_n[i<=1024]) = {
    g_n = grad_(w = y_n) energy(diffuse(w, k))
    h_n = grad_(v = k) energy(diffuse(y_n, v))
}
rod = rods(y_n = W(n))
rodz = rods(y_n = Z(n))

# 'guarding', the split: h's 1000 cells, at the threshold, are written out,
# and so is their sweep, inside gd's under 'if (i1_ == 0)', some 2000
# lines, so that the step splits, its check guards.c holding '_step1_('.
# z's adjoint is added to by energy(z)'s loop in one part and by gd's, h's
# lines inside it, in another, and read in a later part: an addition not
# carried past the part that made it is lost, and g with it. At Z, in double and
# in float, Python's floats in the step's order 1.7 units at most:
#
#     guards: 6 steps from 0, against exact values until 0 and inexact ones from there
#     guards.g: within 0
#
#     guards: 6 steps from 0 in float, against exact values until 0 and inexact ones from there
#     guards.g: within ..., 1.7 units of a float
h(z)[i<=1000] = z[i]*z[i + 24]/3
gd(z)[i<=1024] = z[i] + h(z)[min(i, 1000)]
guard(z) = energy(gd(z)) + energy(z)
guarding(y_n[i<=1024]) = {
    g_n = grad_(z = y_n) guard(z)
}
guards = guarding(y_n = Z(n))

# The tank at 33x40, two indices of different extents so that a stride
# mistaken for the other's shows: 'sense33', the owner's sensitivity, grad
# by the speeds, and 'push33', grad by the field, whose adjoint the sweep
# scatters through the four wraps. sense33's header holds three arrays of
# [33][40], the step's cells, their adjoint and c's, and no loop of the
# misfit forward, nobody reading its value: under 10,000 bytes, as is
# push33's. At U33, eighths, every double exact; at V33, sevenths, the
# step's terms are the interpreter's, each reader's term added in the
# order the interpreter sweeps it: the two that each cell's own body adds
# to its adjoint, 2*u[i, j]'s and 4*u[i, j]'s, added as one would part 327
# to 365 cells of push33's 1320 from the interpreter's at each step:
#
#     sensed: 4 steps from 0, against exact values until 0 and inexact ones from there
#     sensed.gradient: within 0
#
# and pushed's, sensu's and pushu's alike, the last two 'against exact
# values'.
lt33(i) = mod(i - 2, 33) + 1
rt33(i) = mod(i, 33) + 1
lt40(j) = mod(j - 2, 40) + 1
rt40(j) = mod(j, 40) + 1
step33(u, p, c)[i<=33, j<=40] = 2*u[i, j] - p[i, j] + c[i, j]^2*(u[lt33(i), j] + u[rt33(i), j] + u[i, lt40(j)] + u[i, rt40(j)] - 4*u[i, j])
misfit33(v, y) = sum_(i=1)^33 sum_(j=1)^40 (v[i, j] - y[i, j])^2/2
speed33[i<=33, j<=40] = 1/4
zero33[i<=33, j<=40] = 0
sense33(c = speed33, y = zero33, u_n[i<=33, j<=40], p_n[i<=33, j<=40]) = {
    gradient_n = grad_(v = c) misfit33(step33(u_n, p_n, v), y)
}
push33(c = speed33, y = zero33, u_n[i<=33, j<=40], p_n[i<=33, j<=40]) = {
    gradient_n = grad_(w = u_n) misfit33(step33(w, p_n, c), y)
}
U33(t)[i<=33, j<=40] = mod(i + 3*j + t, 8)/8
V33(t)[i<=33, j<=40] = ~(mod(i*j + t, 7)/7)
sensu = sense33(u_n = U33(n), p_n = U33(n - 1))
pushu = push33(u_n = U33(n), p_n = U33(n - 1))
sensed = sense33(u_n = V33(n), p_n = V33(n - 1))
pushed = push33(u_n = V33(n), p_n = V33(n - 1))

# The owner's tank at full size, as benchmarks/wave2d_64x64.ink writes it:
# 'inkamath --compile' of that file writes sensitivity in under 10,000
# bytes and 200 lines, where it wrote 4,655,164 bytes in 114,926 lines, and
# flatsensitivity in under 50,000, where it was refused, "a sum or a
# product of more than 1000 terms under grad, for now"; each in under a
# second, where sensitivity took 46. forward, nested and flattened are
# written byte for byte as before. Checked for 2 steps at V64, within 0;
# each cell's adjoint has one reader, so that the gradients by rows and in
# one sum are equal, cell for cell.
left(i) = mod(i-2,64)+1
right(i) = mod(i,64)+1
step(u,p,c)[i<=64,j<=64] = 2*u[i,j]-p[i,j]+c[i,j]^2*(u[left(i),j]+u[right(i),j]+u[i,left(j)]+u[i,right(j)]-4*u[i,j])
misfit(v,y) = sum_(i=1)^64 sum_(j=1)^64 (v[i,j]-y[i,j])^2/2
flatmisfit(v,y) = sum_(k=1)^4096 (v[floor((k-1)/64)+1,mod(k-1,64)+1]-y[floor((k-1)/64)+1,mod(k-1,64)+1])^2/2
speed[i<=64,j<=64] = 1/4
zero[i<=64,j<=64] = 0
sensitivity(c=speed,y=zero,u_n[i<=64,j<=64],p_n[i<=64,j<=64]) = {
    gradient_n = grad_(v=c) misfit(step(u_n,p_n,v),y)
}
flatsensitivity(c=speed,y=zero,u_n[i<=64,j<=64],p_n[i<=64,j<=64]) = {
    gradient_n = grad_(v=c) flatmisfit(step(u_n,p_n,v),y)
}
V64(t)[i<=64, j<=64] = ~(mod(i*j + t, 7)/7)
tanksens = sensitivity(u_n = V64(n), p_n = V64(n - 1))
tankflatsens = flatsensitivity(u_n = V64(n), p_n = V64(n - 1))

# What stays refused under grad, each named by 'inkamath --compile' of a
# file of
#
#     a_n = grad_(t = x_n) sum_(k=1)^1001 t/k
#     b_n = grad_(w = y_n) sum_(k=1)^1001 w[k]^k
#     c_n = grad_(w = y_n) grad_(t = x_n) sum_(k=1)^1001 t*w[k]
#     d_n = grad_(w = y_n) max_(k=1)^1001 w[k]
#     e_n = grad_(w = y_n) sum_(k=1)^1001 grad_(t = x_n) t*w[k]
#     f_n = grad_(w = y_n) [1, 1]*sum_(k=1)^1001 [w[k]; 1]/k
#
# with y_n of 1100 cells: a by a single value, forward mode, which does not
# loop; b where the loop gives way, in its words; c a derivative of a
# derivative, forward over forward; d a reduction and f a sum of matrices,
# as outside a grad; e a grad in the loop's body:
#
#     cannot compile a: a sum or a product of more than 1000 terms under grad by t, a single value, for now
#     cannot compile b: a sum or a product of more than 1000 terms whose term reads k in an exponent, for now
#     cannot compile c: a sum or a product of more than 1000 terms under a derivative of a derivative, for now
#     cannot compile d: the maximum has more than 1000 terms
#     cannot compile e: a sum or a product of more than 1000 terms whose term reads a derivative, for now
#     cannot compile f: a sum or a product of more than 1000 terms whose terms are 2x1 matrices, for now
