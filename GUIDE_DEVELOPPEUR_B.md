# Guide développeur B — Fleet Service

Tu développes uniquement le catalogue Fleet : agences, horaires, véhicules, catégories, équipements, tarifs, recherche et filtres. Tu ne développes ni réservation, ni paiement, ni configuration Eureka/Config/Gateway. Booking décide de la disponibilité et écrit les créneaux ; Fleet fournit les données de catalogue nécessaires. L'objectif est de faire fonctionner et tester Fleet indépendamment.

## Installation et démarrage

Installer un JDK 21 et Maven et accepter l'invitation GitHub. Après publication de `develop` :

```powershell
git clone https://github.com/mohamedidrissnaour/CarRental.git
cd CarRental
java -version
mvn -version
git fetch origin
git switch -c feature/fleet-service origin/develop
mvn -pl backend/fleet-service spring-boot:run
```

Si la branche est déjà publiée, utiliser `git switch --track origin/feature/fleet-service` à la place de `git switch -c ...`. Seuls Fleet et sa base H2 démarrent. Pas besoin d'Eureka, de Config Server ou de Gateway.

- [Actuator](http://127.0.0.1:8081/actuator/health) : attendre `UP`.
- [H2](http://127.0.0.1:8081/h2-console/) : renseigner `jdbc:h2:mem:fleet-db`, utilisateur `sa`, mot de passe vide. Les données disparaissent à l'arrêt.
- [Swagger UI](http://127.0.0.1:8081/swagger-ui/index.html) : aucun contrôleur métier dans le socle. Quand tu ajoutes un endpoint, vérifier le contrat, le statut HTTP et le JSON ici ou dans Postman. Au début, importer seulement l'URL directe `http://127.0.0.1:8081` et tester d'abord `GET /actuator/health`.

## Modèle de départ à discuter, pas des classes générées

- `Agency` : agence, zone horaire IANA ; une agence gère plusieurs véhicules et possède plusieurs plages d'ouverture. Modéliser les horaires réguliers avant les exceptions.
- `Vehicle` : appartient à une agence et une catégorie ; porte un statut **de catalogue**, distinct de la disponibilité sur un créneau. Un véhicule peut avoir plusieurs équipements réutilisables dans le catalogue.
- `Category` et `Equipment` : dictionnaires de catalogue. Clarifier identifiants et contraintes d'unicité avant de définir des relations.
- `Rate` : règle tarifaire et période d'application. Valider si la règle choisie est portée par le véhicule ou héritée de la catégorie/agence, et sa priorité en cas de chevauchement. Ne pas réécrire les conditions d'un devis Booking déjà accepté.

Règles utiles : DIS-01 (horaires et zone), PAY-01/02 (fournir la règle tarifaire, pas le devis final). DIS-03/04 et LOC-06 concernent les blocages Booking : ne pas créer de calendrier de réservation dans Fleet. Lire les [contrats Fleet → consommateur Booking](docs/api-contracts/README.md) et les valider à deux.

## Ordre de développement

Sous `dev.carrental.fleet`, créer à la main les packages au moment où ils servent : `entities` → `repositories` → `dtos.request`/`dtos.response` → `mappers` → `exceptions` → `services`/`services.impl` → `controllers` → `validators` si nécessaire. Commencer avec Agency/Vehicle/Category, puis ajouter horaires, équipements, tarifs, filtres et pagination. Utiliser JPA/Hibernate, Spring MVC, Bean Validation, ModelMapper, JUnit Jupiter et Mockito. Ne pas exposer directement les entités JPA comme JSON.

## Vérifications et Pull Request

Prévoir des tests pour la recherche filtrée, la cohérence du rattachement agence/catégorie, les horaires valides, la sélection du tarif à une borne et les erreurs REST prévues par le contrat. Sans dépendre d'un autre service, vérifier :

```powershell
mvn -pl backend/fleet-service clean verify
git status --short
git add backend/fleet-service
git commit -m "feat(fleet): add first catalogue functionality"
git push -u origin feature/fleet-service
```

La PR vise `develop`, décrit les endpoints, les exemples JSON, les tests passés et ce qui reste ouvert. Si le contrat change, prévenir A avant de modifier les chemins ou champs. Aucun secret, fichier H2 ou artefact Maven dans la PR.
