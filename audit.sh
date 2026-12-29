#!/bin/bash

# FONCTION MESSAGE D'AIDE
msg_aide() {
	echo "Bienvenue sur le script audit.sh"
	echo ""
	echo "Utilisation :"
	echo "./audit.sh <dossier_cible>"
	echo ""
	echo "Entrer l'option --fix apres <dossier_cible> pour interactivement réparer les anomalies détectées générées dans le rapport html."	
}

# FONCTION DE GENERATION DU CODE HTML
dossier_choisi="$1"

code_html() {
	echo "<!DOCTYPE html>"
	echo "<html>"
	echo "	<head>"
	
	echo "<style>
		body { font-family: Arial, sans-serif; margin: 30px; background: #f4f6f9; }
		h1, h2 { color: #2c3e50; }
		h1 { text-align: center; }
		table { border-collapse: collapse; width: 100%; background: white; margin-
		bottom: 25px; }
		th, td { border: 1px solid #ccc; padding: 8px; text-align: left; }
		th { background: #2c3e50; color: white; }
		</style>"
	
	
	echo "		<meta charset="utf-8"/>"
	echo "		<title>Rapport audit</title>"
	echo "	</head>"
	
	
	echo "	<body>"
	echo "		<h1>Rapport de l'audit</h1>"
	
	
	# INFORMATIONS	
	echo "		<h2>Informations</h2>"
	
	echo "			<strong>Script :</strong> $0 <br>"
	echo "			<strong>Numero processus :</strong> $$ <br>"
	echo "			<strong>Date :</strong> "
	date
	echo "			<br>"
	echo "			<strong>Dossier analysé :</strong> "
	echo "$dossier_choisi"
	
	
	# STATISTIQUES GENERALES
	echo "		<h2>Statistiques générales</h2>"
	echo "			<strong>Nombre total de fichiers ordinaires :</strong>"
	find "$dossier_choisi" -type f | wc -l
	echo "			<br>"
	echo "			<strong>Nombre total de dossiers :</strong>"
	find "$dossier_choisi" -mindepth 1 -type d | wc -l
	echo "			<br>"
	echo "			<strong>Nombre de fichiers vides :</strong>"
	find "$dossier_choisi" -type f -empty | wc -l
	
	
	# TABLEAU DES FICHIERS SUSPECTS
	echo "		<h2>Tableau des fichiers suspects</h2>"
	echo "			<table border=1>"
	echo "				<tr>"
	echo "					<th><strong>Type d'alerte</strong></th>"
	echo "					<th><strong>Chemin du fichier</strong></th>"
	echo "				</tr>"
	
	echo "				<tr>"
	echo "					<td>Fichier caché</td>"
	echo "					<td>"
								find "$dossier_choisi" -type f -name ".*"
	echo "					</td>"
	echo "				</tr>"
	
	echo "				<tr>"
	echo "					<td>Droits 777</td>"
	echo "					<td>"
								find "$dossier_choisi" -perm 777
	echo "					</td>"
	echo "				</tr>"
	
	echo "				<tr>"
	echo "					<td>Fichier lourd</td>"
	echo "					<td>"
								find "$dossier_choisi" -type f -size +1M
	echo "					</td>"
	echo "				</tr>"
	echo "			</table>"
	
	
	# RECHERCHE DE MOTIFS DANGEREUX
	echo "		<h2>Recherche de motifs dangereux</h2>"
	echo "			<table border=1>"
	echo "				<tr>"
	echo "					<th><strong>Fichier</strong></th>"
	echo "					<th><strong>Numéro de ligne</strong></th>"
	echo "					<th><strong>Contenu de la ligne</strong></th>"
	echo "				</tr>"
	
	for motif in "rm -rf" "chmod 777" "SECRET_KEY"; do
    		grep -rn "$motif" "$dossier_choisi" | awk -F: '{
        		print "<tr><td>" $1 "</td><td>" $2 "</td><td>" $0 "</td></tr>"
    		}'
	done
	echo "			</table>"
	

	# ANALYSE DES ECHECS DE CONNEXION
	echo "<h2>Analyse des échecs de connexion</h2>"

	fichier_connexions=$(find "$dossier_choisi" -type f -name "connexions.csv" -print -quit)

	if [ -z "$fichier_connexions" ]; then
    		echo "<p>Aucun journal de connexions trouvé</p>"
	else
    	echo "<h3>Nombre de tentatives FAILED par adresse IP</h3>"
    	echo "<table border='1'>"
    	echo "	<tr>"
    echo "		<th>Nombre de FAILED</th>"
    echo "		<th>Adresse IP</th>"
    echo "</tr>"

    	cut -d ';' -f 3,5 "$fichier_connexions" | grep 'FAILED' | cut -d ';' -f 1 | sort | uniq -c | sort -rn |
    	while read nombre ip; do
		echo "<tr>"
		echo "	<td>$nombre</td>"
		echo "	<td>$ip</td>"
		echo "</tr>"
    	done

    	echo "</table>"

    	ip_max=$(cut -d ';' -f 3,5 "$fichier_connexions" | grep 'FAILED' | cut -d ';' -f 1 | sort | uniq -c | sort -rn | head -n 1 | awk '{print $2}')

    	if [ -n "$ip_max" ]; then

        	echo "<h3>Connexions SUCCESS de $ip_max</h3>"
        	echo "<pre>"

        	grep "$ip_max" "$fichier_connexions" |
        	grep 'SUCCESS' |
        	sed 's|SUCCESS|<strong style="color:green;">SUCCESS</strong>|g'

        	echo "</pre>"

    	fi

	fi


	echo "	</body>"
	echo "</html>"
}


# FONCTION POUR LA REPARATION INTERACTIVE
mode_fix() {
	echo ""
	echo "|| RÉPARATION INTERACTIVE"
	echo ""

	# FICHIERS DROITS 777
	echo "Recherche des fichiers avec les droits 777..."
	for fichier in $(find "$dossier_choisi" -perm 777); do
		echo -n "Passer le fichier "$fichier" (droits 777) vers 600 ? (o/n) : "
		read reponse
		if [ "$reponse" = "o" ] || [ "$reponse" = "O" ]; then
			chmod 600 "$fichier"
			echo "Droits changés pour : $fichier"
		fi
	done

	# SUPPRESSION FICHIERS VIDES
	echo ""
	echo "Recherche des fichiers vides..."
	for fichier in $(find "$dossier_choisi" -type f -empty); do
		echo -n "Voulez-vous supprimer le fichier vide "$fichier" ? (o/n) : "
		read reponse
		if [ "$reponse" = "o" ] || [ "$reponse" = "O" ]; then
			rm "$fichier"
			echo "Fichier supprimé : $fichier"
			
		# DEPLACEMENT VERS QUARANTAINE
		else
			echo -n "Voulez-vous deplacer le fichier "$fichier" vers un nouveau dossier ./quarantaine ? (o/n) : "
			read reponse
			if [ "$reponse" = "o" ] || [ "$reponse" = "O" ]; then
				mkdir quarantaine
				mv "$fichier" ./quarantaine
				echo "Fichier déplacé : $fichier"
			fi
		fi
	done

	echo ""
	echo "Réparation terminée."
}







# VERIFICATION COHERENCE DE LA COMMANDE
if [ $# -eq 0 ] || [ $# -gt 2 ]; then
	echo "Nombre de paramètres incohérent"
	echo "Entrez '-h' ou '--help' pour obtenir de l'aide."
	exit 1
	
elif [ $# -eq 2 ] && [ "$2" != "--fix" ]; then
	echo "Le deuxième argument peut uniquement être '--fix'"
	echo "Entrez '-h' ou '--help' pour obtenir de l'aide."
	exit 1
	
elif [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
	msg_aide
	
elif [ ! -d "$1" ]; then
	echo "Aucun dossier de ce nom."
	exit 1
	
	
	
# EXECUTION DE ./audit.sh <dossier_cible> (--fix)
else
	echo ""
	echo "============================================"
	echo ""
	echo "| Script de création d'audit de : $1"
	echo "| Auteurs : Martin Razakazafy et Mohammed Verry"
	echo -n "| Date : "; date
	echo ""
	echo "============================================"
	echo ""
	echo "| Création du fichier rapport_audit.html"
	touch rapport_audit.html
	echo "| Génération du code html en cours..."
	code_html > rapport_audit.html
	echo "| Fichier HTML prêt."

	if [ "$2" = "--fix" ]; then
		mode_fix
	fi
fi
