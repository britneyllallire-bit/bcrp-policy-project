/*==============================================================================
Proyecto:				Taller Stata 2026
Autor:					Claudia Alvarado (claudia.alvarado@bcrp.gob.pe)
Institución: 			Banco Central de Reserva del Perú
--------------------------------------------------------------------------------
Fecha de creación: 		Febrero 2026
Fuente:					Enaho
Producto:				.dta, Gráfico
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
	global deflactorT "${sumaria}\Gasto${yfin}\\Bases\deflactores_base${yfin}_new.dta"
	global deflactorE "${sumaria}\Gasto${yfin}\\Bases\despacial_ldnew.dta"
	
*** Directorio
	global output "${root}\Output"
	global dataset "${root}\Datasets\final"
	global aux "${root}\Auxiliares"
	
*** Periodos de análisis
	global ystart = 2007
	global yfin = 2024
	
*** Paquetes 
	ssc install mpi, replace
	
***********
**# 1) BBDD
***********

*do "${aux}/manejo_bd_multi"

*********************
**# 2) Incidencia NBI
*********************

**## G1: Incidencia de privaciones según dimensiones (definidas por INEI)

	*** Incidencia de indicadores en 2007, 2019, 2020 y 2024
		use "${dataset}/bd_ipm.dta", clear		
		collapse (mean) nbi* [iw=facpob], by(aniorec)
		keep if inlist(aniorec,${ystart},2019,2020,${yfin})
		desc
		xpose, clear

	*** Formato a los datos
		rename (v1 v2 v3 v4) (a${ystart} a2019 a2020 a${yfin})
		drop in 1
		gen id = _n
		foreach num of numlist $ystart 2019 2020 $yfin { 
			replace a`num' = a`num'*100		
		}
		
	*** Dimensiones
		gen dim = _n
		lab define dim 1 "Vivienda adecuada" 2 "Vivienda sin hacinamiento" 3 "Vivienda con servicios higiénicos" 4 "Asistencia escolar" 5 "Dependencia económica" 
		lab values dim dim		

	*** Gráfico
		#delimit;
		graph dot a${ystart} a2019 a2020 a${yfin}, over(dim, label(angle(vertical)) gap(*4)) 
									 linetype(line) lines(lwidth(none))
									 nofill 
									 ylabel(0(2)10) vertical
									 marker(1, msymbol(T) mcolor("`r(p3)'"))
									 marker(2, msymbol(D) mcolor("`r(p2)'"))
									 marker(3, msymbol(O) mcolor("`r(p1)'"))
									 legend(lab(1 "${ystart}") lab(2 "2019") lab(3 "2020") lab(4 "${yfin}") col(1) pos(11) ring(0))
									 scheme(modern);
		#delimit cr
		graph export "${output}\3a_incidencia_nbi.png", ///
			replace width(2000)	
			
**## G2: Incidencia de privaciones según dimensiones (definidas por INEI), por ámbito

	*** Incidencia de indicadores en 2007, 2019, 2020 y 2024
		use "${dataset}/bd_ipm.dta", clear		
		collapse (mean) nbi* [iw=facpob], by(aniorec area)
		keep if inlist(aniorec,${ystart},2019,2020,${yfin})
		desc
		xpose, clear
	
	*** Formato a los datos
		rename (v1 v2 v3 v4 v5 v6 v7 v8) (a${ystart}_ur a${ystart}_ru a2019_ur a2019_ru a2020_ur a2020_ru a${yfin}_ur a${yfin}_ru)
		drop in 1/2
		gen id = _n
		foreach num of numlist $ystart 2019 2020 $yfin { 
			replace a`num'_ur = a`num'_ur*100
			replace a`num'_ru = a`num'_ru*100
		}

	*** Dimensiones
		gen dim = _n
		lab define dim 1 "Vivienda adecuada" 2 "Vivienda sin hacinamiento" 3 "Vivienda con servicios higiénicos" 4 "Asistencia escolar" 5 "Dependencia económica" 
		lab values dim dim		
		
	*** Gráfico		
		preserve
			keep *_ur dim
			#delimit;
			graph dot a${ystart} a2019 a2020 a${yfin}, over(dim, label(angle(vertical)) gap(*4)) 
										 linetype(line) lines(lwidth(none))
										 nofill 
										 ylabel(0(2)10) vertical
										 marker(1, msymbol(T) mcolor("`r(p3)'"))
										 marker(2, msymbol(D) mcolor("`r(p2)'"))
										 marker(3, msymbol(O) mcolor("`r(p1)'"))
										 legend(lab(1 "${ystart}") lab(2 "2019") lab(3 "2020") lab(4 "${yfin}") col(1) pos(11) ring(0))
										 title("Urbano") 
										 scheme(modern)
										 name(g1, replace);
			#delimit cr
		restore
		
		preserve
			keep *_ru dim 
			#delimit;
			graph dot a${ystart} a2019 a2020 a${yfin}, over(dim, label(angle(vertical)) gap(*4)) 
										 linetype(line) lines(lwidth(none))
										 nofill 
										 ylabel(0(2)10) vertical
										 marker(1, msymbol(T) mcolor("`r(p3)'"))
										 marker(2, msymbol(D) mcolor("`r(p2)'"))
										 marker(3, msymbol(O) mcolor("`r(p1)'"))
										 legend(lab(1 "${ystart}") lab(2 "2019") lab(3 "2020") lab(4 "${yfin}") col(1) pos(11) ring(0))
										 title("Rural")
										 scheme(modern)
										 name(g2, replace);
			#delimit cr
		restore
		
		graph combine g1 g2, col(2)
		graph export "${output}\3b_incidencia_nbi_areas.png" , ///
			replace width(2000)
			
***********************
**# 3) Incidencia IPM-P
***********************

**## G1: Incidencia de privaciones según dimensiones

	*** Incidencia de indicadores en 2007, 2019, 2020 y 2024
		use "${dataset}/bd_ipm.dta", clear		
		collapse (mean) sin_seguro - desempleo [iw=facpob], by(aniorec)
		keep if inlist(aniorec,${ystart},2019,2020,${yfin})
		desc
		xpose, clear
	
	*** Formato a los datos
		rename (v1 v2 v3 v4) (a${ystart} a2019 a2020 a${yfin})
		drop in 1
		gen id = _n
		foreach num of numlist $ystart 2019 2020 $yfin { 
			replace a`num' = a`num'*100		
		}

	*** Dimensiones
		gen dim = .
		replace dim = 1 if id<=2
		replace dim = 2 if id==3 | id==4
		replace dim = 3 if id==5 | id==6 | id==7
		replace dim = 4 if id==8 | id==9 | id==10
		replace dim = 5 if id==11 | id==12 | id==13
		replace dim = 6 if id==14 | id==15 | id==16
		lab define dim 1 "Salud" 2 "Educación" 3 "Servicios básicos" 4 "Entorno físico" 5 "Participación Social" 6 "Participación económica"
		lab values dim dim

	*** Indicadores
		gen indicador = _n
		lab define indicador 1 "Seguro de salud" 2 "Atención en salud" 3 "Logro educativo" 4 "Abandono escolar" ///
							 5 "Agua" 6 "Electricidad" 7 "Desague" 8 "Energía para cocinar" 9 "Materiales de la vivienda" ///
							 10 "Hacinamiento" 11 "Telecomunicaciones" 12 "Corrupción" 13 "Delincuencia" 14 "Participación en el mercado" ///
							 15 "Empleo decente" 16 "Desempleo"
		lab values indicador indicador		
		
	*** Gráfico
		#delimit;
		graph dot a${ystart} a2019 a2020 a${yfin}, over(indicador, label(angle(vertical)) gap(*4)) 
									 over(dim, relabel(3 `""Servicios" "básicos""' 4 `""Entorno" "físico""' 5 `""Participación" "social""' 6 `""Participación" "económica""') gap(*1)) 
									 linetype(line) lines(lwidth(none))
									 nofill 
									 ylabel(0(10)80) vertical
									 marker(1, msymbol(T) mcolor("`r(p3)'"))
									 marker(2, msymbol(D) mcolor("`r(p2)'"))
									 marker(3, msymbol(O) mcolor("`r(p1)'"))
									 legend(lab(1 "${ystart}") lab(2 "2019") lab(3 "2020") lab(4 "${yfin}") col(1) pos(11) ring(0))
									 scheme(modern);
		#delimit cr
		graph export "${output}\3c_incidencia_ipmp.png", ///
			replace width(2000)
		
**## G2: Incidencia de privaciones según dimensiones, por ámbito

	*** Incidencia de indicadores en 2007, 2019, 2020 y 2024
		use "${dataset}/bd_ipm.dta", clear		
		collapse (mean) sin_seguro - desempleo [iw=facpob], by(aniorec area)
		keep if inlist(aniorec,${ystart},2019,2020,${yfin})
		desc
		xpose, clear
	
	*** Formato a los datos
		rename (v1 v2 v3 v4 v5 v6 v7 v8) (a${ystart}_ur a${ystart}_ru a2019_ur a2019_ru a2020_ur a2020_ru a${yfin}_ur a${yfin}_ru)
		drop in 1/2
		gen id = _n
		foreach num of numlist $ystart 2019 2020 $yfin { 
			replace a`num'_ur = a`num'_ur*100
			replace a`num'_ru = a`num'_ru*100
		}

	*** Dimensiones
		gen dim = .
		replace dim = 1 if id<=2
		replace dim = 2 if id==3 | id==4
		replace dim = 3 if id==5 | id==6 | id==7
		replace dim = 4 if id==8 | id==9 | id==10
		replace dim = 5 if id==11 | id==12 | id==13
		replace dim = 6 if id==14 | id==15 | id==16
		lab define dim 1 "Salud" 2 "Educación" 3 "Servicios básicos" 4 "Entorno físico" 5 "Participación Social" 6 "Participación económica"
		lab values dim dim

	*** Indicadores
		gen indicador = _n
		lab define indicador 1 "Seguro de salud" 2 "Atención en salud" 3 "Logro educativo" 4 "Abandono escolar" ///
							 5 "Agua" 6 "Electricidad" 7 "Desague" 8 "Energía para cocinar" 9 "Materiales de la vivienda" ///
							 10 "Hacinamiento" 11 "Telecomunicaciones" 12 "Corrupción" 13 "Delincuencia" 14 "Participación en el mercado" ///
							 15 "Empleo decente" 16 "Desempleo"
		lab values indicador indicador		
		
	*** Gráfico		
		preserve
			keep *_ur dim indicador
			#delimit;
			graph dot a${ystart} a2019 a2020 a${yfin}, over(indicador, label(angle(vertical)) gap(*4)) 
										 over(dim, relabel(3 `""Servicios" "básicos""' 4 `""Entorno" "físico""' 5 `""Participación" "social""' 6 `""Participación" "económica""') label(angle(vertical)) gap(*1)) 
										 linetype(line) lines(lwidth(none))
										 nofill 
										 ylabel(0(10)80) vertical
										 marker(1, msymbol(T) mcolor("`r(p3)'"))
										 marker(2, msymbol(D) mcolor("`r(p2)'"))
										 marker(3, msymbol(O) mcolor("`r(p1)'"))
										 legend(lab(1 "${ystart}") lab(2 "2019") lab(3 "2020") lab(4 "${yfin}") col(1) pos(11) ring(0))
										 title("Urbano") 
										 scheme(modern)
										 name(g1, replace);
			#delimit cr
		restore
		
		preserve
			keep *_ru dim indicador
			#delimit;
			graph dot a${ystart} a2019 a2020 a${yfin}, over(indicador, label(angle(vertical)) gap(*4)) 
										 over(dim, relabel(3 `""Servicios" "básicos""' 4 `""Entorno" "físico""' 5 `""Participación" "social""' 6 `""Participación" "económica""') label(angle(vertical)) gap(*1)) 
										 linetype(line) lines(lwidth(none))
										 nofill 
										 ylabel(0(10)80) vertical
										 marker(1, msymbol(T) mcolor("`r(p3)'"))
										 marker(2, msymbol(D) mcolor("`r(p2)'"))
										 marker(3, msymbol(O) mcolor("`r(p1)'"))
										 legend(lab(1 "${ystart}") lab(2 "2019") lab(3 "2020") lab(4 "${yfin}") col(1) pos(11) ring(0))
										 title("Rural")
										 scheme(modern)
										 name(g2, replace);
			#delimit cr
		restore
		
		graph combine g1 g2, col(2)
		graph export "${output}\3d_incidencia_ipmp_areas.png" , ///
			replace width(2000)

*************************
**# 3) Generación IPM NBI
*************************

use "${dataset}/bd_ipm.dta", clear		
svyset [pweight=facpob], psu(conglome) strata(estrato)

**## 1. Selección de los indicadores

	global indic nbi1 nbi2 nbi3 nbi4 nbi5

**## 2. Matriz de privación: Tasas de incidencia no censuradas

	svy: mean $indic

**## 3. Matriz de privación ponderada: Seleccionar los pesos de los indicadores

*** Recordar que la suma de pesos DEBE ser igual a 1 o 100% 
	foreach var in $indic {	
		gen	w_`var' = 1/5
		lab var w_`var' "Peso `var'"
	}

*** Multiplicamos la matriz de privaciones por los pesos de cada indicador 
	foreach var of global indic {
		gen	g0_w_`var' = `var' * w_`var'
		lab var g0_w_`var' "Matriz de privacion Ponderada de `var'"
	}
	
**## 4. Vector de conteo de privaciones

*** Genera el vector de puntajes individuales ponderados, 'c' 
	egen	c_vector = rowtotal(g0_w_*)
	lab var c_vector "Vector de conteo"
		
	svy: tab c_vector
	
*** Identifica la pobreza para diferentes puntos de corte (i.e. diferentes k) 
	forvalue k = 1(1)100 {
		gen	mdp_`k' = (c_vector >= `k'/100)
		lab var mdp_`k' "Identificacion de la pobreza con k=`k'%"
	}
	
	svy: tab mdp_1 if anio==${yfin}
	svy: tab mdp_19 if anio==${yfin}
	svy: tab mdp_21 if anio==${yfin}
	
**## 5. Agregación: Vector de conteo censurado

*** Genera el vector de conteo censurado de las privaciones ponderadas individuales, 'c(k)', el score de cero si la persona no es privada 
	forvalue k = 1(1)100 {
		gen	cens_c_vector_`k' = c_vector
		replace cens_c_vector_`k' = 0 if mdp_`k'==0 
	}
	
**## 6. Agregación final: Calculamos IPM, H, A para diferentes puntos de corte (k)

svy: mean cens_c_vector_* if anio==${yfin} // IPM para los posibles puntos de corte
svy: mean cens_c_vector_20 cens_c_vector_21 if anio==${yfin} // IPM para puntos de corte especificos (uno o mas)

svy: mean mdp_* if anio==${yfin} // H para todos los posibles puntos de corte
svy: mean mdp_20  mdp_21 if anio==${yfin} // H para cortes k específicos (uno o más)

foreach k in 20 21 { // A para cortes k específicos (uno o más)
	svy, subpop(mdp_`k'): mean cens_c_vector_`k' if anio==${yfin} // A // Contemplando solo a la poblacion que está en situación de pobreza
}	
	
**## Resultados

	*** Considerando que k=1/5 (criterio INEI) 
		svy: mean pobre_nbi mdp_20, over(anio)
	
	*** IPM: NBI
		svy: mean cens_c_vector_20, over(anio)
		
		*** Comando mpi
			mpi d1(nbi1) ///
				d2(nbi2) ///
				d3(nbi3) ///
				d4(nbi4) ///
				d5(nbi5) ///
				, cutoff(0.2) by(aniorec) svy nosummary nodecomposition
				
		*** Exportamos resultados
		putexcel set "${output}/Output.xlsx", sheet("3_IPM_NBI") modify
		putexcel A1 = matrix(e(by_mpi)), names
	
*******************************************************************
**# 4) EJERCICIO: Generación IPM IPM-P (Castillo y Huarancca, 2022)
*******************************************************************

use "${dataset}/bd_ipm.dta", clear		
svyset [pweight=facpob], psu(conglome) strata(estrato)

**## 1. Selección de los indicadores

	global indic sin_seguro sin_acceso atraso abandono sin_agua sin_elec sin_desague sin_cocina inadecuado hacinamiento sin_telecom corrupcion delincuencia participa no_decente desempleo 
	
	global d1 sin_seguro sin_acceso
	global d2 atraso abandono
	global d3 sin_agua sin_elec sin_desague
	global d4 sin_cocina inadecuado hacinamiento
	global d5 sin_telecom corrupcion delincuencia
	global d6 participa no_decente desempleo

**## 2. Matriz de privación: Tasas de incidencia no censuradas

	svy: mean $indic

**## 3. Matriz de privación ponderada: Seleccionar los pesos de los indicadores

*** Recordar que la suma de pesos DEBE ser igual a 1 o 100% 
	foreach var in $d1 $d2 {	
		gen	w_`var' = 1/12
		lab var w_`var' "Peso `var'"
	}
	
	foreach var in $d3 $d4 $d5 $d6 {	
		gen	w_`var' = 1/18
		lab var w_`var' "Peso `var'"
	}

*** Multiplicamos la matriz de privaciones por los pesos de cada indicador 
	foreach var of global indic {
		gen	g0_w_`var' = `var' * w_`var'
		lab var g0_w_`var' "Matriz de privacion Ponderada de `var'"
	}
	
**## 4. Vector de conteo de privaciones

*** Genera el vector de puntajes individuales ponderados, 'c' 
	egen	c_vector = rowtotal(g0_w_*)
	lab var c_vector "Vector de conteo"
		
	svy: tab c_vector
	
*** Identifica la pobreza para diferentes puntos de corte (i.e. diferentes k) 
	forvalue k = 1(1)100 {
		gen	mdp_`k' = (c_vector >= `k'/100)
		lab var mdp_`k' "Identificacion de la pobreza con k=`k'%"
	}
	
	svy: tab mdp_6 if anio==${yfin}
	svy: tab mdp_17 if anio==${yfin}
	
**## 5. Agregación: Vector de conteo censurado

*** Genera el vector de conteo censurado de las privaciones ponderadas individuales, 'c(k)', el score de cero si la persona no es privada 
	forvalue k = 1(1)100 {
		gen	cens_c_vector_`k' = c_vector
		replace cens_c_vector_`k' = 0 if mdp_`k'==0 
	}
	
**## 6. Agregación final: Calculamos IPM, H, A para diferentes puntos de corte (k)

svy: mean cens_c_vector_* if anio==${yfin} // IPM para los posibles puntos de corte
svy: mean cens_c_vector_20 cens_c_vector_21 if anio==${yfin} // IPM para puntos de corte especificos (uno o mas)

svy: mean mdp_* if anio==${yfin} // H para todos los posibles puntos de corte
svy: mean mdp_20  mdp_21 if anio==${yfin} // H para cortes k específicos (uno o más)

foreach k in 20 21 { // A para cortes k específicos (uno o más)
	svy, subpop(mdp_`k'): mean cens_c_vector_`k' if anio==${yfin} // A // Contemplando solo a la poblacion que está en situación de pobreza
}	
	
**## Resultados

	*** Considerando que k=1/6 (criterio Castillo y Huarancca, 2022) 
		svy: mean mdp_17 cens_c_vector_17, over(anio)  // H y MPI
		
		*** Comando mpi
			mpi d1(sin_seguro sin_acceso) ///
				d2(atraso abandono) ///
				d3(sin_agua sin_elec sin_desague) ///
				d4(sin_cocina inadecuado hacinamiento) ///
				d5(sin_telecom corrupcion delincuencia) ///
				d6(participa no_decente desempleo) ///
				, cutoff(0.17) by(aniorec) svy nosummary nodecomposition
				
		*** Exportamos resultados
		putexcel set "${output}/Output.xlsx", sheet("3_IPM-P") modify
		putexcel A1 = matrix(e(by_mpi)), names
