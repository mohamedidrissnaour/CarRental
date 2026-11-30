# Phase 0 — Design du socle technique

Objectif : démarrer six applications Java 21 indépendantes dans un monorepo Maven pour apprendre Spring Cloud sans générer le métier. La capture fournie guide le diagramme. Le cahier des charges régit les règles de gestion ; les choix du nouveau parcours régissent le socle.

## Approches

- Socle local autonome ou intégré : choix retenu. Les profils rendent possible le travail en binôme sans dépendance au démarrage.
- Tout intégré dès le premier démarrage : plus proche d'une démonstration distribuée, mais inutilement bloquant en développement.
- Copie du dépôt d'exemple du professeur : utile pour la lecture, mais ses services et ses versions ne constituent pas un modèle à copier.

## Infrastructure

Fleet, Booking et Payment démarrent seuls par défaut avec H2 en mémoire ; en profil intégré, ils chargent leur configuration depuis Config Server et s'inscrivent dans Eureka. Config Server lit par défaut un répertoire natif, sans dépendre d'Eureka. Son profil facultatif `git` lit un dépôt versionné choisi par l'équipe. Les modules résident à la racine et les ressources utilisent `.properties`, sur le modèle du dépôt pédagogique. Dans `config-repo/application.properties`, Discovery et les opérations client Eureka sont explicitement activées pour le mode intégré. Gateway WebFlux résout des routes explicites par Eureka. Les actions techniques d'administration restent locales ; aucune intégration Keycloak, aucun broker ni secret réel.

## Frontières et risques

Fleet possède le catalogue. Booking possède la disponibilité, les créneaux et la décision métier liée à la réservation. Payment vérifie le paiement externe et exécute les remboursements. Aucune classe ou table métier, aucun client Feign réalisé. H2 en mémoire ne démontre ni durabilité ni les propriétés de verrouillage de la base cible ; la recette outbox reste distincte. Les contrats écrits restent des propositions à valider avec le binôme.
