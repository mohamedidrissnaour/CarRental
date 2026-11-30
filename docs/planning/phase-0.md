# Phase 0 Implementation Plan

> **For agentic workers:** Implement task-by-task and verify against each acceptance check.

**Goal:** Fournir un socle Spring à six services, testable et publiable sans code métier.

**Architecture:** Monorepo Maven avec propriétés locales suffisantes pour les trois services métier, Config Server natif, Eureka autonome et Gateway WebFlux avec routes explicites. Les appels métier futurs sont décrits dans les contrats, pas implémentés.

**Tech Stack:** Java 21, Spring Boot 4.0, Spring Cloud 2025.1, Springdoc 3.0, Maven, H2.

**Spec:** ../architecture/phase-0-design.md

## Contraintes communes

Ports 8080/8081/8082/8083/8761/8888, pas de publication automatique, pas de classe, données ou test métier, pas de broker, pas de sécurité Keycloak avant la phase prévue.

## Risques à vérifier

Conflit de port signalé sans changement, client intégré dépendant d'un serveur de configuration réel, absence de dépendance Eureka en local, Gateway réactif uniquement, route technique inaccessible hors profil de test.

## Tâches

- [x] Créer le script de vérification locale, observer son échec initial faute de socle.
- [x] Générer le POM parent, les six POMs, les points d'entrée et les configurations locales et centralisées.
- [x] Créer le diagramme éditable, les contrats provisoires, la synthèse métier, les guides et le journal.
- [x] Exécuter `mvn clean verify` et vérifier les chemins de démarrage autonomes et intégrés via le script.
- [x] Vérifier le contenu à versionner, préparer le premier commit local et documenter le push et les branches.
