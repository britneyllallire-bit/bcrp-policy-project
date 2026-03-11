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
	
*************************
**# 1) Seteo BBDD Sumaria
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
**# 2) Cálculo de variables
***************************		

**## Variables de gasto e ingreso real
	do "$aux/Aux_INEI_Ingresos_Gastos"
	
**## Variables pobreza monetaria

	*** Pobre
		gen pobre = (pobreza<=2)
		lab define pobre 0 "No pobre" 1 "Pobre"
		lab values pobre pobre
		
	*** Pobre extremos
		gen pobre_ext = (pobreza<=1)
		lab define pobre_ext 0 "No pobre" 1 "Pobre extremo"
		lab values pobre_ext pobre_ext

	*** Pobrezas (útil para la exportación)
		replace pobre = pobre*100
		replace pobre_ext = pobre_ext*100

	*** Ingresos y gastos
		gen ipcmr_pl = inghog1d/(12*ld*mieperho*i00)
		gen gpcmr_pl = gashog2d/(12*ld*mieperho*i00)
		gen linear_pl = linea/(ld*i00)
		gen linper_pl = linpe/(ld*i00)
		label var ipcmr_pl "Ingreso bruto total mensual per capita real a precios de Lima 2017"
		label var gpcmr_pl "Gasto bruto total mensual per capita real a precios de Lima 2017"
		label var linear_pl "Linea de pobreza mensual per capita real a precios de Lima 2017"	
		label var linper_pl "Linea de pobreza alimentaria mensual per capita real a precios de Lima 2017"	
		
	*** Brecha de pobreza
		gen brecha = 0
		replace brecha = ((linear_pl-gpcmr_pl)/linear_pl)*100 if pobre==100
	
	*** Severidad de la pobreza
		gen severidad = 0
		replace severidad = ((((linear_pl-gpcmr_pl)/linear_pl)^2)*100) if pobre==100	
	
	*** Distancia
		gen distancia = 0
		replace distancia = linear_pl-gpcmr_pl if pobre==100	
		
	*** Combinación pobre y área geográfica
		gen pobre_area = .
		replace pobre_area = 1 if pobre==100 & area==1
		replace pobre_area = 2 if pobre==100 & area==2
		replace pobre_area = 3 if pobre==0
		lab define pobre_area 1 "Pobre urbano" 2 "Pobre rural" 3 "No pobre"
		lab values pobre_area pobre_area	

**************************
**# 3) Medidas Pobreza
**************************

**## G1: Evolución de gasto e ingreso real
	table (aniorec) [iw=factornd07] , stat(mean gpgru0 ipcr_0) total(aniorec) nformat(%4.0f)
	
	/*Significancia
	svyset conglome [iw=factornd07], strata(estrato)
	svy: mean gpgru0, over(anio) coefle
	test _b[c.gpgru0@${yfin}.aniorec] =  _b[c.gpgru0@2019.aniorec]
	*/
	
**## G2: Evolución de gasto e ingreso, por área, región natural y dominio
	table (aniorec) (area) [iw=factornd07] , stat(mean gpgru0 ipcr_0) total(aniorec) nformat(%4.0f) 
	table (aniorec) (dominioC) [iw=factornd07] , stat(mean gpgru0 ipcr_0) total(aniorec) nformat(%4.0f) 
	table (aniorec) (dominioB) [iw=factornd07] , stat(mean gpgru0 ipcr_0) total(aniorec) nformat(%4.0f) 
	
