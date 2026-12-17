# Kubuntu Unified Update

[![Visiteurs uniques GitHub sur 14 jours](.github/badges/visitors.svg)](https://github.com/Paullux/kubuntu-unified-update/graphs/traffic)

Une commande Bash pour lancer les mises à jour APT, Snap, Flatpak et KDE Store sur Kubuntu avec Plasma 6. Sera gère les extensions KDE, dont les plasmoïdes et certains effets KWin.

[English](README.en.md)

## Prérequis

Bash, `curl`, `jq` et `kpackagetool6`. L'installation se fait dans ton compte. Les commandes APT et Snap demandent les droits administrateur lors de l'exécution de l'alias. Les étapes Snap et Flatpak s'exécutent quand la commande correspondante est disponible.

```bash
sudo apt install curl jq kpackagetool6
```

## Installer depuis le projet

Après avoir décompressé l'archive ou cloné le dépôt, ouvre un terminal dans le dossier du projet.

```bash
bash install.sh
source ~/.bash_aliases
màj
```

Pour garder un alias `màj` que tu as déjà défini, choisis un autre nom.

```bash
bash install.sh --alias maj-plasma
source ~/.bash_aliases
maj-plasma
```

L'installateur ajoute une ligne identifiée à `~/.bash_aliases`. Une nouvelle installation remplace cette ligne, même si tu changes le nom d'alias. Kubuntu charge normalement ce fichier via `~/.bashrc`. Si tu utilises un `~/.bashrc` personnalisé, charge `~/.bash_aliases` dans celui-ci pour retrouver l'alias à chaque session.

L'installateur conserve un Sera existant. En son absence, il installe le script officiel de GitLab dans `~/.local/bin/sera`. Les scripts propres à Kubuntu Unified Update résident dans `~/.local/share/kubuntu-unified-update/`.

## Installer depuis GitHub ou Gist

Les exemples suivants deviennent utilisables après publication. Renseigne le propriétaire, le dépôt et une révision Git. La même base sert à télécharger l'installateur et les scripts associés.

```bash
base='https://raw.githubusercontent.com/Paullux/kubuntu-unified-update/COMMIT'
wget -O install.sh "$base/install.sh"
less install.sh
bash install.sh --source "$base"
```

Pour examiner tous les scripts avant installation, clone le dépôt à la révision voulue et utilise l'installation locale ci-dessus. Tu peux aussi exécuter directement l'installateur distant avec la commande suivante.

```bash
( set -o pipefail; wget -qO- "$base/install.sh" | bash -s -- --source "$base" )
```

Pour un Gist, publie `install.sh`, `run.sh`, `update-sera` et `uninstall.sh` dans le même Gist, puis utilise une base de la forme `https://gist.githubusercontent.com/PROPRIETAIRE/ID/raw/REVISION`. Un Gist peut aussi servir de raccourci vers le dépôt et sa documentation.

## Utilisation

L'alias lance APT, Snap, puis Flatpak et son nettoyage. Il vérifie ensuite Sera lui-même, avant de lancer `sera -u` une seule fois. La recherche et l'état « déjà à jour » sont en blanc gras, la proposition en texte normal, le succès en vert gras et les erreurs en rouge gras. Une mise à jour du script Sera téléchargé depuis GitLab demande une confirmation et crée `~/.local/bin/sera.bak`. Une installation de Sera disponible uniquement via le PATH reste gérée par sa source d'installation.

Chaque gestionnaire peut fonctionner si un autre échoue. En particulier, une panne de GitLab laisse la version locale de Sera vérifier les extensions et l'alias renvoie un statut d'échec si une étape a échoué. Sera peut demander une confirmation pour installer les extensions ou relancer Plasma.

## Désinstaller

```bash
bash "$HOME/.local/share/kubuntu-unified-update/uninstall.sh"
```

Ouvre ensuite un nouveau terminal. La désinstallation retire l'alias ajouté et les scripts du projet. Sera et sa sauvegarde restent disponibles dans ton compte.

## Licence

Ce projet indépendant est proposé sous licence MIT. Sera est développé séparément par cscs, à partir d'Apdatifier. Son script porte l'identifiant de licence SPDX MIT et est téléchargé directement depuis GitLab. [Projet Sera](https://gitlab.com/cscs/sera) · [Instructions officielles](https://gitlab.com/cscs/sera/-/blob/main/README.md)
