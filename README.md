# Rapport d'audit de fichier

Regroupement de commandes et d'un script Bash permettant d'analyser l'état d'un fichier sélectionné et de créer une page HTML avec les détails de l'analyse.

## Auteurs

- Martin RAZAKAZAFY
- Mohammed VERRY

L1 Informatique, UPPA

## Exécution du script

Rendre le fichier `audit.sh` exécutable :

```bash
chmod +x audit.sh
```

## Utilisation du script

### Cas général

```bash
./audit.sh <dossier_cible>
```

### Afficher l'aide

```bash
./audit.sh -h
# ou
./audit.sh --help
```

### Mode de réparation interactive

```bash
./audit.sh <dossier_cible> --fix
```
