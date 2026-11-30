# Car Rental Platform — consignes de travail

- Lors d'une reprise Codex/Claude Code, consulter `git status --short --branch`, `git diff` et `git diff --cached` avant de modifier quoi que ce soit. Ne pas écraser le travail existant.
- Cahier des charges : référence fonctionnelle ; voir [synthèse des règles](docs/business-rules/README.md). Ce fichier et le [design du socle](docs/architecture/phase-0-design.md) remplacent l'ancienne répartition et les anciens choix de configuration.
- A : Booking, Payment, Spring Cloud, sécurité, intégration globale. B : Fleet seulement. Fleet possède le catalogue ; Booking est le seul écrivain des créneaux ; Payment exécute les opérations financières.
- Phase 0 : seules les configurations et les classes d'entrée techniques, la documentation et les vérifications de démarrage peuvent être générées. Pas d'entités, enums, repositories, DTO, mappers, contrôleurs, clients Feign, exceptions, validateurs, migrations, fixtures ou tests métier.
- Les six modules Maven résident à la racine ; leurs ressources et `config-repo/` utilisent `.properties`, selon l'organisation du dépôt de Mohamed Youssfi. Les services métier gardent un profil autonome sans Eureka ni Config Server ; en mode intégré Eureka est actif.
- Pour le mentorat, répondre en français, en Markdown et une étape à la fois : objectif, actions exactes, explication, résultat attendu et validation avant la suite.
- Après la phase 0, les deux développeurs écrivent eux-mêmes le code métier. L'assistant peut lire le code, expliquer, vérifier et proposer de petits extraits dans la conversation, mais ne modifie pas leurs classes métier. Attendre confirmation avant de passer à la séance suivante.
- API REST/HTTP/JSON ; OpenFeign sur les appels sortants Booking lorsque développés. Une base H2 par service en local. Spring Security/Keycloak plus tard ; Kafka, RabbitMQ, GraphQL, SOAP et gRPC restent hors du socle. Les tests de reprise durable du cahier restent à concevoir.
- Branches : `master` stable, `develop` intégration, `feature/fleet-service`, `feature/booking-service`, `feature/payment-service`. Ne pas pousser automatiquement et ne pas versionner les secrets ou bases locales.
- Les modifications de contrats se discutent en binôme avant implémentation. Mettre à jour [PROGRESS.md](PROGRESS.md) quand une séance ou une décision est terminée.
