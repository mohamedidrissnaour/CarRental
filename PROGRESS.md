# Progression — Car Rental Platform

## Phase 0 — socle technique

- [x] Vérifier l'état du dépôt et le lien du professeur ; garder `master`.
- [x] Refaire la répartition, créer le diagramme éditable et poser les limites du socle.
- [x] Créer six applications, profils autonomes et intégrés, trois bases H2 et routes explicites.
- [x] Compiler et résoudre les dépendances Maven : `mvn -B -ntp clean verify` a réussi sur le réacteur.
- [x] Vérifier les démarrages, Config, Eureka et le routage Gateway : voir le [rapport](docs/planning/rapport-phase-0.md).
- [ ] Sur GitHub, confirmer `master` comme branche par défaut, inviter B, créer `develop` et les branches feature.

| Services | État technique | Métier |
|---|---|---|
| Fleet, Booking et Payment | compilés ; démarrage autonome et trois bases H2 vérifiés | à écrire à la main |
| Discovery, Config et Gateway | configurations distribuées, enregistrement Eureka et routage Gateway vérifiés | sans objet |

## Ajustement de la structure

Le [plan d'alignement](docs/planning/alignement-youssfi.md) reprend l'organisation du dépôt de Mohamed Youssfi : services à la racine, configuration en `.properties`, Eureka explicite en mode intégré et profil Git facultatif pour Config Server.

## Notions et décisions

- À étudier : se repérer dans un POM et un BOM, rôle du profil local, JPA/Hibernate, Spring Cloud Config, Eureka et load balancing, puis OpenFeign, timeouts et idempotence.
- Décisions : H2 en mémoire et REST pour la phase 0 ; pas de messagerie ni Keycloak dans le socle ; JUnit Jupiter 6 géré par Boot 4, sans code de test métier. La recette de reprise durable du cahier reste au backlog.
- Erreur vérifiée : avant la création du socle, le script a signalé l'absence de JAR au lieu de traiter le démarrage comme réussi. Une fois le build exécuté, il lance les applications et vérifie les vraies réponses HTTP.
- Contrats validés par le binôme : **aucun pour le moment**. Les [contrats proposés](docs/api-contracts/README.md) sont à confirmer avant tout client Feign.
- Questions d'entretien : pourquoi un registre de services n'est-il pas une Gateway ? Pourquoi Booking possède-t-il le créneau mais pas le catalogue ? Quand un retry est-il dangereux ?

## Prochaine séance

Après validation du setup et publication : réviser DIS-01 à DIS-05, dessiner le premier modèle Booking et le coder manuellement ensemble, association par identifiant et invariants d'abord. B avance à part sur Fleet via son guide.
