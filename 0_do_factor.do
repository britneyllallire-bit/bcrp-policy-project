/*==============================================================================
Proyecto:				Taller Stata 2026
Autor:					Claudia Alvarado (claudia.alvarado@bcrp.gob.pe)
Institución: 			Banco Central de Reserva del Perú
--------------------------------------------------------------------------------
Fecha de creación: 		Febrero 2026
Fuente:					Enaho
Producto:				Gráfico
==============================================================================*/

cls 
clear all 

*******************
**# 0) Preliminares
*******************

*** Ruta del taller
	global root "E:\Users\2747\OneDrive - BCRP\DPSR_Personal\Pedidos\2026\2_Curso_verano\Taller_Stata_2026"
	
*** ENAHO
	global sumaria "${root}\Datasets\raw\Enaho\Módulo 34 - Sumaria"
	
*** Directorio
	global output "${root}\Output"

**************
**# 1) Sumaria
**************

use "${sumaria}\sumaria-2024.dta", clear

sum inghog1d, d // p50
sum gashog2d, d // p1

keep if inghog1d < 30000
keep if gashog2d < 3500

twoway scatter inghog1d gashog2d, ///
    mcolor(blue) ///
    msize(small) ///
	xtitle("Gasto bruto") ///
    ytitle("Ingreso bruto") ///
    title("Muestra sin ponderar") ///
    name(g1, replace)
			
twoway scatter inghog1d gashog2d [w=factor07], ///
    msymbol(O) ///
    mcolor(blue) ///
	xtitle("Gasto bruto") ///
    ytitle("Ingreso bruto") ///
    title("Muestra ponderada") ///
    name(g2, replace)
	
graph combine g1 g2, col(2)
graph export "${output}\0_factor.png", ///
    replace width(2000)