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
	global ystart = 2004
	global yfin = 2024
	
*** Paquetes 
	net install scheme-modern, from("https://raw.githubusercontent.com/mdroste/stata-scheme-modern/master/") // no es necesaria su instalación, solo formato
	do "${aux}\dasp_install" // Distributive Analysis Stata Package
	ssc install adecomp // Adicional, para descomposición

*******************************
**# 1) Creación de BBDD Sumaria
*******************************

*** Se cargan bases de Módulo 34
	use "${sumaria}\\sumaria-2004.dta", clear
	gen aniorec = 2004
	forval year = 2005/$yfin {
		cap append using "${sumaria}\\sumaria-`year'.dta"
		replace aniorec = `year' if aniorec==.
	} 

*** Se genera variable id para año
	order aniorec, first

**## Variables

	*** Departamentos
		destring ubigeo, g(region)
		gen regions = floor(region/10000)   
		#delimit;
		label define regions 
		1	"Amazonas"	2	"Áncash"	3	"Apurímac"	
		4	"Arequipa"	5	"Ayacucho"	6	"Cajamarca"	
		7	"Callao"	8	"Cusco"	9	"Huancavelica"	
		10	"Huánuco"	11	"Ica"	12	"Junín"	
		13	"La Libertad"	14	"Lambayeque"	15	"Lima"	
		16	"Loreto"  17	"Madre de Dios"	18	"Moquegua"	
		19	"Pasco"	20	"Piura"	21	"Puno"	
		22	"San Martín"	23	"Tacna"	24	"Tumbes"	
		25	"Ucayali";
		#delimit cr
		label values regions regions

		gen dpto = regions
		replace dpto= 15 if dpto==7 // Nivel departamental
		
	*** Deflactor espacial, variables necesarias
	
		*** Área geográfica
			gen area=.
			replace area=1 if (estrato>=1 & estrato<=5)
			replace area=2 if (estrato>=6 & estrato<=8)
			label define area 1 "Urbano" 2 "Rural"
			label values area area
			lab var area "Área geográfica"

		*** Dominios para aplicar deflactores espaciales
			gen     dominioA=1 if dominio==1 & area==1
			replace dominioA=2 if dominio==1 & area==2
			replace dominioA=3 if dominio==2 & area==1
			replace dominioA=4 if dominio==2 & area==2
			replace dominioA=5 if dominio==3 & area==1
			replace dominioA=6 if dominio==3 & area==2
			replace dominioA=7 if dominio==4 & area==1
			replace dominioA=8 if dominio==4 & area==2
			replace dominioA=9 if dominio==5 & area==1
			replace dominioA=10 if dominio==5 & area==2
			replace dominioA=11 if dominio==6 & area==1
			replace dominioA=12 if dominio==6 & area==2
			replace dominioA=13 if dominio==7 & area==1
			replace dominioA=14 if dominio==7 & area==2
			replace dominioA=15 if dominio==7 & (dpto==16 | dpto==17 | dpto==25) & area==1
			replace dominioA=16 if dominio==7 & (dpto==16 | dpto==17 | dpto==25) & area==2
			replace dominioA=17 if dominio==8 & area==1
			replace dominioA=17 if dominio==8 & area==2

			#delimit; 
			label define dominioA 
			1 "Costa norte urbana" 2 "Costa norte rural" 3 "Costa centro urbana" 4 "Costa centro rural" 
			5 "Costa sur urbana" 6 "Costa sur rural"7 "Sierra norte urbana"8 "Sierra norte rural"
			9 "Sierra centro urbana" 10 "Sierra centro rural" 11 "Sierra sur urbana" 12 "Sierra sur rural" 
			13 "Selva alta urbana" 14 "Selva alta rural" 15 "Selva baja urbana" 16 "Selva baja rural" 
			17"Lima Metropolitana";
			#delimit cr
			lab val dominioA dominioA 
			lab var dominioA "Dominio por latitud, área y región natural"
		
		*** Dominios para INEI
			gen dominioB = 1 if inlist(dominioA, 1, 3, 5)
			replace dominioB = 2 if inlist(dominioA, 2, 4, 6)
			replace dominioB = 3 if inlist(dominioA, 7, 9, 11)
			replace dominioB = 4 if inlist(dominioA, 8, 10, 12)
			replace dominioB = 5 if inlist(dominioA, 13, 15)
			replace dominioB = 6 if inlist(dominioA, 14, 16)
			replace dominioB = 7 if dominioA == 17
			
			#delimit; 
			label define dominioB 
			1 "Costa urbana" 2 "Costa rural" 3 "Sierra urbana" 4 "Sierra rural"
			5 "Selva urbana" 6 "Selva rural" 
			7"Lima Metropolitana";
			#delimit cr
			lab val dominioB dominioB 
			lab var dominioB "Dominio por área y región natural"
			
			gen dominioC = 1 if inlist(dominioB,1,2,7)
			replace dominioC = 2 if inlist(dominioB, 3,4)
			replace dominioC = 3 if inlist(dominioB,5,6)

			#delimit; 
			label define dominioC 
			1 "Costa" 2 "Sierra" 3 "Selva";
			#delimit cr
			lab val dominioC dominioC 
			lab var dominioC "Región natural"

**## Guardamos la BD
	compress
	save "${dataset}/bd_sumaria.dta", replace	
	
*************************
**# 2) Seteo BBDD Sumaria
*************************	

use "${dataset}/bd_sumaria.dta", clear	

*** Factor de expansión por persona
	gen factornd07 = round(factor07*mieperho,1)		

*** Deflactor temporal
	merge m:1 aniorec dpto using "${deflactorT}", keep(master match) nogen	
	  
*** Dominios geográficos / deflactor espacial
	cap drop ld
	merge m:1 dominioA using "${deflactorE}", keep(master match) nogen 

***************************
**# 3) Cálculo de variables
***************************		
	
*** Variables nominales per cápita   
	gen ingpc  = inghog1d/(mieperho)
	gen gaspc  = gashog2d/(mieperho)

	gen ingpcm = inghog1d/(mieperho*12)
	gen gaspcm = gashog2d/(mieperho*12)

	gen tranpupcm = ingtpuhd/(mieperho*12)
	egen bonopcm   = rowtotal(ingtpu06 ingtpu07 ingtpu08 ingtpu09 ingtpu14 ingtpu15)
		replace bonopcm = bonopcm/(mieperho*12)
	egen progsolpcm = rowtotal(ingtpu01 ingtpu03 ingtpu13)
		replace progsolpcm = progsolpcm/(mieperho*12)

	label var ingpc "Ingreso bruto anual per cápita"
	label var gaspc "Gasto total bruto anual per cápita"
	label var ingpcm "Ingreso bruto mensual per cápita"
	label var gaspcm "Gasto total bruto anual per cápita"
	label var tranpupcm "Transferencias públicas mensual per cápita"
	label var bonopcm "Bonos mensuales per cápita"
	label var progsolpcm "Programas sociales per cápita"	

*** Variables de gasto e ingreso real
	do "$aux/Aux_INEI_Ingresos_Gastos"
	
	gen ingpcm_real = ingpcm/(i00*ld)
	label var ingpcm_real "Ingreso bruto mensual real per cápita"
	
	*** Deciles de ingreso
		foreach year of numlist $ystart / $yfin {
			xtile decil_`year' = ingpc [w=factornd07] if aniorec == `year', nq(10)
		} 
		egen decil = rowtotal(decil_*)
		drop decil_*

	*** Percentiles de ingreso
		foreach year of numlist $ystart / $yfin {
			xtile pctil_`year' = ingpc [w=factornd07] if aniorec == `year', nq(100)
		}    
		egen pctil = rowtotal(pctil_*)
		drop pctil_*	
		
