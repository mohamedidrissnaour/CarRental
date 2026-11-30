# GitHub : publier et inviter le binôme

Le dépôt du professeur est une référence et ne doit jamais devenir `origin`. Le dépôt du binôme est [CarRental](https://github.com/mohamedidrissnaour/CarRental). Il contient déjà un README initial sur `main`. Le socle se publie sur `master`, en conservant cet historique sans déplacer ni supprimer `main`.

## Vérifier ou pousser master

```powershell
git status --short --branch
git log -1 --oneline
git remote -v
git push -u origin master
git ls-remote --symref origin HEAD refs/heads/master
```

`git push -u` pousse et associe la branche locale à la branche distante. Pour un nouveau clone, `origin` est déjà configuré ; pour un dépôt vierge seulement, `git remote add origin https://github.com/mohamedidrissnaour/CarRental.git` crée cette association.

Sur GitHub, sélectionne `master` comme branche par défaut dans les paramètres du dépôt ; ne supprime pas `main` sans décision explicite. Puis ouvre **Settings → Collaborators** (parfois **Collaborators and teams**) et invite le compte GitHub de ton ami. Il doit accepter l'invitation pour obtenir les droits d'écriture.

## Branches de travail

```powershell
git switch -c develop master
git push -u origin develop
git switch -c feature/booking-service develop
```

`develop` intègre les PR. Dès lors, ton ami peut démarrer avec `git switch -c feature/fleet-service origin/develop` après avoir récupéré `origin`. Créer `feature/payment-service` plus tard depuis une version à jour de `develop`, pas depuis Booking non relu. Faire les PR des branches feature vers `develop` et de la version revue vers `master`.

## Message prêt à envoyer

> Salut ! Je t'ai invité sur [CarRental](https://github.com/mohamedidrissnaour/CarRental/tree/master). Accepte l'invitation GitHub, clone le dépôt et lis `GUIDE_DEVELOPPEUR_B.md`. Ton seul service est Fleet, branche `feature/fleet-service` à partir de `origin/develop`. Avec Java 21 et Maven, lance `mvn -pl backend/fleet-service spring-boot:run` à la racine : Fleet et sa base H2 démarrent seuls. On valide d'abord les réponses catalogue, horaires et tarifs dans `docs/api-contracts/README.md`, puis tu codes Fleet à la main. Ta PR visera `develop`.
