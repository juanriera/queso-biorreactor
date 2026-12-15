# Simulación ilustrativa de la postacidificación (apéndice A, figura fig-simulacion-postacidificacion).
# Modelo: crecimiento logístico con limitación por lactosa (Monod) e inhibición por ácido,
# producción de ácido según Luedeking-Piret y consumo de lactosa.
# Los factores de inhibición se limitan a valores no negativos.
# Ejecutar desde la carpeta raíz del proyecto: python scripts/simulacion_postacidificacion.py
# Requiere numpy, scipy y matplotlib.

import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from scipy.integrate import solve_ivp
mu, Xm, alpha, beta = 0.9, 1.0, 1.0, 0.08
PX, PP, KS, Y = 0.6, 2.0, 0.05, 1.05
ts, gs = 8.0, 0.5
def f(t,y):
    X,P,S = y
    g = 1.0 if t<ts else gs
    fx = max(0.0,1-P/PX); fp = max(0.0,1-P/PP)
    m = max(S,0)/(KS+max(S,0))
    dX = mu*X*(1-X/Xm)*fx*m
    dP = (alpha*dX + beta*X)*m*fp*g
    return [dX, dP, -dP/Y]

t=np.linspace(0,240,4801)
A=solve_ivp(f,(0,240),[0.01,0,1.15],t_eval=t,max_step=0.05).y
B=solve_ivp(f,(0,240),[0.01,0,3.0],t_eval=t,max_step=0.05).y
plt.rcParams.update({"font.family":"DejaVu Sans","font.size":10})
fig,ax=plt.subplots(1,2,figsize=(10,4.2))
m=t<=48
a=ax[0]
a.plot(t[m],B[0][m],color="0.45",lw=2,label="Biomasa, X")
a.plot(t[m],B[1][m],color="#1f5fa8",lw=2,label="Ácido láctico, P")
a.axvline(ts,color="#b23a2a",ls="--",lw=1); a.text(ts+0.8,0.05,"salado",color="#b23a2a",fontsize=9)
a.set_xlabel("Tiempo (h)"); a.set_ylabel("Concentración (unidades arbitrarias)")
a.set_title("(a) El crecimiento se detiene; la fermentación sigue",fontsize=10)
a.set_ylim(0,1.4); a.legend(loc="center right",frameon=True); a.grid(True,color="0.9")
b=ax[1]; d=t/24
target=A[1][-1]
b.plot(d,A[1],color="#2e7d32",lw=2,label="Cuajada con lactosa ajustada")
b.plot(d,B[1],color="#1f5fa8",lw=2,label="Cuajada con exceso de lactosa")
b.axhline(target,color="0.3",ls=":",lw=1.2); b.text(4.0,target-0.1,"ácido correspondiente al pH buscado",fontsize=8.5,color="0.3")
b.axvline(ts/24,color="#b23a2a",ls="--",lw=1); b.text(ts/24+0.1,0.15,"salado",color="#b23a2a",fontsize=9)
b.fill_between(d,target,B[1],where=B[1]>target,color="#1f5fa8",alpha=0.12)
b.text(6.3,1.38,"postacidificación",color="#1f5fa8",fontsize=9)
b.set_xlabel("Tiempo (días)"); b.set_ylabel("Ácido láctico, P (unidades arbitrarias)")
b.set_title("(b) El pH final lo fija la lactosa, no la sal",fontsize=10)
b.set_ylim(0,2.1); b.legend(loc="lower right",frameon=True); b.grid(True,color="0.9")
for x in ax:
    for s in x.spines.values(): s.set_color("0.3")
fig.tight_layout()
fig.savefig("imagenes/890/simulacion_postacidificacion.png", dpi=200)
