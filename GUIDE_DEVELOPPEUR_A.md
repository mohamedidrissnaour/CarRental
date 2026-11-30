# Guide développeur A — Booking, Payment et intégration

Tu prends Booking, Payment, Spring Cloud, la sécurité ultérieure et les tests globaux. Avant de coder : [lire les règles](docs/business-rules/README.md) et [valider les contrats](docs/api-contracts/README.md) avec B. Pour le premier passage, vise deux heures par séance (20 min de théorie, 65 min de code manuel, 25 min de tests, 10 min d'entretien).

## Démarrer Booking seul

Après publication du socle et création de `develop` (voir [GitHub](docs/planning/publication-github.md)) :

```powershell
git fetch origin
git switch -c feature/booking-service origin/develop
mvn -pl backend/booking-service spring-boot:run
```

Attends `UP` sur [Actuator](http://127.0.0.1:8082/actuator/health). L'interface [Swagger](http://127.0.0.1:8082/swagger-ui/index.html) peut être visitée, mais aucun endpoint métier n'est attendu. Console H2 : [port 8082](http://127.0.0.1:8082/h2-console/), `jdbc:h2:mem:booking-db`, `sa`, mot de passe vide. Même principe pour Payment (port 8083, `jdbc:h2:mem:payment-db`). Si la branche existe déjà à distance, utilise `git switch --track origin/feature/booking-service` au lieu de la recréer.

## Première séance — après validation du socle

Objectif : comprendre la frontière de Booking et choisir son premier modèle de réservation **sans présumer du schéma de Fleet**. Relire DIS-01 à DIS-05 et PAY-01 dans le cahier. Dessiner d'abord l'état initial, les identifiants externes et les instants de réservation ; expliquer pourquoi `vehicleId` n'est pas une association JPA vers une entité Fleet. Premier package proposé : `dev.carrental.booking.entities`. Écris la première classe à la main une fois le modèle discuté.

Pour la suite, ajouter progressivement repository, DTO, mapper, erreurs, service interface/implémentation, contrôleur, validation et tests selon le besoin. Commencer par un scénario simple de devis/blocage ; ne pas essayer d'implémenter simultanément remboursement, planning et sécurité. Pour développer sans Fleet, définir le contrat en premier, puis écrire à la main une simulation de test ou un stub WireMock. Le client Feign sera ajouté plus tard ; un timeout n'autorise pas un retry aveugle d'une mutation de paiement.

### Questions d'entretien (sans corrigé)

1. Pourquoi utiliser une référence `vehicleId` et non une relation JPA entre deux services ?
2. En quoi un devis, une réservation et un créneau ont-ils des raisons différentes de changer ?
3. Pourquoi un contrôle de disponibilité suivi d'une insertion, sans verrou ni contrainte appropriée, peut-il accepter deux réservations ?

À chaque séance : objectif, rappel de théorie et règles, un petit lot codé à la main, vérification, entretien, proposition de commit et validation avant de continuer. Le code des laboratoires personnels reste hors du dépôt partagé.