**## G3: Estructura de gasto por quintiles

	*** Quintiles de gasto
		forvalues k = 2004/$yfin {
			xtile qg_`k' = gpgru0 if aniorec==`k' [aw=factornd07], nq(5)
		}
		egen quintil_gasto = rowtotal(qg_*)	
		drop qg_*
		label define quintil_gasto 1 "Q1" 2 "Q2" 3 "Q3" 4 "Q4" 5 "Q5"
		label values quintil_gasto quintil_gasto
		
	global gasto "gpgru0  gpgru1 gpgru2 gpgru3 gpgru4 gpgru5 gpgru6 gpgru7 gpgru8 gpgru9 gpgru10"

	tempfile temp

	*** Total
		preserve 
			collapse (mean) $gasto [iw=factornd07], by(anio)
			gen quintil_gasto=0

			save `temp', replace
		restore

	*** Por quintil
		preserve 
			collapse (mean) $gasto [iw=factornd07], by(anio quintil_gasto)
			sort quintil_gasto anio

			append using `temp'
			save `temp', replace

			export excel "$output/Output.xlsx", sheet("2_Estructura_Gasto", modify) firstrow(variables)
		restore

**## Pobreza: ¿Cómo se crea?

	*** Repliquemos variable
		gen pobreza_a=1 if (gashog2d/(12*mieperho))<linpe
		replace pobreza_a=2 if (gashog2d/(12*mieperho))<linea & pobreza_a==.
		replace pobreza_a=3 if (gashog2d/(12*mieperho))>=linea

		lab define pobreza_a 1 "Pobre extremo" 2 "Pobre no extremo" 3 "No pobre"
		lab values pobreza_a pobreza_a
		
		tab pobreza pobreza_a	
		
		gen pobreza_b=1 if gpcmr_pl<linper_pl
		replace pobreza_b=2 if gpcmr_pl<linear_pl & pobreza_b==.
		replace pobreza_b=3 if gpcmr_pl>=linear_pl

		lab define pobreza_b 1 "Pobre extremo" 2 "Pobre no extremo" 3 "No pobre"
		lab values pobreza_b pobreza_b
		
		tab pobreza pobreza_b	
		
**## G4: Pobreza total y extrema
		
	*** Pobreza total
		table aniorec [iw=factornd07], stat(fvpercent pobre) total(aniorec) nformat(%2.1f)
	
	*** Pobreza extrema
		table aniorec [iw=factornd07], stat(fvpercent pobre_ext) total(aniorec) nformat(%2.1f)
		
	/*Significancia
	svyset conglome [iw=factornd07], strata(estrato)
	svy: mean pobre, over(anio) coefle
	test _b[c.pobre@${yfin}.aniorec] =  _b[c.pobre@2019.aniorec]
	svy: mean pobre_ext, over(anio) coefle
	test _b[c.pobre_ext@${yfin}.aniorec] =  _b[c.pobre_ext@2019.aniorec]
	*/
	
**## G5: Evolución de la pobreza, por área, región natural y dominio
	table (aniorec) (area) [iw=factornd07], stat(mean pobre) total(aniorec) nformat(%2.1f)
	table (aniorec) (dominioC) [iw=factornd07], stat(mean pobre) total(aniorec) nformat(%2.1f)
	table (aniorec) (dominioB) [iw=factornd07], stat(mean pobre) total(aniorec) nformat(%2.1f)
	
**## G6: Localización territorial de los pobres
	table aniorec [iw=factornd07] if pobre==100, stat(fvpercent pobre_area) total(aniorec) nformat(%2.1f)

**## G7: Pobreza por departamentos (Lima y Callao separados)
	table (regions) (anio) [iw=factornd07], stat(mean pobre) nformat(%2.1f) total(anio)
	preserve
		do "${aux}\Aux_graf_dpto"
	restore

**## G8: Brecha y severidad 

	**### Distancia
		*** Promedio
			table (area) (aniorec) [iw=factornd07] if pobre==100 & anio>=2019, stat(mean distancia) total(aniorec) nformat(%2.1f)
		*** Total
			table (area) (aniorec) [iw=factornd07] if pobre==100 & anio>=2019, stat(total distancia) total(aniorec) nformat(%10.6e)

	**### Brecha
		*** Total
			table (area) (aniorec) [iw=factornd07], stat(mean brecha) total(aniorec) nformat(%4.1f)
		*** Lima Metropolitana
			table (dominio) (aniorec) [iw=factornd07], stat(mean brecha) total(aniorec) nformat(%4.1f)

	**### Severidad
		*** Total
			table (area) (aniorec) [iw=factornd07], stat(mean severidad) total(aniorec) nformat(%4.1f)

		*** Lima Metropolitana
			table (dominio) (aniorec) [iw=factornd07], stat(mean severidad) total(aniorec) nformat(%4.1f)