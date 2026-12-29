AUTEURS

- Martin RAZAKAZAFY et Mohammed VERRY
- L1 Informatique, UPPA


RAPPORT D'AUDIT DE FICHIER

- Regroupement de commandes et d'un script bash permettant d'analyser l'état d'un fichier sélectionné et créer un page HTML avec les détails de l'analyse.


EXECUTION DU SCRIPT

- Rendre le fichier audit.sh exécutable
    chmod +x audit.sh
    
    
UTILISATION DU SCRIPT

- Cas général
    ./audit.sh <dossier_cible>
    
- Pour afficher l'aide
    ./audit.sh -h OU ./audit.sh --help
    
- Pour lancer l'audit avec le mode de réparation intéractive
    ./audit.sh <dossier_cible> --fix
