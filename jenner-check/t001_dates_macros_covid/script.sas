/* Projet SAS - Manipulation des dates et macros SAS
   Source: vincentllx1/Projet-SAS / 11205586_final.sas
   Donnees COVID-19 hospitalisations au Quebec (donnees simulees)
*/

/* Etape 1 : Creation de la table covid_table avec donnees inline */
data covid_table;
  input Date:$10.
        ACT_Hsi_RSS99:8.
        ACT_Si_RSS99:8.
        ACT_Total_RSS99:8.
        ACT_Hsi_RSS06:8.
        ACT_Si_RSS06:8.
        ACT_Total_RSS06:8.;
  datalines;
04/10/2020 120 15 135 8 2 10
04/11/2020 125 16 141 9 2 11
04/12/2020 130 18 148 10 3 13
04/13/2020 128 17 145 9 2 11
04/14/2020 135 20 155 11 3 14
04/15/2020 140 22 162 12 4 16
04/16/2020 138 21 159 11 3 14
04/17/2020 145 24 169 13 4 17
04/18/2020 150 26 176 14 5 19
04/19/2020 148 25 173 13 5 18
10/02/2020 280 45 325 22 7 29
10/03/2020 290 47 337 23 8 31
11/10/2020 450 80 530 35 12 47
11/11/2020 460 83 543 36 13 49
11/12/2020 470 85 555 37 13 50
11/13/2020 480 88 568 38 14 52
11/14/2020 490 90 580 39 14 53
11/15/2020 500 92 592 40 15 55
11/16/2020 510 94 604 41 15 56
11/17/2020 520 97 617 42 16 58
01/25/2021 820 150 970 65 25 90
02/10/2021 780 140 920 62 24 86
02/11/2021 775 138 913 61 23 84
02/12/2021 770 136 906 60 23 83
02/13/2021 765 135 900 60 22 82
02/14/2021 760 133 893 59 22 81
02/15/2021 755 131 886 58 21 79
02/16/2021 750 130 880 58 21 79
02/17/2021 745 128 873 57 20 77
02/18/2021 740 127 867 57 20 77
03/19/2021 650 110 760 50 18 68
;
run;

/* Approche 1: Extraction des composantes de la date */
data date;
  set covid_table;

  annee=input(substr(Date,7,4),8.);
  mois=input(substr(Date,1,2),8.);
  jour=input(substr(Date,4,2),8.);

  date_sas=mdy(mois,jour,annee);

  format date_sas date9.;
run;

/* Approche 2: Utilisation de l'informat MMDDYY10 */
data date1;
  set covid_table;

  date_sas=input(date,MMDDYY10.);

  format date_sas date9.;
run;

proc print data=date1 (obs=5);
  var date_sas;
run;

/* Fonctions de creation de dates */
data date2;
  set date1;

  ajd1 = date();
  ajd2 = today();

  annee=input(substr(Date,7,4),8.);
  mois=input(substr(Date,1,2),8.);
  jour=input(substr(Date,4,2),8.);
  date_sas=mdy(mois,jour,annee);

  quarter=qtr(date_sas);
  datequarter = yyq(annee, quarter);

  juld = juldate(date_sas);
  juld7 = juldate7(date_sas);

  datejul1 = datejul(juld);
  datejul2 = datejul(juld7);

  weekd=weekday(date_sas);
  week1=week(date_sas);
  week2=week(date_sas,'u');
  week3=week(date_sas,'v');
  week4=week(date_sas,'w');

  format ajd1 ajd2 datequarter datejul1 datejul2 date9.;
run;

proc print data=date2 (obs=5);
  var date_SAS ajd1 quarter datequarter juld juld7 datejul1 datejul2 weekd week1-week4;
run;

/* Fonctions d'intervalles de dates */
data date3;
  set date2;

  anneedif5=intck("year", date_sas, ajd1);
  jourdif5=intck("day", date_sas, ajd1);

  moisdif_paire1=intnx("month",date_sas, 2);
  moisdif_paire2=intnx("month",date_sas, 2, "beginning");
  moisdif_paire3=intnx("month",date_sas, 2, "middle");
  moisdif_paire4=intnx("month",date_sas, 2, "end");
  moisdif_paire5=intnx("month",date_sas, 2, "sameday");

  semainedif=intck("week", date_sas, intnx("month",date_sas, 2, "sameday"));

  format moisdif_paire1-moisdif_paire5 date9.;
run;

proc print data=date3 (obs=5);
  var date_sas ajd1 anneedif5 jourdif5 semainedif moisdif_paire1-moisdif_paire5;
run;

/* Variables macro globales */
%let annee=2020;
%put le contenu de annee est &annee.;
%let anneesuivante=%eval(&annee.+1);
%put le contenu de anneesuivante est &anneesuivante.;

/* Macro Total: agregation des hospitalisations */
%macro Total;
proc summary data = date3;
  var ACT_Total_RSS99;
  output out = somme (drop = _:) sum=;
run;

data _null_;
  set somme;
  call symputx("nb_covid_total1", put(ACT_Total_RSS99, 8.), "G");
  call symputx("nb_covid_total3", put(ACT_Total_RSS99, 8.));
run;
%put nombre total de personnes hospitalisees au quebec = &nb_covid_total3.;
%mend Total;

%Total

%put total hospitalisations = &nb_covid_total1.;

/* Macro Total_var: agregation par variable */
%macro Total_var(var=ACT_Total_RSS99);
proc summary data = date3;
  var &var.;
  output out = somme (drop = _:) sum=;
run;

data _null_;
  set somme;
  call symputx("nb_covid_total_var1", put(&var., 8.), "G");
run;

%put nombre total pour &var. = &nb_covid_total_var1.;
%mend Total_var;

%Total_var();
%Total_var(var=ACT_Total_RSS99);
%Total_var(var=ACT_Hsi_RSS99);
%Total_var(var=ACT_Si_RSS99);

/* Macro intervalle: statistiques sur un intervalle de dates */
%macro intervalle(debut=,fin=,var=ACT_Total_RSS99,aug=0);

proc sort data=date3 out=test; by date_sas; run;

data test;
  set test;
  if "&debut."d <= date_sas <= "&fin."d;
  augm=&var.-lag(&var.);
run;

proc summary data = test;
  %if &aug. = 0 %then %do;
  var &var.;
  output out = somme (drop = _:) sum=&var. %end;
  %else %if &aug. = 1 %then %do;
  var augm;
  output out = somme (drop = _:) mean=augm %end;;
run;

data _null_;
  set somme;
  %if &aug. = 0 %then %do;
  call symputx("somme", put(&var., 8.), "G"); %end;
  %if &aug. = 1 %then %do;
  call symputx("moyenne", put(augm, 8.), "G"); %end;;
run;

%if &aug. = 0 %then %do;
%put total hospitalisations entre &debut. et &fin. pour &var. = &somme.;%end;
%if &aug. = 1 %then %do;
%put augmentation moyenne entre &debut. et &fin. pour &var. = &moyenne.;%end;

%mend intervalle;

%intervalle(debut=10FEB2021,fin=19MAR2021,var=ACT_Si_RSS99,aug=0)
%intervalle(debut=10FEB2021,fin=19MAR2021,var=ACT_Total_RSS06,aug=1)