**************************
**# 4) Medidas Desigualdad
**************************

svyset conglome [pweight=factornd07], strata(estrato) 
set scheme modern 	

**## G1: Distribución ingresos
	gen logingpcm_real = log(ingpcm_real)
	
	local yant = $yfin - 1
	preserve
		keep if inlist(aniorec, ${ystart}, 2019, 2020, `yant', $yfin)
		#delimit;
		cdensity logingpcm_real , hgroup(aniorec) popb(1) min(0) max(12)
		ytitle("") xtitle("Logaritmo del ingreso", size(3.5)) title("")
		legend(pos(6) row(1) size(3.5));
		#delimit cr
	restore	
	graph export "${output}\1a_dist_ingresos.png", ///
		replace width(2000)
				
**## G2: Curva de Lorenz: 2024
	preserve
		keep if inlist(aniorec, $ystart , 2019, $yfin)
		#delimit; 
		clorenz ingpcm_real, hweight(factornd07) hgroup(aniorec)
		xtitle("Percentil acumulado de ingresos", size(3.5)) title("")
		ytitle("Participación acumulada en ingreso total", size(3.5))
		legend(lab(1 "45°") lab(2 "Total") lab(3 "$ystart") lab(4 "2019") lab(5 "$yfin")
		pos(6) row(1) size(3.5))
		scheme(modern);	
		#delimit cr 
	restore				
	graph export "${output}\1b_curva_lorenz.png", ///
		replace width(2000)

**## G3: Coeficiente de Gini
	igini ingpcm_real, hgroup(aniorec)

	matrix define Gini = e(est)
	matrix colnames Gini = Gini
	matrix Gini = Gini*100
	
	matrix list Gini
	
	preserve
		clear
		svmat Gini, names(col)
		replace Gini = round(Gini,.1)
		gen anio = $ystart + _n - 1
		drop if anio > $yfin
		
		twoway ///
		(line Gini anio, ///
			lcolor(navy) lwidth(medthick)) ///
		(scatter Gini anio if inlist(anio,${ystart},2019,2020,${yfin}), ///
			mcolor(navy) msymbol(circle) msize(medium) ///
			mlabel(Gini) ///
			mlabcolor(navy) ///
			mlabsize(medium) ///
			mlabposition(12) ///
			legend(off)), ///
		xtitle("Año") ///
		ytitle("Coeficiente de Gini (%)") ///
		title("Evolución del coeficiente de Gini") ///
		legend(order(1 "Gini")) ///

		graph export "${output}\1c_gini.png", ///
			replace width(2000)
	restore
	
**## G4: Coeficiente de Gini por área geográfica
	
	preserve
		keep if area == 1
		igini ingpcm_real, hgroup(aniorec) conf(ts)
		
		matrix define Gini_ur = e(est)
		matrix colnames Gini_ur = Gini_ur
		matrix Gini_ur = Gini_ur*100
	
		matrix list Gini_ur
	restore

	preserve
		keep if area == 2
		igini ingpcm_real, hgroup(aniorec) conf(ts)
		
		matrix define Gini_ru = e(est)
		matrix colnames Gini_ru = Gini_ru
		matrix Gini_ru = Gini_ru*100
	
		matrix list Gini_ru
	restore

**## G5: Gini por región natural

	preserve
		keep if dominioC == 1
		igini ingpcm_real, hgroup(aniorec) conf(ts)
		
		matrix define Gini_costa = e(est)
		matrix colnames Gini_costa = Gini_costa
		matrix Gini_costa = Gini_costa*100
	
		matrix list Gini_costa	
	restore

	preserve
		keep if dominioC == 2
		igini ingpcm_real, hgroup(aniorec) conf(ts)
		
		matrix define Gini_sierra = e(est)
		matrix colnames Gini_sierra = Gini_sierra
		matrix Gini_sierra = Gini_sierra*100
	
		matrix list Gini_sierra	
	restore

	preserve
		keep if dominioC == 3
		igini ingpcm_real, hgroup(aniorec) conf(ts)
		
		matrix define Gini_selva = e(est)
		matrix colnames Gini_selva = Gini_selva
		matrix Gini_selva = Gini_selva*100
	
		matrix list Gini_selva	
	restore
	
	matrix Gini = [Gini_ur , Gini_ru, Gini_costa, Gini_sierra, Gini_selva]
	preserve
		clear
		svmat Gini, names(col)
		gen anio = $ystart + _n - 1
		order anio, first
		drop if anio > $yfin
		export excel "$output/Output.xlsx", sheet("1_Ej_Gini", modify) firstrow(variables)
	restore
	
*******************************************************************
**# 5) Adicional: Descomposición del cambio del coeficiente de Gini
******************************************************************* 

*** Módulo 500 (Empleo)
	use "${data}\2004\enaho01a-2004-500.dta", clear
	keep a* conglome vivienda hogar p204 p203 p208a ocu500
	 
	forval year = 2005/$yfin {
		cap append using "${data}\\`year'\enaho01a-`year'-500.dta", keep(a* conglome vivienda hogar p204 p203 p208a ocu500)
	}
	  
	destring a*, replace
	egen aniorec = rowtotal(a*)
  
	gen adult  = (p204 == 1 & (p203!=8 & p203 != 9) & p208a >= 14)
	gen employed = (ocu500 == 1 & adult == 1)

	collapse (sum) adult employed, by(aniorec conglome vivienda hogar)
	tempfile enaho500
	save `enaho500', replace

*** Módulo 34 (Sumaria)
	use "${data}\2004\sumaria-2004.dta", clear
	forval year = 2005/$yfin {
		append using "${data}\\`year'\sumaria-`year'.dta"
	}

	destring a*, replace
	egen aniorec = rowtotal(a*)
	drop ld
  
	merge 1:1 aniorec conglome vivienda hogar using `enaho500', nogen
	
*** Deflactor espacial, variables necesarias

	*** Departamentos
		destring ubigeo, g(region)
		gen regions = floor(region/10000)   
		#delimit;
		label define regions 
		1	"Amazonas"	2	"Áncash"	3	"Apurímac"	
		4	"Arequipa"	5	"Ayacucho"	6	"Cajamarca"	
		7	"Callao"	8	"Cusco"	9	"Huancavelica"	
		10	"Huánuco"	11	"Ica"	12	"Junín"	
		13	"La Libertad"	14	"Lambayeque"	15	"Lima"	
		16	"Loreto"  17	"Madre de Dios"	18	"Moquegua"	
		19	"Pasco"	20	"Piura"	21	"Puno"	
		22	"San Martín"	23	"Tacna"	24	"Tumbes"	
		25	"Ucayali";
		#delimit cr
		label values regions regions

		gen dpto = regions
		replace dpto= 15 if dpto==7 // Nivel departamental
		
		*** Área geográfica
			gen area=.
			replace area=1 if (estrato>=1 & estrato<=5)
			replace area=2 if (estrato>=6 & estrato<=8)
			label define area 1 "Urbano" 2 "Rural"
			label values area area
			lab var area "Área geográfica"

		*** Dominios para aplicar deflactores espaciales
			gen     dominioA=1 if dominio==1 & area==1
			replace dominioA=2 if dominio==1 & area==2
			replace dominioA=3 if dominio==2 & area==1
			replace dominioA=4 if dominio==2 & area==2
			replace dominioA=5 if dominio==3 & area==1
			replace dominioA=6 if dominio==3 & area==2
			replace dominioA=7 if dominio==4 & area==1
			replace dominioA=8 if dominio==4 & area==2
			replace dominioA=9 if dominio==5 & area==1
			replace dominioA=10 if dominio==5 & area==2
			replace dominioA=11 if dominio==6 & area==1
			replace dominioA=12 if dominio==6 & area==2
			replace dominioA=13 if dominio==7 & area==1
			replace dominioA=14 if dominio==7 & area==2
			replace dominioA=15 if dominio==7 & (dpto==16 | dpto==17 | dpto==25) & area==1
			replace dominioA=16 if dominio==7 & (dpto==16 | dpto==17 | dpto==25) & area==2
			replace dominioA=17 if dominio==8 & area==1
			replace dominioA=17 if dominio==8 & area==2

			#delimit; 
			label define dominioA 
			1 "Costa norte urbana" 2 "Costa norte rural" 3 "Costa centro urbana" 4 "Costa centro rural" 
			5 "Costa sur urbana" 6 "Costa sur rural"7 "Sierra norte urbana"8 "Sierra norte rural"
			9 "Sierra centro urbana" 10 "Sierra centro rural" 11 "Sierra sur urbana" 12 "Sierra sur rural" 
			13 "Selva alta urbana" 14 "Selva alta rural" 15 "Selva baja urbana" 16 "Selva baja rural" 
			17"Lima Metropolitana";
			#delimit cr
			lab val dominioA dominioA 
			lab var dominioA "Dominio por latitud, área y región natural"
		
		*** Dominios para INEI
			gen dominioB = 1 if inlist(dominioA, 1, 3, 5)
			replace dominioB = 2 if inlist(dominioA, 2, 4, 6)
			replace dominioB = 3 if inlist(dominioA, 7, 9, 11)
			replace dominioB = 4 if inlist(dominioA, 8, 10, 12)
			replace dominioB = 5 if inlist(dominioA, 13, 15)
			replace dominioB = 6 if inlist(dominioA, 14, 16)
			replace dominioB = 7 if dominioA == 17
			
			#delimit; 
			label define dominioB 
			1 "Costa urbana" 2 "Costa rural" 3 "Sierra urbana" 4 "Sierra rural"
			5 "Selva urbana" 6 "Selva rural" 
			7"Lima Metropolitana";
			#delimit cr
			lab val dominioB dominioB 
			lab var dominioB "Dominio por área y región natural"
			
			gen dominioC = 1 if inlist(dominioB,1,2,7)
			replace dominioC = 2 if inlist(dominioB, 3,4)
			replace dominioC = 3 if inlist(dominioB,5,6)

			#delimit; 
			label define dominioC 
			1 "Costa" 2 "Sierra" 3 "Selva";
			#delimit cr
			lab val dominioC dominioC 
			lab var dominioC "Región natural"
  
*** Deflactor temporal
	merge m:1 aniorec dpto using "${deflactorT}", keep(master match) nogen	
	  
*** Dominios geográficos / deflactor espacial
	cap drop ld
	merge m:1 dominioA using "${deflactorE}", keep(master match) nogen 

*** Variables
	gen factornd07    = factor07*mieperho

	gen ingpcm_real   = inghog1d/(12*mieperho*i00*ld)
	gen ingm_real     = inghog1d/(12*i00*ld)

	gen fadult    = adult/mieperho
	gen femployed = employed/adult
	
	gen ing_laboral = (ingbruhd + pagesphd + ingindhd + ingauthd + insedthd + ingseihd + paesechd + isecauhd + ingexthd)/(12*i00*ld)
	gen ing_tranf   = ingtpuhd/(12*i00*ld)
	gen ing_otros   = ingm_real - ing_laboral - ing_tranf
	
	gen laborinc     = ing_laboral/employed    // Monetary labor income
	replace laborinc = 0 if employed == 0
	
	gen pubtramon       = ing_tranf/adult     // Monetary public transfers
	gen othernlabor     = ing_otros/adult     // Other non-labor income

*** Descomposición por años
	gen id1 = 1 if inlist(aniorec,${ystart},2019)
	gen id2 = 1 if inlist(aniorec,2019,2020)
	gen id3 = 1 if inlist(aniorec,2020,${yfin})
	gen id4 = 1 if inlist(aniorec,2019,${yfin})
	gen id5 = 1 if inlist(aniorec,2023,${yfin})
	
**## Guardamos la BD
	compress
	save "${dataset}/bd_descomp_gini.dta", replace	
	
**## Descomposición

	use "${dataset}/bd_descomp_gini.dta", clear

	forval id = 1/5{
		preserve
			keep if id`id' == 1
			adecomp ingpcm_real fadult femployed laborinc pubtramon othernlabor [w=factornd07], by(aniorec) equation(c1*(c2*c3+(c4+c5))) indicator(gini) 
		restore
		
		if `id' == 1{
			matrix RR = r(b)[1...,3]
		}
		else{
			matrix RR = [RR, r(b)[1...,3]]
		}	
   }
   
	matrix RR = 100*RR	
	matrix rownames RR = fadult femployed laborinc pubtramon othernlabor total
	matrix colnames RR = ${ystart}-2019 2019-2020 2020-${yfin} 2019-${yfin} 2023-${yfin}
	
	mat list RR

	putexcel set "$output\\Output.xlsx", sheet("1_Gini_Descomp") modify
	putexcel A1 = mat(RR), nformat(number_d2) overwrite hcenter

